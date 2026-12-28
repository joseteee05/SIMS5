extends RefCounted

const Atlas=preload("atlas.gd")
const Family=preload("family.gd")
const Use=preload("domestic.gd")
enum { STREET, HELLO, ENTER, TEA, LEAVE }
const DURATION=36
const BLOW=14
const LIMIT=3

static func available(sim,p):
	return p.alive and p.age>=6 and p.world==sim.s.homes[p.family].world

static func accepts(sim,p,q):
	return p.id!=q.id and available(sim,p) and available(sim,q) and p.world==q.world and (
		p.family==q.family or p.partner==q.id or Family.related(sim,p,q) or p.links.get(q.id,0)>=35)

static func birthday(sim,p):
	return p.has("birthday_at") and sim.s.time-p.birthday_at<1440 and p.get("party_at",-1)!=p.birthday_at

static func current(sim,p):
	if not p.tasks: return {}
	return sim.s.get("visits",{}).get(p.tasks.front().get("visit_home",-1),{})

static func busy(p):
	# A neighbour may finish their own routine before setting out. Never clear a shift.
	return p.tasks and (p.tasks.size()!=1 or not p.tasks.front().get("automatic",false) or p.tasks.front().has("visit_home"))

static func reject(sim,reason):
	sim.tell(reason)
	return false

static func start(sim,host_id,guests,honour=-1):
	var s=sim.s
	if guests.is_empty() or guests.size()>LIMIT or host_id<0 or host_id>=s.people.size(): return false
	var host=s.people[host_id]
	var home=s.homes[host.family]
	var ids=[host_id]
	for id in guests:
		if id in ids or id<0 or id>=s.people.size() or not accepts(sim,host,s.people[id]):
			return reject(sim,"Comprueba que todos estén en la ciudad y se conozcan")
		ids.append(id)
	if s.active not in ids: return false
	if honour!=-1:
		if honour not in ids or not birthday(sim,s.people[honour]): return reject(sim,"El cumpleaños ya ha pasado")
		ids.erase(honour)
		ids.push_front(honour)
	if Use.gathering(sim,host.world,home.lot): return reject(sim,"Ya hay una reunión en esta casa")
	for id in ids:
		if busy(s.people[id]): return reject(sim,s.people[id].name+" tiene otros planes")
	var nav=Use.navigation(sim,host,home.lot)
	var seats=[]
	var walks=[]
	# Reserve the whole group atomically, including the routes from the front door.
	for i in ids.size():
		var spec=Use.SOFA if i<3 else Use.CHAIR
		var slot=i%3
		var entry=[spec[0],Vector3(spec[1],.18,spec[2]),0.,false]
		var seat=Use.locate(sim,host,home.lot,entry,Use.PROFILES[spec[0]][4][slot])
		if not seat or seat.slot!=slot or Use.reserved(sim,host,home.lot,seat.origin,seat.kind,slot,true):
			return reject(sim,"Hay asientos ocupados en el salón")
		var walk=nav.approach(Use.Walk.ENTRANCE,seat)
		if walk.is_empty(): return reject(sim,"Deja libre un camino hasta el salón")
		seats.append(seat)
		walks.append(walk)
	if not s.has("visits"): s.visits={}
	var event={"host":host_id,"members":ids,"world":host.world,"lot":home.lot,"seats":seats,
		"walks":walks,"stage":STREET,"elapsed":0,"honour":honour,"focus":false}
	s.visits[home.id]=event
	var order=[host_id]+guests
	for i in order.size():
		var p=s.people[order[i]]
		var dest=Atlas.doorstep(home.lot)+Vector3([-.5,.5,1.5,-1.5][i],.14,[.7,.7,.15,.15][i]*Atlas.face(home.lot))
		if not sim.queue(p,"Recibir en casa" if i==0 else "Ir de visita",dest,DURATION):
			stop(sim,home.id,false)
			return false
		var task=p.tasks.back()
		task.visit_home=home.id
		if task.end.distance_to(dest)>1.0:
			stop(sim,home.id,false)
			return reject(sim,"No se puede llegar a la entrada")
	sim.tell("Nos vemos en "+Atlas.SITES[host.world][home.lot])
	return true

