extends SceneTree

const Life=preload("res://code/life.gd")
const N=Life.Nursery

func _initialize():
	var l=Life.new()
	l.start()
	var p=l.player()
	var q=l.s.people[1]
	assert(N.request(l,"Sol",true))
	var child=l.s.people.back()
	child.needs.fill(90.)
	child.needs[0]=48.
	l.plan(p)
	assert(p.tasks.size()==1 and p.tasks.front().verb==N.FEED)
	p.tasks.clear()
	child.needs[0]=20.
	assert(l.action("Dormir"))
	assert(l.queue(q,"Trabajar",null,70))
	N.wake(l,child)
	assert(p.tasks.front().verb=="Dormir" and q.tasks.front().verb=="Trabajar")
	p.tasks.clear()
	p.needs[1]=5.
	# Let the planner choose sleep without a hungry baby, then exercise the
	# automatic wake-up when no other adult in the home is free.
	child.needs[0]=80.
	l.s.time+=posmod(-l.s.time-1,13)
	l.tick()
	assert(p.tasks.size()==1 and p.tasks.front().automatic and p.tasks.front().verb=="Dormir")
	child.needs[0]=31.
	l.s.autonomy=false
	N.wake(l,child)
	assert(p.tasks.front().verb=="Dormir")
	l.s.autonomy=true
	N.wake(l,child)
	assert(p.tasks.front().verb==N.FEED and q.tasks.front().verb=="Trabajar")
	for i in 150:
		l.tick()
		if child.care_count: break
	assert(child.care_count==1 and child.needs[0]>65.)
	assert(l.action("Dormir"))
	p.tasks.front().automatic=true
	assert(l.queue(p,"Caminar"))
	child.needs[0]=12.
	N.wake(l,child)
	assert(p.tasks.size()==2 and p.tasks.front().verb=="Dormir")
	print("RESERVE_OK AUTO_WAKE_OK PLAYER_QUEUE_OK")
	quit()
