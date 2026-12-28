extends RefCounted

# The household account is shared. Succession transfers the existing deed
# and all its obligations in place. Never add the balance a second time.
const Atlas=preload("atlas.gd")
const Family=preload("family.gd")
const D=preload("data.gd")

static func owner(h):
	return h.get("holder",h.members.front())

static func lifetime(p):
	return 85+((p.id*7+3)%12)

static func candidates(sim,h,who):
	var eligible=[]
	for id in h.members:
		var q=sim.s.people[id]
		if q.alive and id!=who.id: eligible.append(id)
	return eligible

static func next_in_line(sim,h,who):
	var ids=candidates(sim,h,who)
	if h.get("heir",-1) in ids: return h.heir
	var best=-1
	var priority=-1
	for id in ids:
		var q=sim.s.people[id]
		var score=500 if who.id in q.parents else (400 if id==who.partner else (300 if Family.related(sim,who,q) else 0))
		score+=150 if q.age>=18 else 0
		score+=clampi(who.links.get(id,0),0,100)
		if score>priority:
			best=id
			priority=score
	return best

static func name_heir(sim,id):
	var p=sim.player()
	var h=sim.household()
	if p.id!=owner(h) or not p.alive or p.age<18: return false
	if id==h.get("heir",-1): return false
	if id<0:
		h.erase("heir")
		sim.memory(p,"He revocado mi testamento")
		return true
	if id not in candidates(sim,h,p): return false
	h.heir=id
	sim.memory(p,"Dejo la vivienda a "+sim.s.people[id].name)
	return true

static func guardian(sim,h):
	# A last adult may leave a young child behind. An appointed caregiver
	# joins the home without replacing the child's parents in the family tree.
	var i=sim.s.people.size()
	var who={"id":i,"family":h.id,"world":h.world,"age":34,"name":D.NAMES[(i*3)%D.NAMES.size()]+" "+D.LAST[(i*7)%D.LAST.size()],
		"pos":Atlas.doorstep(h.lot)+Vector3(.4,.14,0.),"birthday":(sim.day()+14)%28,
		"skin":i%6,"hair":i%7,"style":i%4,"shirt":i%8,"width":1.,"height":1.,"gender":"","trait":i%6,
		"needs":[75.,70.,65.,60.,72.,82.,68.,71.],"skills":{},"links":{},"diary":[],"tasks":[],
		"job":-1,"rank":1,"shifts":0,"last_shift":-1,"degree":-1,"course":-1,"credits":0,
		"partner":-1,"parents":[],"alive":true,"mood":"","emotion_until":0}
	for id in h.members:
		var child=sim.s.people[id]
		child.guardian=i
		Family.bond(child,who,43)
		sim.memory(child,who.name+" se ocupa de mí")
	sim.s.people.append(who)
	h.members.append(i)
	sim.memory(who,"Me he instalado en "+Atlas.SITES[h.world][h.lot])
	return i

static func depart(sim,p):
	if not p.alive or p.age<lifetime(p): return false
	var state=sim.s
	var first_new=state.people.size()
	var h=state.homes[p.family]
	var holder=owner(h)
	var heir=next_in_line(sim,h,p) if holder==p.id else -1
	var title=Atlas.SITES[h.world][h.lot]
	var lived_here=h.members.duplicate()
	p.alive=false
	p.job=-1
	p.died_at=state.time
	p.former_partner=p.partner
	p.tasks.clear()
	p.erase("rest_lot")
	p.mood=""
	p.emotion_until=0
	if p.partner>=0:
		var mate=state.people[p.partner]
		if mate.partner==p.id:
			mate.partner=-1
			mate.widowed=p.id
		p.partner=-1
	state.events=state.events.filter(func(e):return e.host!=p.id)
	if state.holiday:
		state.holiday.back.erase(p.id)
		if not state.holiday.back: state.holiday={}
	h.members.erase(p.id)
	if h.get("heir",-1)==p.id: h.erase("heir")
	for q in state.people:
		if not q.alive: continue
		if q.tasks: q.tasks=q.tasks.filter(func(t):return t.other!=p.id)
		if q.id in lived_here or p.id in q.parents or q.id in p.parents or q.id==p.former_partner:
			sim.emotion(q,"Tristeza",48)
			sim.memory(q,"Ha fallecido "+p.name)
	sim.memory(p,"Fallecí a los %d años en %s"%[p.age,Atlas.WORLDS[p.world]])
	if not h.has("memorials"): h.memorials=[]
	h.memorials.push_front(p.id)
	var deed={"from":p.id,"to":heir,"lot":h.lot,"world":h.world,"time":state.time,"balance":h.money,"savings":h.get("savings",0)}
	if not h.members:
		# No survivors in this home. Record the previous household's estate
		# separately before a new resident starts with a fresh budget.
		deed.closed=true
		deed.rentals=h.rentals.duplicate()
		deed.firms=h.firms.duplicate(true)
		deed.items=h.items.duplicate(true)
		for key in ["savings","transfers","fridge","pantry","cooked"]: h.erase(key)
		h.money=3800
		h.firms.clear()
		h.rentals.clear()
		h.items.clear()
		var newcomer=guardian(sim,h)
		h.surname=state.people[newcomer].name.get_slice(" ",1)
		h.holder=newcomer
	elif not h.members.any(func(id):return state.people[id].age>=18):
		guardian(sim,h)
	if holder==p.id:
		if not h.has("succession"): h.succession=[]
		h.succession.push_front(deed)
		h.erase("heir")
		if heir>=0:
			h.holder=heir
			p.successor=heir
			sim.memory(state.people[heir],"He heredado "+title+" de "+p.name)
	if state.get("vigils",{}).get(h.id,{}).get("host",-1)==p.id: cancel(sim,h.id)
	var was_active=state.active==p.id
	if was_active:
		var active=owner(h)
		if state.people[active].age<6:
			active=h.members.filter(func(id):return state.people[id].age>=18).front()
		state.active=active
		state.weather=sim.condition(sim.world())
	if was_active:
		sim.relocated.emit()
	else:
		sim.resident_lost.emit(p.id,first_new)
	if state.people[state.active].family==h.id:
		sim.tell("Ha fallecido "+p.name+" · Hogar → Legado")
	return true

