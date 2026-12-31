extends RefCounted

const Family=preload("family.gd")
const Age=preload("age.gd")
const Atlas=preload("atlas.gd")
const Use=preload("domestic.gd")
const Outing=preload("toddler_walk.gd")
const DAY=1440
const TERM=3*DAY
const Birth=preload("birth.gd")
const Speech=preload("first_words.gd")
const WORDS=Speech.LIST
const FEED="Dar el biberón"
const SOOTHE="Acunar"
const CHANGE="Cambiar el pañal"
const PLAY="Jugar al cucú"
const TEACH="Enseñar palabras"
const STEP="Practicar los pasos"
const SNACK="Dar la merienda"
const CLEAN="Ayudar a asearse"
const REST="Preparar la siesta"
const READ="Leer antes de dormir"
const HUG="Ven a darme un abrazo"
const BOOK="La luna y el faro"
const SPANS={FEED:16,SOOTHE:19,CHANGE:10,PLAY:13,TEACH:17,STEP:14,SNACK:18,CLEAN:11,REST:22,READ:24,Birth.HOLD:Birth.DURATION}
const SPOTS=[Vector3(-.6,.18,.1),Vector3(1.9,.18,-1.7),Vector3(-1.,.18,-2.5),Vector3(3.2,.18,-1.8)]

static func young(p):
	return p.age<6 and p.has("nursery_at")

static func options(p):
	if p.age>0:
		var actions=[STEP,TEACH,SNACK,CLEAN,REST,READ]
		if Outing.learned(p): actions.insert(1,HUG)
		return actions
	if Age.stage(p)==Age.BABY: return [FEED,SOOTHE,CHANGE,PLAY]
	return [FEED,SOOTHE,CHANGE,Birth.HOLD] if Birth.eligible(p) else [FEED,SOOTHE,CHANGE]

static func areas(sim,family):
	var result=[]
	for id in sim.s.get("little_ones",[]):
		var child=sim.s.people[id]
		if child.family==family: result.append(child.nursery_at)
	var pending=sim.s.get("expected",{}).get(family,{})
	if pending: result.append(pending.spot)
	return result

static func bounds(spot):
	return Rect2(spot.x-.49,spot.z-.28,.98,.56)

static func lot(sim,p):
	var h=sim.s.homes[p.family]
	if p.world==h.world: return h.lot
	if sim.s.holiday.get("guest_family",-1)==h.id: return sim.s.holiday.guest_lot
	return -1

static func host(sim,world):
	var guest=sim.player().duplicate()
	guest.world=world
	var spots=areas(sim,guest.family)
	for target in sim.lots(world,"home"):
		var nav=Use.navigation(sim,guest,target)
		var fits=true
		for at in spots:
			if not clear_space(nav,at):
				fits=false
				break
			nav.block(bounds(at).grow(.15))
		if fits and reachable(nav,spots): return target
	return -1

static func clear_space(nav,spot):
	for i in range(-4,5):
		for j in range(-2,3):
			if not nav.clear(nav.cell(nav.room*spot)+Vector2i(i,j)): return false
	return true

static func reachable(nav,spots):
	for spot in spots:
		if nav.route(nav.ENTRANCE,nav.cell(nav.room*(spot+Vector3(0,0,-.6)))).is_empty(): return false
	return true

static func place(sim,p):
	var h=sim.s.homes[p.family]
	for spot in SPOTS:
		var nav=Use.navigation(sim,p,h.lot)
		if not clear_space(nav,spot): continue
		var trail=active_walk(sim,h.id)
		if trail and Outing.blocks(trail,bounds(spot).grow(.15),h.lot,nav.room.inverse()): continue
		nav.block(bounds(spot).grow(.15))
		if reachable(nav,areas(sim,h.id)+[spot]): return spot
	return null

static func partner(sim,p):
	if p.partner<0 or p.partner>=sim.s.people.size(): return null
	var q=sim.s.people[p.partner]
	if not q.alive or q.age<18 or q.partner!=p.id or Family.related(sim,p,q): return null
	return q

