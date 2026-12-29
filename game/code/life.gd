extends RefCounted
const Visits=preload("visits.gd")
const Legacy=preload("legacy.gd")
const Nursery=preload("nursery.gd")
const Family=preload("family.gd")
const Age=preload("age.gd")
const Climate=preload("climate.gd")
const Wardrobe=preload("wardrobe.gd")
const Use=preload("domestic.gd")
const Pets=preload("pets.gd")
const Kitchen=preload("kitchen.gd")
const Mobile=preload("mobile.gd")
const Atlas=preload("atlas.gd")
const D=preload("data.gd")
const Taxi=preload("taxi.gd")
const Streets=preload("streets.gd")
var s={}
var road={}
var notice=""
var notices=[]
signal resident_lost(id,first_new)
signal nursery_changed(id)
signal changed
signal new_day
signal relocated
signal clothes_changed(id)
func player(): return s.people[s.active]
func household(): return s.homes[player().family]
func day(): return s.time/1440
func hour(): return (s.time/60)%24
func climate_time():
	return s.time+s.get("start_season",0)*s.length*1440
func season(): return Climate.season_at(climate_time(),s.length)
func forecast(offset=0):
	return Climate.frame(world(),climate_time()+offset,s.length)
func condition(w):
	return Climate.front(w,climate_time()/Climate.FRONT,s.length)
func now(): return "%02d:%02d"%[hour(),s.time%60]
func world(): return player().world
func tell(msg):
	notice=msg
	notices.push_front(msg)
	if notices.size()>8: notices.pop_back()
	changed.emit()
func memory(p,msg):
	p.diary.push_front("Día %d   ·   %s   ·   %s"%[day()+1,now(),msg])
	if p.id==s.active: tell(msg)
static func first_hour(initial):
	return 13*60+17 if initial==3 else 9*60+12
func start(w=0,initial=0):
	s={"version":2,"people":[],"homes":[],"time":first_hour(initial),"active":0,"furniture":{},"weather":0,"aging":true,"length":7,"autonomy":true,"difficulty":1.0,"events":[],"history":[],"speed":1,"holiday":{}}
	s.start_season=clampi(initial,0,3)
	s.weather=condition(w)
	var rng=RandomNumberGenerator.new()
	rng.seed=40123
	var used={}
	for family in 100:
		var city=(w+family)%6
		var roofs=lots(city,"home")
		var lot=roofs[(family/6)%roofs.size()]
		var surname=D.LAST[(family*7+family/6)%D.LAST.size()]
		var home={"id":family,"lot":lot,"world":city,"money":rng.randi_range(1900,11750),"members":[],"firms":[],"pets":[],"items":[],"surname":surname,"rentals":[]}
		s.homes.append(home)
		for j in [2,3,4,3][family%4]:
			var id=s.people.size()
			var first=D.NAMES[id] if family==0 else D.NAMES[rng.randi()%D.NAMES.size()]
			while used.has(first+surname): first=D.NAMES[rng.randi()%D.NAMES.size()]
			used[first+surname]=true
			var age=rng.randi_range(24,62) if j<2 else rng.randi_range(7,19)
			var pos=Atlas.doorstep(rng.randi()%20)+Vector3(rng.randi_range(-8,8)*0.5,0.14,0)
			var p={"id":id,"name":first+" "+surname,"family":family,"world":city,"pos":pos,"age":age,"skin":rng.randi()%6,"hair":rng.randi()%7,"style":rng.randi()%4,"shirt":rng.randi()%8,"width":rng.randf_range(0.9,1.14),"height":rng.randf_range(0.93,1.09),"gender":"","trait":rng.randi()%6,"needs":[],"skills":{},"links":{},"diary":[],"tasks":[],"job":rng.randi()%D.JOBS.size() if age>=18 else -1,"rank":1,"shifts":0,"last_shift":-1,"degree":-1,"course":-1,"credits":0,"partner":-1,"parents":[],"birthday":rng.randi()%28,"alive":true,"mood":"","emotion_until":0}
			for n in 8: p.needs.append(rng.randf_range(44,98))
			if j>=2: p.parents=home.members.slice(0,2)
			for other in home.members:
				p.links[other]=65
				s.people[other].links[id]=65
			if family>0:
				# Keep generation deterministic without advancing the simulation RNG.
				p.cut=(id*7+family*3)%Wardrobe.CUTS.size()
				p.suit=(id*13+family)%Wardrobe.SUITS[p.style%2].size()
				p.shoe=(id+family*5)%Wardrobe.SHOES.size()
				p.iris=(id*3+family*13)%Wardrobe.IRIS.size()
				p.freckles=.62 if (id+family)%5==0 else .0
				p.gait=id%3
			s.people.append(p)
			home.members.append(id)
	if w==0: Family.greenvale(self)
	Family.spread(self)
	household().money=12850
	player().merge({"age":26,"height":1.02,"width":1.0,"style":1,"hair":1,"shirt":0,"skin":1,"trait":0,"job":-1,"pos":Vector3(-0.54,0.14,-3.47),"needs":[76.0,89.0,67.0,82.0,54.0,73.0,94.0,81.0]},true)
	s.people[1].merge({"age":28,"height":0.97,"width":0.96,"style":0,"hair":2,"shirt":2,"pos":Vector3(0.88,0.14,-3.45)},true)
	if s.start_season==3 and w not in [1,5]:
		Wardrobe.prepare(player())
		Wardrobe.wear(player(),7)
		Wardrobe.save_look(player())
	memory(player(),"Primer día en "+Atlas.WORLDS[w])