const DURATION=24
const POSITIONS=[Vector2(0.,5.5),Vector2(1.,5.),Vector2(2.,5.5),Vector2(3.,5.5)]
static func night(sim):
	return sim.hour()>=20 or sim.hour()<6

static func begin(sim,id,visit=false):
	var p=sim.player()
	var home=sim.household()
	if id not in home.get("memorials",[]) or home.id in sim.s.get("vigils",{}): return false
	var lost=sim.s.people[id]
	if p.tasks or p.world!=home.world or not p.alive or p.age<6:
		sim.tell("Termina la acción actual y vuelve a tu ciudad")
		return false
	if visit!=lost.has("funeral"): return false
	if visit and (not night(sim) or lost.get("last_visit",-1)==sim.day()):
		sim.tell("Puedes volver a recordar a "+lost.name+" otra noche")
		return false
	var invited=[p.id]
	if not visit:
		for member in home.members:
			var q=sim.s.people[member]
			if member!=p.id and q.alive and q.age>=6 and not q.tasks and q.world==p.world:
				invited.append(member)
				if invited.size()==POSITIONS.size(): break
	var entry={"id":id,"host":p.id,"guests":[],"visit":visit,"start":-1,"until":sim.s.time+180,"focus":true}
	for i in invited.size():
		var q=sim.s.people[invited[i]]
		var at=POSITIONS[i]
		var point=Atlas.center(home.lot)+Vector3(at.x,.14,Atlas.face(home.lot)*at.y)
		if sim.queue(q,"Recordar a "+lost.name if visit else "Funeral de "+lost.name,point,DURATION):
			q.tasks.front().vigil=id
			entry.guests.append(q.id)
	if not entry.guests: return false
	if not sim.s.has("vigils"): sim.s.vigils={}
	sim.s.vigils[home.id]=entry
	return true

static func attending(p,id):
	return p.alive and p.tasks and p.tasks.front().get("vigil",-1)==id

static func cancel(sim,family):
	if family not in sim.s.get("vigils",{}): return
	var rite=sim.s.vigils[family]
	for id in rite.guests:
		var p=sim.s.people[id]
		if attending(p,rite.id): p.tasks.pop_front()
	sim.s.vigils.erase(family)

static func advance(sim):
	for family in sim.s.get("vigils",{}).keys():
		var rite=sim.s.vigils[family]
		var lost=sim.s.people[rite.id]
		var host=sim.s.people[rite.host]
		if not attending(host,rite.id) or (rite.visit and not night(sim)):
			cancel(sim,family)
			continue
		rite.guests=rite.guests.filter(func(id):return attending(sim.s.people[id],rite.id))
		if rite.start<0:
			if sim.s.time>=rite.until:
				cancel(sim,family)
				if host.id==sim.s.active: sim.tell("El grupo no ha podido reunirse. Puedes volver a intentarlo.")
				continue
			if rite.guests.any(func(id):return not sim.s.people[id].tasks.front().path.is_empty()): continue
			rite.start=sim.s.time
		var left=DURATION-(sim.s.time-rite.start)
		for id in rite.guests: sim.s.people[id].tasks.front().left=left
		if left>0: continue
		if rite.visit:
			lost.last_visit=sim.day()
			sim.memory(host,"He vuelto a ver a "+lost.name+" junto a las flores")
			sim.emotion(host,"Inspiración",5)
		else:
			lost.funeral=sim.s.time
			lost.mourners=rite.guests.duplicate()
			for id in rite.guests:
				var guest=sim.s.people[id]
				sim.memory(guest,"Nos despedimos de "+lost.name)
				sim.soothe(guest,5,21)
				for peer in rite.guests:
					if peer>id: Family.bond(guest,sim.s.people[peer],mini(100,guest.links.get(peer,0)+8))
		cancel(sim,family)