static func request(sim,title,adoption):
	var p=sim.player()
	var h=sim.household()
	if p.age<18 or not p.alive or p.world!=h.world:
		sim.tell("Debe solicitarlo una persona adulta en su ciudad de residencia")
		return false
	var name=title.strip_edges().left(20)
	if not name or "\n" in name:
		sim.tell("Escribe un nombre")
		return false
	name+=" "+h.surname
	for id in h.members:
		if sim.s.people[id].name.nocasecmp_to(name)==0:
			sim.tell("Ese nombre ya está en la familia")
			return false
	var q=partner(sim,p)
	if not adoption and (not q or p.age>=67 or q.world!=p.world):
		sim.tell("Hace falta una pareja adulta en la misma ciudad")
		return false
	var parents=[p.id]
	if q: parents.append(q.id)
	if not sim.s.has("expected"): sim.s.expected={}
	for order in sim.s.expected.values():
		if order.family==h.id or parents.any(func(id):return id in order.parents):
			sim.tell("Ya hay un bebé en camino")
			return false
	var spot=place(sim,p)
	if spot==null:
		sim.tell("Deja espacio para una cuna y un acceso en la vivienda")
		return false
	var plan={"name":name,"parents":parents,"family":h.id,"adopted":adoption,"spot":spot,
		"due":sim.s.time+TERM,"seed":sim.s.time*379+p.id*417+sim.s.people.size()}
	if adoption:
		arrive(sim,plan)
	else:
		sim.s.expected[h.id]=plan
		p.trimester=1
		sim.clothes_changed.emit(p.id)
		for id in parents: sim.memory(sim.s.people[id],"Esperamos a "+name+" · Dentro de tres días")
	return true

static func arrive(sim,plan):
	var h=sim.s.homes[plan.family]
	var rng=RandomNumberGenerator.new()
	rng.seed=plan.seed
	var id=sim.s.people.size()
	var child={"id":id,"name":plan.name,"family":h.id,"world":h.world,"nursery_at":plan.spot,
		"pos":Atlas.doorstep(h.lot)+Vector3(.5,.14,0),"age":0,"days_old":0,"minutes_old":0,
		"style":rng.randi()%4,"skin":rng.randi()%6,"hair":rng.randi()%7,"iris":rng.randi()%8,
		"shirt":rng.randi()%8,"width":rng.randf_range(.94,1.08),"height":rng.randf_range(.95,1.06),
		"gender":"","trait":rng.randi()%6,"needs":[58.,68.,75.,72.,64.,70.,71.,74.],
		"skills":{},"links":{},"diary":[],"tasks":[],"job":-1,"rank":1,"shifts":0,"last_shift":-1,
		"degree":-1,"course":-1,"credits":0,"partner":-1,"parents":plan.parents.duplicate(),
		"birthday":sim.day()%28,"alive":true,"mood":"","emotion_until":0,"adopted":plan.adopted,
		"words":0,"steps":0,"care_count":0}
	if plan.adopted:
		for key in Family.FEATURES: child[key]=rng.randf_range(-.65,.65)
		child.freckles=rng.randf()
	else:
		Family.inherit(child,sim.s.people[plan.parents[0]],sim.s.people[plan.parents[1]],plan.seed)
	for member in h.members: Family.bond(sim.s.people[member],child,38)
	if sim.s.holiday.get("guest_family",-1)==h.id:
		sim.s.holiday.back[id]=[h.world,child.pos]
		child.world=sim.s.people[plan.parents[0]].world
		child.pos=Atlas.doorstep(sim.s.holiday.guest_lot)+Vector3(.5,.14,0)
	sim.s.people.append(child)
	h.members.append(id)
	if not sim.s.has("little_ones"): sim.s.little_ones=[]
	sim.s.little_ones.append(id)
	sim.memory(child,"Llegué a mi familia por adopción" if plan.adopted else "Nací en "+Atlas.WORLDS[h.world])
	for parent in child.parents:
		var who=sim.s.people[parent]
		Family.bond(who,child,72)
		if not who.alive: continue
		sim.emotion(who,"Felicidad",18)
		sim.memory(who,("Hemos adoptado a " if plan.adopted else "Ha nacido ")+child.name)
	if not plan.adopted: Birth.arrive(sim,plan,child)
	if sim.player().family==h.id: sim.tell(child.name+" ha llegado · Hogar → Crianza")
	sim.nursery_changed.emit(id)

static func caregiver(sim,id):
	var baby=sim.s.people[id]
	for member in sim.s.homes[baby.family].members:
		var p=sim.s.people[member]
		if p.tasks and p.tasks.front().get("care_child",-1)==id: return p
	return null

static func active_walk(sim,family):
	for id in sim.s.homes[family].members:
		var p=sim.s.people[id]
		if p.has("homeward"): return p.homeward.route
		if p.tasks and p.tasks.front().has("outing"): return p.tasks.front().outing
	return {}