func lots(w,k):
	var list=[]
	for i in 20:
		if Atlas.kind(w,i)==k: list.append(i)
	return list
func destination(p,kind):
	var options=lots(p.world,kind)
	if options.is_empty(): return (p.id+day())%20
	return options[(p.id+day())%options.size()]
func mood(p):
	if p.emotion_until>s.time: return p.mood
	var low=p.needs.min()
	if low<20: return "Estrés"
	if low<35: return ["Hambre","Cansancio","Incomodidad","Urgencia","Aburrimiento","Soledad","Incomodidad","Tristeza"][p.needs.find(low)]
	if low>56: return "Inspiración"
	return "Felicidad"
# Metres per game minute. A minute lasts 2/3 s at the default speed.
static func walking_budget(p,weather):
	var gait=clampi(p.get("gait",0),0,2)
	return [.96,.81,1.14][gait]*Climate.WALKING[weather]*Age.speed(p.age)

# Both the simulation tick and the displayed fraction follow every corner,
# including short segments traversed within a single minute.
static func walk_segment(start,task,budget,commit=false):
	var at=start
	var count=0
	for dest in task.path:
		if budget<=0.: break
		var distance=at.distance_to(dest)
		if distance>budget:
			at=at.move_toward(dest,budget)
			break
		at=dest
		budget-=distance
		count+=1
	if commit and count: task.path=task.path.slice(count)
	return at

func walk_preview(p,task,fraction):
	var weather=Climate.front(p.world,(climate_time()+1)/Climate.FRONT,s.length)
	return walk_segment(p.pos,task,walking_budget(p,weather)*clampf(fraction,0.,1.))

func queue(p,verb,to=null,duration=15,target=-1,skill=-1):
	var path=PackedVector3Array()
	if not p.alive or p.tasks.size()>=10 or Nursery.young(p): return false
	if p.tasks and p.tasks.back().has("visit_home"): return false
	var start=p.pos if p.tasks.is_empty() else p.tasks.back().end
	if to!=null:
		if not road.has(p.world): road[p.world]=Streets.new(p.world)
		path=road[p.world].route(start,to)
	var finish=start if path.is_empty() else path[-1]
	p.tasks.append({"verb":verb,"path":path,"end":finish,"left":duration,"other":target,"skill":skill})
	return true
