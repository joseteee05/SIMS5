extends RefCounted
const D=preload("data.gd")
const TRAITS=["Juguetón","Tranquilo","Curioso","Sociable"]
const TRICKS=[["Sentarse","Dar la pata","Buscar"],["Acudir","Saltar","Dar la pata"],["Posarse","Silbar","Imitar"],["Acudir","Seguir la luz","Cruzar el aro"],["Acudir","Recorrer túneles","Subir rampas"],["Acudir","Saltar","Seguir pistas"]]
const COATS=["Canela","Niebla","Noche","Crema"]
const VERBS=["Jugar con mascota","Entrenar mascota","Pasear mascota","Revisar mascota","Descanso de mascota"]
const COSTS=[0,0,0,45,0]
const TIME=[15,25,40,30,75]
static func ensure(h):
	if not h.has("pet_seq"): h.pet_seq=0
	for pet in h.pets:
		if not pet.has("tag"):
			h.pet_seq+=1
			pet.tag=h.pet_seq
		pet.merge({"fun":84,"health":100,"energy":90,"trait":(pet.tag-1)%4,"coat":(pet.tag-1)%4,"training":0,"bonds":{},"born":-14400,"family":[],"due":-1,"mate":-1,"rest_until":0})
static func available(h):
	var count=8-h.pets.size()
	for pet in h.pets:
		if pet.get("due",-1)>=0: count-=1
	return count
static func add(sim,index,title,temper=0,coat=0):
	title=title.strip_edges().left(24)
	if title.is_empty() or index<0 or index>=D.PETS.size() or temper not in range(4) or coat not in range(4): return false
	var h=sim.household()
	ensure(h)
	if available(h)<=0:
		sim.tell("No quedan plazas contando las crías en camino.")
		return false
	if not sim.spend(85): return false
	var pet={"species":D.PETS[index],"name":title,"food":100,"link":10,"trait":temper,"coat":coat,"bonds":{sim.s.active:10}}
	h.pets.append(pet)
	ensure(h)
	sim.memory(sim.player(),"Adopción de "+title)
	return true
static func find(h,tag):
	for pet in h.pets:
		if pet.get("tag",-1)==tag: return pet
	return {}
static func bond(pet,p,amount):
	pet.link=mini(100,pet.link+amount)
	pet.bonds[p.id]=mini(100,pet.bonds.get(p.id,0)+amount)
static func authorize(pet,k):
	if k not in range(VERBS.size()): return false
	if k==2 and pet.species not in ["Perro","Gato","Conejo"]: return false
	if k==1 and pet.training>=100: return false
	if k<3 and (pet.health<35 or pet.food<12 or pet.energy<15): return false
	return true
static func schedule(sim,pet,k):
	var h=sim.household()
	ensure(h)
	if not pet in h.pets or not authorize(pet,k): return false
	var p=sim.player()
	for member in h.members:
		for task in sim.s.people[member].tasks:
			if task.get("pet_tag",-1)==pet.tag:
				sim.tell(pet.name+" ya tiene una actividad")
				return false
	if COSTS[k]>0 and h.money<COSTS[k]:
		sim.tell("La consulta cuesta 45 €")
		return false
	var goal=null
	if k==2: goal=sim.Atlas.doorstep(sim.destination(p,"garden"))
	if not sim.queue(p,VERBS[k],goal,TIME[k]):
		sim.tell("La cola de acciones está llena")
		return false
	var task=p.tasks.back()
	task.pet_tag=pet.tag
	task.care=k
	return true
static func finish(sim,p,t):
	var h=sim.s.homes[p.family]
	var pet=find(h,t.pet_tag)
	if not pet or not authorize(pet,t.care): return false
	if COSTS[t.care] and h.money<COSTS[t.care]: return false
	h.money-=COSTS[t.care]
	var gain=6
	match t.care:
		0:
			pet.fun=mini(100,pet.fun+45)
			pet.energy-=10
			gain=14 if pet.trait==0 else 9
			sim.soothe(p,4,36)
		1:
			var before=pet.training/30
			pet.training=mini(100,pet.training+(18 if pet.trait==2 else 12))
			pet.energy-=11
			if before<pet.training/30:
				var name=TRICKS[D.PETS.find(pet.species)][pet.training/30-1]
				sim.memory(p,pet.name+" aprende «"+name+"»")
		2:
			pet.fun=mini(100,pet.fun+35)
			pet.energy-=14
			pet.food=maxi(0,pet.food-7)
			pet.health=mini(100,pet.health+7)
			sim.gain(p,9,16)
			sim.soothe(p,7,30)
			gain=12
		3:
			pet.health=100
			sim.memory(p,"Revisión veterinaria de "+pet.name)
		4: pet.energy=100
	bond(pet,p,gain+int(pet.trait==3)*3)
	sim.soothe(p,5,14)
	return true
static func can_pair(pet,mate,now):
	if pet.tag==mate.tag or pet.species!=mate.species: return false
	for tag in pet.family:
		if tag in mate.family: return false
	if pet.tag in mate.family or mate.tag in pet.family: return false
	for a in [pet,mate]:
		if a.health<80 or a.food<50 or a.link<50 or now-a.born<10080 or a.rest_until>now: return false
	return true
static func pair(sim,pet,mate):
	var h=sim.household()
	if h.pets.size()>=8 or pet not in h.pets or mate not in h.pets or not can_pair(pet,mate,sim.s.time): return false
	if available(h)<=0: return false
	pet.due=sim.s.time+2880
	pet.mate=mate.tag
	mate.rest_until=pet.due+4320
	pet.rest_until=mate.rest_until
	sim.memory(sim.player(),"La familia espera una cría de "+pet.name+" y "+mate.name)
	return true
static func hour(sim,h):
	if not h.pets: return
	ensure(h)
	for pet in h.pets.duplicate():
		if sim.hour()==0: pet.food=maxi(0,pet.food-24)
		if sim.hour()%3==0:
			pet.fun=maxi(0,pet.fun-(2 if pet.trait==1 else 4))
			if pet.food<20 or pet.fun<10: pet.health=maxi(0,pet.health-5)
			if pet.health<35 and pet.health>=30 and h.id==sim.household().id:
				sim.tell(pet.name+" necesita atención veterinaria")
		pet.energy=clampi(pet.energy+(9 if sim.hour()<7 else -2),0,100)
		if pet.due>=0 and sim.s.time>=pet.due and h.pets.size()<8:
			var mate=find(h,pet.mate)
			pet.due=-1
			if not mate: continue
			var pup={"name":"Cría de "+pet.name,"species":pet.species,"food":100,"health":100,"link":15,"born":sim.s.time,"family":[pet.tag,mate.tag],"coat":mate.coat if h.pet_seq%2 else pet.coat}
			h.pets.append(pup)
			ensure(h)
			sim.memory(sim.s.people[h.members.front()],"Ha nacido "+pup.name)