static func care(sim,p,id,verb,focus=true,word=""):
	if id<0 or id>=sim.s.people.size(): return false
	var child=sim.s.people[id]
	if not young(child) or not child.alive or not p.alive or p.family!=child.family or p.age<18 or p.world!=child.world or verb not in options(child): return false
	if p.tasks or caregiver(sim,id) or child.has("homeward"):
		if focus: sim.tell("Espera a que termine la acción en curso")
		return false
	if word and (verb!=TEACH or word not in WORDS): return false
	if verb in [TEACH,HUG] and child.get("sleep_until",0)>sim.s.time:
		if focus: sim.tell("Espera a que se despierte")
		return false
	if verb==HUG and active_walk(sim,p.family):
		if focus: sim.tell("Espera a que termine el otro paseo")
		return false
	var target=lot(sim,p)
	if target<0: return false
	var nav=Use.navigation(sim,p,target)
	var outing={}
	var points
	if verb==HUG:
		var plan=Outing.plan(sim,p,child,target,nav)
		if not plan:
			if focus: sim.tell("Deja libre un recorrido para caminar juntos")
			return false
		points=plan.adult
		outing=plan.route
	else:
		var at=nav.room*(child.nursery_at+Vector3(0,0,-.6))
		points=nav.route(Use.start_cell(nav,p,target),nav.cell(at))
	if points.is_empty():
		if focus: sim.tell("Deja libre el paso hasta la zona de crianza")
		return false
	if not sim.queue(p,verb,Atlas.doorstep(target),outing.total if outing else SPANS[verb]): return false
	var t=p.tasks.front()
	Use.Walk.assign(t,points,target)
	t.care_child=id
	if verb==TEACH: t.word=word if word else Speech.next(child,sim.day())
	t.facing=PI if Atlas.face(target)<0 else 0.
	if outing:
		t.outing=outing
		t.facing=outing.facing
	t.reveal=focus
	return true

# The first reader stays in the family history when the child becomes an adult.
static func read_book(sim,adult,child):
	var first=not child.has("first_reader")
	if first: child.first_reader=adult.id
	if child.get("book_day",-1)==sim.day(): return ""
	child.book_day=sim.day()
	child.book_days=child.get("book_days",0)+1
	if adult.has("first_reader") and adult.first_reader!=child.id and first:
		var narrator=sim.s.people[adult.first_reader]
		sim.memory(adult,"He vuelto a leer el cuento que me leía "+narrator.name)
		if narrator.alive: Family.bond(narrator,child,mini(100,narrator.links.get(child.id,0)+8))
		return "El cuento de "+narrator.name+" · "+BOOK
	if first: return "Mi primer cuento · "+BOOK
	if child.book_days==3: return "Ya sé cómo termina "+BOOK
	return ""

static func finish(sim,p,t):
	var child=sim.s.people[t.care_child]
	if not young(child) or t.verb not in options(child) or child.world!=p.world: return
	child.erase("tucked_until")
	var first=child.care_count==0
	child.care_count+=1
	var milestone=""
	match t.verb:
		FEED,SNACK: sim.soothe(child,0,66)
		CHANGE,CLEAN:
			sim.soothe(child,2,75)
			sim.soothe(child,3,75)
		SOOTHE,REST,READ:
			sim.soothe(child,1,65)
			child.sleep_until=sim.s.time+100
			if t.verb==READ:
				milestone=read_book(sim,p,child)
				sim.emotion(child,"Felicidad",3)
				sim.soothe(p,4,22)
		PLAY:
			if not child.get("laughed",false): milestone="Mi primera carcajada"
			child.laughed=true
		STEP:
			child.steps+=1
			if child.steps==1: milestone="Mis primeros pasos"
		HUG:
			sim.soothe(child,5,45)
			sim.soothe(p,5,30)
			sim.emotion(child,"Felicidad",3)
			sim.emotion(p,"Felicidad",2)
			if child.get("hug_day",-1)!=sim.day():
				child.hug_day=sim.day()
				child.hug_days=child.get("hug_days",0)+1
				if child.hug_days==1:
					child.first_hug=p.id
					milestone="Fui a dar mi primer abrazo"
				elif child.hug_days==3: milestone="Ya sé recorrer la casa"
		TEACH:
			milestone=Speech.record(sim,p,child,t)
	for n in [4,5,6,7]: sim.soothe(child,n,32)
	Family.bond(p,child,mini(100,p.links.get(child.id,0)+5))
	sim.soothe(p,5,18)
	if t.verb==Birth.HOLD:
		Birth.welcome(sim,p,child)
	elif first or milestone:
		sim.memory(child,(milestone if milestone else "Mi primer cuidado")+" con "+p.name)
		sim.memory(p,child.name+" · "+(milestone if milestone else t.verb))

# Allow for the time it takes to finish an activity, walk home and give
# a bottle. If the household is busy, only wake an autonomous sleeper.
const MEAL_RESERVE=50.
const WAKE_AT=33.