func action(verb,other=-1):
	if other>=0 and (other>=s.people.size() or not s.people[other].alive or Nursery.young(s.people[other])): return false
	var p=player()
	if verb in ["Dormir","Descansar"] and s.homes[p.family].world==p.world:
		if Use.home(self,p,verb): return true
		tell("No hay plazas disponibles")
		return false
	if other>=0 and s.people[other].world==world() and verb!="Llamar":
		var q=s.people[other]
		if q.tasks.is_empty() and queue(p,verb,q.pos+Vector3(0.85,0,0),12,other,8):
			var wait=13
			var last=p.pos
			for task in p.tasks:
				for stop in task.path:
					wait+=ceili(last.distance_to(stop)/walking_budget(p,condition(p.world)))
					last=stop
				if task!=p.tasks.back(): wait+=task.left
			queue(q,"Escuchar",null,wait,p.id)
			return true
		if q.tasks: tell(q.name+" está ocupado. Prueba a llamar.")
		return false
	var dest=null
	var span=20
	var skill=-1
	match verb:
		"Trabajar":
			if p.job<0: return false
			var job=D.JOBS[p.job]
			if p.last_shift==day() or hour()<job[2] or hour()>=job[2]+job[3]:
				tell("Horario de %02d:00 a %02d:00 · un turno al día"%[job[2],job[2]+job[3]])
				return false
			return work(p)
		"Estudiar":
			dest=Atlas.doorstep(destination(p,"study"))
			span=60
			skill=12
		"Dormir": span=180
		"Bailar": skill=18
		"Cocinar": skill=0
	return queue(p,verb,dest,span,other,skill)
func work(p):
	for t in p.tasks:
		if t.verb=="Trabajar": return false
	var j=D.JOBS[p.job]
	return queue(p,"Trabajar",Atlas.doorstep(destination(p,j[5])),j[3]*60,-1,j[4])
func gain(p,idx,xp):
	var before=level(p,idx)
	p.skills[idx]=min(900,p.skills.get(idx,0)+xp)
	if level(p,idx)>before: memory(p,"%s alcanza el nivel %d"%[D.SKILLS[idx],level(p,idx)])
func level(p,idx): return 1+int(p.skills.get(idx,0)/100)
func soothe(p,index,amount):
	p.needs[index]=clampf(p.needs[index]+amount,0.0,100.0)
func emotion(p,feeling,hours):
	p.mood=feeling
	p.emotion_until=s.time+60*hours
func change_outfit(occasion):
	var p=player()
	if not occasion in p.get("looks",{}) or occasion<0 or occasion>=Wardrobe.OCCASIONS.size():
		tell("Guarda el conjunto desde Personaje")
		return false
	if not queue(p,"Cambiarse",null,3):
		tell("La cola de acciones está llena")
		return false
	p.tasks.back().outfit=occasion
	return true

