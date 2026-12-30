extends RefCounted

const Atlas=preload("atlas.gd")
const Wardrobe=preload("wardrobe.gd")
const FEATURES=["Cheek","Nose","Mouth","Chin","Eyes"]

static func relatives(sim,p):
	var result={}
	var stack=p.parents.duplicate()
	while stack:
		var id=stack.pop_back()
		if id==p.id or id in result or id<0 or id>=sim.s.people.size(): continue
		result[id]=true
		stack.append_array(sim.s.people[id].parents)
	return result

static func related(sim,p,q):
	if p.id==q.id: return true
	var a=relatives(sim,p)
	var b=relatives(sim,q)
	if q.id in a or p.id in b: return true
	for key in a:
		if key in b: return true
	return false

static func children(sim,id):
	var result=[]
	for p in sim.s.people:
		if id in p.parents: result.append(p.id)
	return result

static func bond(p,q,value):
	p.links[q.id]=value
	q.links[p.id]=value

static func inherited_value(p,key):
	if p.has(key): return p[key]
	if key not in FEATURES: return 0. if key=="freckles" else 1.
	var index=FEATURES.find(key)
	return .40*sin(p.id*2.351+index*4.29) if p.id>0 else [.19,-.21,.20,-.26,.27][index]

static func inherit(p,a,b,seed_value):
	var rng=RandomNumberGenerator.new()
	rng.seed=seed_value
	for k in ["hair","skin","iris"]:
		var parent=a if rng.randi_range(0,1)==1 else b
		p[k]=Wardrobe.iris(parent) if k=="iris" else parent[k]
	for k in FEATURES+["height","width","freckles"]:
		p[k]=lerpf(inherited_value(a,k),inherited_value(b,k),rng.randf_range(.18,.82))
	p.parents=[a.id,b.id]

# The García household lives in Casa Abril. The other parent lives in Casa
# Jacaranda. Only initialise new Greenvale starts, never rewrite an old save.
static func greenvale(sim):
	var members=sim.s.homes[6].members
	var grandmother=sim.s.people[members[0]]
	var mother=sim.s.people[members[1]]
	var teen=sim.s.people[members[2]]
	var child=sim.s.people[members[3]]
	var father=sim.s.people[sim.s.homes[12].members[0]]
	var porch=Atlas.doorstep(6)+Vector3.UP*.14
	var group=[grandmother,mother,teen,child,father]
	var looks=[
		["Inés García",71,3,1,1,3,4,1,2,1.01,.99,1,5,0],
		["Clara García",41,1,1,1,1,2,0,0,1.,1.02,0,0,2],
		["Ada García",15,3,1,0,6,3,1,0,.98,1.,2,2,3],
		["Lara García",8,1,1,1,6,0,3,1,1.,.98,0,4,4],
		["Leo Castro",43,0,2,0,2,0,2,1,1.04,.98,0,1,2]]
	for i in group.size():
		var p=group[i]
		var row=looks[i]
		var keys=["name","age","style","skin","hair","cut","suit","shirt","shoe","width","height","gait","trait","iris"]
		for k in keys.size(): p[keys[k]]=row[k]
		if i<4:
			p.pos=porch+Vector3([.61,-3.22,-4.21,-.57][i],0,.15)
			p.job= -1
			p.birthday=2+i*4
		p.diary.clear()
	grandmother.diary.append("Dejé mi taller en manos de Clara. Ahora les cuento a mis nietas cómo era Greenvale.")
	mother.parents=[grandmother.id]
	mother.job=12
	mother.diary.append("Conservo en Casa Abril los cuadernos de dibujo de mi madre.")
	mother.partner=father.id
	father.partner=mother.id
	bond(mother,father,79)
	for i in FEATURES.size():
		grandmother[FEATURES[i]]=[.43,-.32,.37,-.35,.27][i]
		mother[FEATURES[i]]=[.31,-.23,.41,-.26,.24][i]
		father[FEATURES[i]]=[-.28,.35,-.13,.37,-.23][i]
	mother.freckles=.55
	father.freckles=.06
	for p in [teen,child]:
		inherit(p,mother,father,307+p.id*417)
		bond(p,father,64)
		bond(p,grandmother,82 if p==child else 59)
		p.diary.append("Los domingos en Casa Abril, la abuela Inés nos cuenta una historia.")
	sim.s.greenvale_family=grandmother.id

# Leave space around the household on the pavement and distribute neighbours
# over reachable entrances. A shared address is still a shared address.
static func spread(sim):
	var taken={}
	var order=sim.s.people.duplicate()
	if sim.s.has("greenvale_family"):
		for id in sim.s.homes[6].members:
			order.erase(sim.s.people[id])
			order.push_front(sim.s.people[id])
	for p in order:
		if p.world not in taken: taken[p.world]=[]
		var occupied=taken[p.world]
		var porch=sim.s.has("greenvale_family") and p.world==0 and p.family!=6 and p.pos.distance_to(Atlas.doorstep(6))<5.
		if porch or overlaps(occupied,p.pos):
			for i in 120:
				var entry=(p.id*7+i)%20
				var side=[0.,-1.,1.,-2.,2.,3.][i/20]
				var pos=Atlas.doorstep(entry)+Vector3(side,.14,.15*Atlas.face(entry))
				if sim.s.has("greenvale_family") and p.world==0 and entry==6: continue
				if not overlaps(occupied,pos):
					p.pos=pos
					break
		occupied.append(p.pos)

static func overlaps(occupied,point):
	for pos in occupied:
		if pos.distance_squared_to(point)<.64: return true
	return false

static func can_tell(sim,p,q):
	return p.alive and q.alive and q.age>=6 and p.world==q.world and p.age>=18 and p.age>q.age and p.id in relatives(sim,q)

static func tell_story(sim,id):
	var p=sim.player()
	if id<0 or id>=sim.s.people.size(): return false
	var q=sim.s.people[id]
	if not can_tell(sim,p,q): return false
	if p.tasks or q.tasks:
		sim.tell("Esperad a terminar la acción en curso")
		return false
	var target=q.pos+Vector3(1.,0.,0.)
	if p.pos.distance_to(q.pos)<1.6 and p.pos.distance_to(q.pos)>.73: target=null
	if not sim.queue(p,"Contar una historia",target,14,q.id): return false
	var t=p.tasks.front()
	if t.end.distance_to(q.pos)>1.85:
		p.tasks.clear()
		sim.tell("Busca un espacio libre junto a tu familiar")
		return false
	sim.queue(q,"Escuchar",null,15,p.id)
	t.story=true
	q.tasks.front().listening=true
	return true

static func finish_story(sim,p,q):
	bond(p,q,mini(100,p.links.get(q.id,0)+8))
	for who in [p,q]:
		sim.soothe(who,5,36)
		sim.soothe(who,4,24)
		sim.emotion(who,"Inspiración",3)
	if preload("first_words.gd").story(sim,p,q): return
	var subjects=["la primera casa del barrio","la nevada que cerró la escuela","el viejo taller de la plaza"]
	var subject=subjects[p.get("stories",0)%subjects.size()]
	p.stories=p.get("stories",0)+1
	sim.memory(p,"Le conté a "+q.name+" la historia de "+subject)
	sim.memory(q,p.name+" me contó la historia de "+subject)
