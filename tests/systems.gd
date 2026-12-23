extends SceneTree
const Life=preload("res://code/life.gd")
const D=preload("res://code/data.gd")
func _init():
	var l=Life.new()
	l.start()
	var p=l.player()
	var q=l.s.people[2]
	var h=l.household()
	h.money=250000
	l.s.autonomy=false
	for i in D.JOBS.size():
		l.s.time=(i*1440)+D.JOBS[i][2]*60
		assert(l.employ(i))
		assert(l.action("Trabajar"))
		assert(not l.action("Trabajar"))
		var t=p.tasks.pop_front()
		assert(t.left==D.JOBS[i][3]*60)
		var prev=h.money
		l.finish(p,t)
		assert(h.money>prev)
		assert(not l.action("Trabajar"))
	print("JOBS_OK ",D.JOBS.size())
	for i in D.FIRMS.size():
		l.open_firm(i,D.FIRMS[i])
		var f=h.firms.back()
		l.s.time=720
		l.trade(f,h)
		assert(f.sales>0 and f.cost>0 and f.stock<40)
		l.s.time=1320
		var amount=h.money
		l.trade(f,h)
		assert(amount==h.money)
	print("FIRMS_OK ",D.FIRMS.size())
	for i in D.DEGREES.size():
		l.enroll(i)
		for j in 6:
			assert(l.action("Estudiar"))
			l.finish(p,p.tasks.pop_front())
		assert(p.degree==i and p.course==-1)
	print("COURSES_OK ",D.DEGREES.size())
	for i in D.SKILLS.size():
		l.gain(p,i,99999)
		assert(l.level(p,i)==10)
	print("SKILLS_OK ",D.SKILLS.size())
	p.links[q.id]=90
	assert(l.romance(p,q))
	for action in ["Casarse","Divorciarse"]:
		assert(l.action(action,q.id))
		l.finish(p,p.tasks.pop_front())
		q.tasks.clear()
		assert(p.partner==(q.id if action=="Casarse" else -1))
		assert(q.partner==(p.id if action=="Casarse" else -1))
	assert(not l.romance(p,l.s.people[1]))
	assert(l.s.homes.size()==100 and l.s.people.size()==300)
	print("FAMILY_OK")
	for n in D.NEEDS.size():
		p.needs[n]=6.0
		assert(l.action(D.REMEDY[n]))
		l.finish(p,p.tasks.pop_front())
		assert(p.needs[n]>60)
	var balance=h.money
	assert(not l.adopt(0,"  ") and h.money==balance)
	for i in D.PETS.size(): assert(l.adopt(i,"Rayo "+str(i)))
	assert(h.pets.size()==D.PETS.size() and h.money==balance-85*D.PETS.size())
	l.s.time=1439
	l.tick()
	for pet in h.pets:
		assert(pet.food==76 and l.feed(pet))
		assert(pet.food==100 and pet.link==18)
	h.money=0
	assert(not l.feed(h.pets[0]) and not l.adopt(0,"Luz"))
	print("PETS_OK ",D.PETS.size())
	print("NEEDS_OK")
	quit()