func finish(p,t):
	var h=s.homes[p.family]
	var verb=t.verb
	if t.has("care_child"):
		Nursery.finish(self,p,t)
		return
	if t.has("story"):
		var q=s.people[t.other]
		if Family.can_tell(self,p,q) and p.pos.distance_to(q.pos)<=1.85 and q.tasks and q.tasks[0].get("listening",false) and q.tasks[0].other==p.id:
			Family.finish_story(self,p,q)
		return
	if t.has("outfit"):
		if p.get("looks",{}).has(t.outfit):
			Wardrobe.wear(p,t.outfit)
			clothes_changed.emit(p.id)
			if p.id==s.active: tell("Conjunto · "+Wardrobe.OCCASIONS[p.occasion])
		return
	if t.has("pet_tag"):
		Pets.finish(self,p,t)
		return
	if t.has("recipe"):
		Kitchen.cook(self,p,t.recipe)
		return
	if verb=="Comer de casa":
		if not Kitchen.eat(self,p) and p.id==s.active: tell("Ya no quedan raciones")
		return
	if verb=="Comer" and Kitchen.eat(self,p): return
	if t.skill>=0: gain(p,t.skill,26)
	var need=D.REMEDY.find(verb)
	if need>=0:
		soothe(p,need,85)
		soothe(p,7,5)
	match verb:
		"Resguardarse": soothe(p,6,16)
		"Escuchar música":
			soothe(p,4,36)
			soothe(p,7,10)
		"Comer","Cocinar":
			h.money-=5 if verb=="Cocinar" else 9
			soothe(p,0,71)
		"Trabajar":
			if p.job<0: return
			var job=D.JOBS[p.job]
			var salary=roundi(job[1]*job[3]*(1+0.12*(p.rank-1)+0.04*(level(p,job[4])-1)+(0.23 if p.degree>=0 else 0.0))*(0.78 if mood(p)=="Estrés" else 1.0))
			h.money+=salary
			p.last_shift=day()
			p.shifts+=1
			if p.shifts%4==0 and p.rank<10:
				p.rank+=1
				memory(p,"Ascenso a categoría %d en %s"%[p.rank,job[0]])
			if p.id==s.active: tell("Fin de jornada   +%d €"%salary)
		"Estudiar":
			if p.course>=0:
				p.credits+=1
				if p.credits>=6:
					p.degree=p.course
					p.course=-1
					memory(p,"Graduación en "+D.DEGREES[p.degree])
					emotion(p,"Confianza",24)
		"Conversar","Coquetear","Discutir","Llamar","Casarse","Divorciarse":
			if t.other<0 or t.other==p.id: return
			var q=s.people[t.other]
			var link=p.links.get(q.id,0)
			var delta=13 if p.trait!=1 else 19
			if verb in ["Casarse","Coquetear"] and not romance(p,q): return
			if verb=="Casarse":
				if link<65 or p.partner!=-1 or q.partner!=-1: return
				p.partner=q.id
				q.partner=p.id
				memory(p,"Boda con "+q.name)
				memory(q,"Boda con "+p.name)
			if verb=="Divorciarse" and p.partner==q.id:
				p.partner=-1
				q.partner=-1
				delta=-50
				memory(p,"Divorcio de "+q.name)
				memory(q,"Divorcio de "+p.name)
			if verb=="Discutir":
				delta=-24
				memory(p,"Discusión con "+q.name)
			p.links[q.id]=clampi(link+delta,-100,100)
			q.links[p.id]=p.links[q.id]
			for who in [p,q]:
				soothe(who,5,45)
				emotion(who,("Enamoramiento" if verb in ["Coquetear","Casarse"] else "Felicidad") if delta>0 else "Enfado",4)
			if link<35 and p.links[q.id]>=35: memory(p,"Nueva amistad con "+q.name)
		"Pasear":
			soothe(p,4,23)
			soothe(p,7,18)
		"Practicar":
			soothe(p,4,24)
			if p.id==s.active: tell("Progreso en "+D.SKILLS[t.skill])
func romance(p,q):
	return p.family!=q.family and p.alive and q.alive and p.age>=18 and q.age>=18 and not Family.related(self,p,q)