static func wake(sim,child):
	if child.has("homeward") or child.needs[0]>WAKE_AT or caregiver(sim,child.id): return
	if not sim.s.autonomy and child.family==sim.player().family: return
	var sleeper=null
	for id in sim.s.homes[child.family].members:
		var adult=sim.s.people[id]
		if not adult.alive or adult.age<18 or adult.world!=child.world: continue
		if not adult.tasks: return
		if adult.tasks.size()!=1: continue
		var task=adult.tasks.front()
		if not task.get("automatic",false) or task.verb not in ["Dormir","Descansar"]: continue
		if sleeper==null or adult.needs[1]>sleeper.needs[1]: sleeper=adult
	if sleeper==null: return
	var nap=sleeper.tasks.pop_front()
	if not care(sim,sleeper,child.id,SNACK if child.age else FEED,false):
		sleeper.tasks.push_front(nap)

static func help(sim,p):
	if p.age<18 or not sim.s.get("little_ones",[]): return false
	var outing=-1
	for id in sim.s.little_ones:
		var child=sim.s.people[id]
		if child.family!=p.family or child.has("homeward"): continue
		if child.needs[0]<=MEAL_RESERVE:
			if care(sim,p,id,SNACK if child.age else FEED,false): return true
			continue
		if child.age and child.get("sleep_until",0)>sim.s.time: continue
		if child.needs.min()>=35:
			# Check for other children's urgent needs before any optional walk.
			if Outing.learned(child) and child.get("hug_day",-1)!=sim.day() and sim.hour() in [11,16]:
				if child.needs[0]>60 and child.needs[1]>40 and p.needs.min()>=35 and not caregiver(sim,id): outing=id
			continue
		var verb=PLAY if Age.stage(child)==Age.BABY else (TEACH if child.age else SOOTHE)
		match child.needs.find(child.needs.min()):
			0: verb=SNACK if child.age else FEED
			1:
				verb=REST if child.age else SOOTHE
				if child.age and (sim.hour()>=18 or sim.hour()<6) and child.get("book_day",-1)!=sim.day(): verb=READ
			2,3: verb=CLEAN if child.age else CHANGE
		if care(sim,p,id,verb,false): return true
	return outing>=0 and care(sim,p,outing,HUG,false)

static func tick(sim):
	var state=sim.s
	if not state.has("expected") and not state.has("little_ones"): return
	for id in state.get("little_ones",[]).duplicate():
		var p=state.people[id]
		if p.has("homeward"):
			var back=p.homeward
			if state.time>=back.start+back.pivot+back.leg or lot(sim,p)!=back.route.lot: p.erase("homeward")
		if state.time%10==0:
			for n in 8: sim.soothe(p,n,-[1.68,1.34,.92,1.3,.73,.82,.59,.56][n]*state.difficulty)
			wake(sim,p)
		if p.age and p.get("sleep_until",0)>state.time:
			var adult=caregiver(sim,id)
			if adult:
				var t=adult.tasks.front()
				if not t.path and t.approach==0 and t.verb not in [READ,REST]: p.erase("sleep_until")
		if not state.aging: continue
		p.minutes_old+=1
		if p.minutes_old%DAY: continue
		p.days_old=p.minutes_old/DAY
		if p.days_old!=3 and p.days_old%28!=0: continue
		var who=caregiver(sim,id)
		if who and (p.days_old in [28,168] or (p.days_old==3 and who.tasks.front().verb==Birth.HOLD)): who.tasks.pop_front()
		p.age=p.days_old/28
		var event="Ya sonrío al jugar al cucú" if p.age==0 else "Cumpleaños · %d %s"%[p.age,"año" if p.age==1 else "años"]
		sim.memory(p,event)
		for parent in p.parents:
			if state.people[parent].alive: sim.memory(state.people[parent],p.name+" · "+event)
		if p.age==6:
			p.erase("homeward")
			if p.get("hug_days",0)>=3:
				sim.gain(p,9,35)
				sim.memory(p,"Empecé a caminar por casa con "+state.people[p.first_hug].name)
			if p.get("book_days",0)>=3:
				sim.gain(p,8,35)
				sim.memory(p,"Ya puedo contar "+BOOK+", como me enseñó "+state.people[p.first_reader].name)
			p.erase("sleep_until")
			state.little_ones.erase(id)
			p.erase("nursery_at")
			p.birthday=sim.day()%28
			p.birthday_at=sim.s.time
		sim.nursery_changed.emit(id)
	for order in state.get("expected",{}).values():
		var remaining=order.due-state.time
		if remaining>0 and remaining<=Birth.WINDOW: Birth.tick(sim,order,remaining)
		if remaining in [DAY,2*DAY]:
			var adult=state.people[order.parents[0]]
			adult.trimester=4-remaining/DAY
			sim.clothes_changed.emit(adult.id)
			sim.memory(adult,"Embarazo · Trimestre "+str(adult.trimester))
		elif remaining<=0:
			var adult=state.people[order.parents[0]]
			adult.erase("trimester")
			sim.clothes_changed.emit(adult.id)
			state.expected.erase(order.family)
			arrive(sim,order)
