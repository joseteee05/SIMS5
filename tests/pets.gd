extends SceneTree
const Life=preload("res://code/life.gd")
const Pets=preload("res://code/pets.gd")
const Save=preload("res://code/archive.gd")
func _init():
	var l=Life.new()
	l.start()
	l.s.autonomy=false
	var h=l.household()
	var p=l.player()
	for i in 6:
		assert(l.adopt(i,"Rayo "+str(i),2,1))
		var pet=h.pets.back()
		assert(Pets.schedule(l,pet,0) and not Pets.schedule(l,pet,1))
		l.finish(p,p.tasks.pop_front())
		assert(pet.bonds[p.id]>10)
		assert(Pets.schedule(l,pet,1))
		l.finish(p,p.tasks.pop_front())
		assert(pet.training==18)
		var walk=i in [0,1,5]
		assert(Pets.schedule(l,pet,2)==walk)
		if walk:
			assert(p.tasks[0].path.size()>0)
			l.finish(p,p.tasks.pop_front())
		pet.health=20
		assert(not Pets.schedule(l,pet,1))
		var start=h.money
		assert(Pets.schedule(l,pet,3))
		l.finish(p,p.tasks.pop_front())
		assert(pet.health==100 and h.money==start-45)
	assert(l.adopt(1,"Nube"))
	var first=h.pets[1]
	var second=h.pets[6]
	first.link=80
	second.link=80
	assert(Pets.pair(l,first,second))
	assert(not Pets.pair(l,first,second))
	var saved=h.money
	assert(not l.adopt(1,"Plaza reservada") and h.money==saved)
	assert(Save.save(98,l.s,"Prueba de mascotas"))
	assert(Save.load_slot(98).state.homes[0].pets[1].mate==second.tag)
	Save.remove(98)
	l.s.time+=2880
	Pets.hour(l,h)
	assert(h.pets.size()==8 and h.pets[7].family==[first.tag,second.tag])
	var child=h.pets[7]
	child.link=80
	assert(not Pets.can_pair(child,second,l.s.time+12000))
	assert(not l.adopt(1,"Casa llena"))
	print("PET_CARE_OK 6 VET_OK FAMILY_PET_OK")
	quit()