func plan(p):
	var h=s.homes[p.family]
	if not s.autonomy and p.family==player().family: return
	if Nursery.help(self,p): return
	var low=p.needs.min()
	var n=p.needs.find(low)
	if low<34:
		if n in [1,6] and p.family==player().family and Use.home(self,p,D.REMEDY[n],false): return
		var where=Atlas.doorstep(h.lot) if h.world==p.world else null
		queue(p,D.REMEDY[n],where,200 if n==1 else 18)
	elif hour()<6:
		if p.family==player().family and Use.home(self,p,"Dormir",false): return
		queue(p,"Dormir",null,120)
	elif p.last_shift!=day() and p.job>=0 and hour()==D.JOBS[p.job][2] and day()%7<5:
		work(p)
	elif p.age<18 and hour()==8 and day()%7<5:
		queue(p,"Estudiar",Atlas.doorstep(destination(p,"study")),327,-1,12)
	elif p.id!=s.active and (p.id*5+s.time)%17<3:
		var k=["study","food","garden","work","music","home"][p.trait]
		var lot=destination(p,k) if (s.time/15)%2 else ((s.time/15+p.id*3)%20)
		var weather=condition(p.world)
		if weather in [Climate.STORM,Climate.SNOW,Climate.HAIL,Climate.HEAT]:
			if p.get("rest_lot",-1)>=0: return
			if h.world==p.world and p.family==player().family and Use.home(self,p,"Descansar",false): return
			queue(p,"Resguardarse",Atlas.doorstep(h.lot if h.world==p.world else destination(p,"food")),40)
			return
		var other=h.members[(day()+p.id+1)%h.members.size()]
		if Nursery.young(s.people[other]): other=p.id
		queue(p,"Conversar" if other!=p.id and p.trait==1 else "Pasear",Atlas.doorstep(lot)+Vector3((p.id%5-2)*0.5,0,0),15+p.id%35,other)
func tick():
	s.time+=1
	Mobile.dispatch(self)
	if s.time%Climate.FRONT==0: s.weather=condition(world())
	if s.time%1440==0:
		for h in s.homes:
			h.money-=16+h.members.size()*3+h.pets.size()*4
			h.money+=h.rentals.size()*65
		for p in s.people.duplicate():
			if p.alive and s.aging and not Nursery.young(p) and p.birthday==day()%28:
				p.age+=1
				if Legacy.depart(self,p): continue
				p.birthday_at=s.time
				memory(p,"Cumpleaños · %d años"%p.age)
				if p.world==world(): clothes_changed.emit(p.id)
				if p.age==67:
					p.job=-1
					memory(p,"Jubilación")
	Nursery.tick(self)
	if s.time%1440==0: new_day.emit()
	if s.time%60==0:
		for h in s.homes:
			Kitchen.expire(h,s.time)
			Pets.hour(self,h)
			for firm in h.firms: trade(firm,h)
		for e in s.events.duplicate():
			if s.time>=e.time:
				memory(s.people[e.host],e.title+" · "+e.place)
				soothe(s.people[e.host],5,75)
				s.history.append(e)
				s.events.erase(e)
		if s.holiday and s.time>=s.holiday.until:
			return_trip()
	for p in s.people:
		if not p.alive or Nursery.young(p): continue
		if s.time%10==0:
			for n in 8:
				soothe(p,n,-D.DECAY[n]*s.difficulty/6.0)
		if p.tasks.is_empty():
			if (s.time+p.id)%13==0:
				plan(p)
				if p.tasks: p.tasks.front().automatic=true
			continue
		var t=p.tasks[0]
		if t.has("listening") or t.has("story"):
			var peer=s.people[t.other]
			var other=peer.tasks.front() if peer.tasks else {}
			if other.get("other",-1)!=p.id or p.world!=peer.world or not other.has("story" if t.has("listening") else "listening"):
				p.tasks.pop_front()
				continue
			if t.has("listening"): continue
		if t.path or t.has("cook_lot") or t.has("item_lot"): p.erase("rest_lot")
		if t.path:
			var weather=condition(p.world)
			if s.time%10==0: Climate.expose(p,weather,Wardrobe.auto_coat(p,s.active,season()))
			p.pos=walk_segment(p.pos,t,walking_budget(p,weather),true)
		if not t.path.is_empty() or t.has("vigil") or t.has("visit_home"): continue
		if t.has("taxi") and Taxi.advance(self,p,t): continue
		# Allow time to reach the furniture before starting the activity.
		if t.get("approach",0)>0:
			t.approach-=1
			if t.has("walk"):
				p.rest_lot=t.walk_lot
				p.rest_point=Use.Walk.sample(t,0.)
			continue
		t.left-=1
		if t.left<=0:
			p.tasks.pop_front()
			finish(p,t)
	if s.get("vigils",{}): Legacy.advance(self)
	if s.get("visits",{}): Visits.advance(self)
