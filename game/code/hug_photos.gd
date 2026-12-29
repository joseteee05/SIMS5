extends RefCounted

const Photos=preload("visit_photos.gd")
const N=preload("nursery.gd")
const View=preload("nursery_view.gd")

static func advance(g,t,when):
	for i in 550:
		g.advance_frame(.06)
		if View.ready(g.sim.player()) and t.outing.total-t.left+g.accum>=when: return true
	return false

static func run(g):
	g.frozen=true
	var l=g.sim
	l.start()
	l.switch_to(l.s.greenvale_family+1)
	l.s.autonomy=false
	g.screen("")
	l.s.time=15*60+45
	g.update_sky(true)
	var parent=l.player()
	if not N.request(l,"Sol",true):
		await g.close_game(5)
		return
	var child=l.s.people.back()
	child.minutes_old=56*N.DAY-1
	l.tick()
	if not N.care(l,parent,child.id,N.HUG):
		await g.close_game(6)
		return
	var t=parent.tasks.front()
	var route=t.outing
	if not advance(g,t,route.span*.23):
		await g.close_game(7)
		return
	var model=g.nursery_views[child.id]
	var f=model.figure
	var adult=g.people[parent.id]
	var forward=route.facing
	g.focus=f.global_position+Vector3.UP*.026
	g.yaw=f.global_rotation.y+.52
	g.distance=1.69
	g.pitch=.24
	await Photos.capture(g,"143-Paseo")
	if not advance(g,t,route.span*.63):
		await g.close_game(8)
		return
	g.focus=f.global_position.lerp(adult.global_position+Vector3.UP*.53,.49)
	g.yaw=forward+1.18
	g.distance=2.64
	g.pitch=.56
	await Photos.capture(g,"144-Encuentro")
	if not advance(g,t,route.span+2.7):
		await g.close_game(9)
		return
	g.focus=f.global_position.lerp(adult.global_position+Vector3.UP*.81,.38)
	g.yaw=forward+1.346
	g.distance=1.88
	g.pitch=.44
	await Photos.capture(g,"145-Abrazo")
	g.focus=f.head.global_position+Vector3(.126,.012,0.)
	g.yaw=forward+1.99
	g.pitch=.249
	g.distance=1.24
	await Photos.capture(g,"146-Caricia")
	if not advance(g,t,route.total-route.span*.43):
		await g.close_game(10)
		return
	g.focus=f.global_position+Vector3.UP*.036
	g.yaw=f.global_rotation.y-.6
	g.distance=1.95
	g.pitch=.29
	await Photos.capture(g,"147-Regreso")
	for i in 180:
		if not parent.tasks: break
		g.advance_frame(.1)
	if child.get("hug_days",0)!=1 or f.position.length_squared()>1.:
		await g.close_game(11)
		return
	print("HUG_PHOTOS_OK")
	await g.close_game()
