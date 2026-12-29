extends RefCounted

const V=preload("visits.gd")
const View=preload("nursery_view.gd")
const N=preload("nursery.gd")
const Photos=preload("visit_photos.gd")

static func shot(g,label):
	await Photos.capture(g,label)

static func scene(g,at):
	for i in 400:
		g.advance_frame(.10)
		var parent=g.sim.player()
		if not View.ready(parent): continue
		var t=parent.tasks.front()
		if 1.-(t.left-g.accum)/N.SPANS[t.verb]>=at: return true
	return false

static func run(g):
	g.frozen=true
	var l=g.sim
	l.start()
	l.s.autonomy=false
	l.s.active=l.s.greenvale_family+1
	var clara=l.player()
	var child=l.s.people[clara.id+2]
	l.s.time=child.birthday*1440-1
	l.tick()
	l.s.time+=16*60
	g.update_sky(true)
	g.screen("")
	if not V.start(l,clara.id,[clara.id-1,child.id,clara.partner],child.id) or not Photos.advance(g,V.TEA,13.43):
		await g.close_game(5)
		return
	g.focus=g.room.to_global(Vector3(2.295,1.184,.079))
	g.yaw=g.room.rotation.y-.116
	g.distance=1.69
	g.pitch=.14
	await shot(g,"138-Falda")
	for i in 410:
		g.advance_frame(.1)
		if not l.s.visits: break
	if l.s.visits or not N.request(l,"Sol",true):
		await g.close_game(6)
		return
	var sol=l.s.people.back()
	sol.minutes_old=56*N.DAY-1
	l.s.time=l.day()*1440+19*60
	l.tick()
	g.update_sky(true)
	if not N.care(l,clara,sol.id,N.READ) or not scene(g,.245):
		await g.close_game(7)
		return
	var node=g.nursery_views[sol.id]
	await shot(g,"139-Cuento")
	var spot=node.global_position
	g.focus=spot+Vector3(.041,.629,-.259)
	g.distance=1.26
	g.yaw=.06
	g.pitch=.93
	if not scene(g,.45) or node.bedtime.book.opening!=1:
		await g.close_game(8)
		return
	await shot(g,"140-Luna")
	g.focus=spot+Vector3(.04,.57,-.15)
	g.yaw=1.435
	g.pitch=.219
	g.distance=1.47
	if not scene(g,.612) or node.bedtime.book.opening!=2:
		await g.close_game(9)
		return
	await shot(g,"141-Lectura")
	for i in 102: g.advance_frame(.1)
	if not node.bedtime.cover.visible or sol.get("book_days",0)!=1:
		await g.close_game(10)
		return
	# Clara leaves the mat by walking to a free point in the room.
	if not l.Use.go(l,clara,g.city.open_lot,g.room.to_global(Vector3(0.,.18,1.9))):
		await g.close_game(11)
		return
	for i in 120:
		g.advance_frame(.10)
		if not clara.tasks: break
	g.focus=spot+Vector3(0,.201,0.)
	g.pitch=.81
	g.yaw=3.07
	g.distance=1.25
	await shot(g,"142-Siesta")
	print("BEDTIME_OK")
	await g.close_game()