func spend(cost):
	if household().money<cost:
		tell("Faltan %d € en el presupuesto familiar"%(cost-household().money))
		return false
	household().money-=cost
	return true
func employ(index):
	var p=player()
	if p.age<18 or not p.tasks.filter(func(t): return t.verb=="Trabajar").is_empty(): return false
	p.job=index
	p.rank=1
	p.shifts=0
	memory(p,"Nuevo empleo · "+D.JOBS[index][0] if index>=0 else "Fin del contrato")
	return true
func enroll(index):
	if player().course>=0 or player().age<16 or not spend(450): return
	player().course=index
	player().credits=0
	memory(player(),"Matrícula en "+D.DEGREES[index])
func open_firm(index,title):
	if not spend(1800+index*75): return
	var brand=title.strip_edges() if title.strip_edges()!="" else D.FIRMS[index]+" "+household().surname
	household().firms.append({"name":brand,"type":index,"staff":1,"price":12,"stock":40,"sales":0,"cost":0,"rep":50,"start":9,"hours":9})
	memory(player(),"Inauguración de "+brand)
func trade(f,h):
	if wrapi(hour()-f.start,0,24)>=f.hours: return
	var demand=clampi(2+f.rep/20+(s.time/60+f.type)%4-f.price/5,0,f.staff*3)
	var units=mini(f.stock,demand)
	f.stock-=units
	var income=units*f.price
	var cost=4+f.staff*11
	f.sales+=income
	f.cost+=cost
	f.rep=clampi(f.rep+(1 if units>1 else -1),5,100)
	h.money+=income-cost
func travel(w,days,group):
	if s.holiday or w==world(): return
	var people=household().members.duplicate() if group else [s.active]
	for i in people:
		if s.people[i].tasks and s.people[i].tasks.back().has("visit_home"):
			tell("Termina o cancela la reunión antes de viajar")
			return
		if Taxi.current(s.people[i]).get("phase",-1)==Taxi.RIDING:
			tell("Espera a que termine el trayecto en taxi")
			return
	var guest_lot=-1
	if group and Nursery.areas(self,household().id):
		guest_lot=Nursery.host(self,w)
		if guest_lot<0:
			tell("Falta espacio para la cuna en las viviendas de destino")
			return
	if not spend(125*people.size()+95*days): return
	s.holiday={"until":s.time+1440*days,"back":{}}
	if guest_lot>=0:
		s.holiday.guest_lot=guest_lot
		s.holiday.guest_family=household().id
	for i in people:
		var p=s.people[i]
		s.holiday.back[i]=[p.world,p.pos]
		p.world=w
		p.erase("homeward")
		p.pos=Atlas.doorstep(7)+Vector3((i%3)*0.7,0.14,0)
		p.tasks.clear()
		p.erase("rest_lot")
		memory(p,"Vacaciones en "+Atlas.WORLDS[w])
	s.weather=condition(world())
	relocated.emit()
func return_trip():
	for i in s.holiday.back:
		var p=s.people[i]
		p.world=s.holiday.back[i][0]
		p.erase("homeward")
		p.pos=s.holiday.back[i][1]
		p.tasks.clear()
		p.erase("rest_lot")
	s.holiday={}
	s.weather=condition(world())
	relocated.emit()
func switch_to(i):
	if i<0 or i>=s.people.size() or not s.people[i].alive or Nursery.young(s.people[i]): return
	s.active=i
	s.weather=condition(world())
	relocated.emit()
func adopt(species,pet_name,temper=0,coat=0):
	return Pets.add(self,species,pet_name,temper,coat)
func feed(pet):
	if pet not in household().pets or not spend(6): return false
	pet.food=100
	Pets.ensure(household())
	Pets.bond(pet,player(),8)
	soothe(player(),4,23)
	return true