static func stop(sim,home_id,return_home=true):
	var visits=sim.s.get("visits",{})
	if not visits.has(home_id): return
	var event=visits[home_id]
	visits.erase(home_id)
	for id in event.members:
		var p=sim.s.people[id]
		if not p.tasks or p.tasks.back().get("visit_home",-1)!=home_id: continue
		p.tasks.pop_back()
		if not p.tasks and return_home and p.alive and p.world==event.world:
			var home=sim.s.homes[p.family]
			if p.family!=home_id and p.world==home.world:
				sim.queue(p,"Volver a casa",Atlas.doorstep(home.lot),1)
			elif event.stage>=ENTER:
				p.pos=Atlas.doorstep(event.lot)+Vector3((event.members.find(id)-1.5)*.8,.14,0.)
	if return_home and event.stage!=LEAVE and sim.s.active in event.members:
		sim.tell("Se ha cancelado la reunión")

static func change(sim,e,stage,verb):
	e.stage=stage
	e.elapsed=0
	e.focus=stage in [HELLO,ENTER]
	for id in e.members: sim.s.people[id].tasks.front().verb=verb

static func advance(sim):
	for key in sim.s.visits.keys():
		var e=sim.s.visits[key]
		var ready=true
		var cancelled=false
		var tasks=[]
		for id in e.members:
			var p=sim.s.people[id]
			if not p.alive or p.world!=e.world or not p.tasks or p.tasks.back().get("visit_home",-1)!=key:
				cancelled=true
				break
			var t=p.tasks.front()
			tasks.append(t)
			if not t.has("visit_home") or t.path: ready=false
		e.elapsed+=1
		if cancelled or e.elapsed>720:
			stop(sim,key)
			continue
		match e.stage:
			STREET:
				if ready:
					change(sim,e,HELLO,"Dar la bienvenida")
					for id in e.members: sim.s.people[id].erase("rest_lot")
			HELLO:
				if e.elapsed>=6:
					change(sim,e,ENTER,"Pasar al salón")
					for i in tasks.size(): tasks[i].wait_door=[1,2,0,3][i] if tasks.size()>2 else i
			ENTER,LEAVE:
				for i in tasks.size():
					var t=tasks[i]
					if t.has("wait_door"):
						ready=false
						if t.wait_door>0:
							t.wait_door-=1
							continue
						t.erase("wait_door")
						Use.Walk.assign(t,e.walks[i],e.lot)
						continue
					if t.approach>0: t.approach-=1
					if t.approach>0: ready=false
					elif e.stage==ENTER and not t.has("furn"):
						t.furn=e.seats[i]
						t.facing=t.furn.facing
						t.indoors=t.furn.position
				if ready:
					if e.stage==LEAVE: stop(sim,key)
					else: change(sim,e,TEA,"Celebrar cumpleaños" if e.honour>=0 else "Merendar en familia")
			TEA:
				for t in tasks: t.left=DURATION-e.elapsed
				if e.elapsed==DURATION:
					celebrate(sim,e)
					change(sim,e,LEAVE,"Despedirse")
					for t in tasks:
						for field in ["furn","facing","indoors"]: t.erase(field)
						var back=t.walk.duplicate()
						back.reverse()
						Use.Walk.assign(t,back,e.lot)

static func celebrate(sim,e):
	var s=sim.s
	var home=s.homes[s.people[e.host].family]
	var title="Merienda en "+Atlas.SITES[e.world][e.lot]
	if e.honour>=0:
		var who=s.people[e.honour]
		who.party_at=who.birthday_at
		title="Cumpleaños de %s · %d años"%[who.name,who.age]
	home.gatherings=home.get("gatherings",0)+1
	for id in e.members:
		var p=s.people[id]
		var company=PackedStringArray()
		var reunions=0
		if not p.has("meetings"): p.meetings={}
		for other in e.members:
			if id==other: continue
			var q=s.people[other]
			company.append(q.name.get_slice(" ",0))
			var log_entry=p.meetings.get(other,{"day":-1,"count":0})
			# One point of family history per pair and day, in either home.
			if log_entry.day!=sim.day():
				log_entry.day=sim.day()
				log_entry.count+=1
				p.meetings[other]=log_entry
				if id<other: Family.bond(p,q,mini(100,p.links.get(other,0)+5+mini(4,log_entry.count)))
			if log_entry.count>=3 and Family.related(sim,p,q): reunions+=1
		sim.soothe(p,0,24)
		sim.soothe(p,4,30)
		sim.soothe(p,5,45)
		sim.emotion(p,"Felicidad",3+reunions)
		sim.memory(p,title+" con "+", ".join(company)+(" · Tradición familiar" if reunions else ""))
