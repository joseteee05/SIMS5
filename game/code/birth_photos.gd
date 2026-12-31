extends RefCounted

const Photos=preload("visit_photos.gd")
const Controls=preload("word_photos.gd")
const Birth=preload("birth.gd")
const View=preload("nursery_view.gd")

static func step(g,until):
	for i in 1450:
		g.advance_frame(.10)
		if g.sim.s.time+g.accum>=until: return true
	return false

static func run(g):
	g.frozen=true
	var l=g.sim
	l.start()
	l.switch_to(l.s.greenvale_family+1)
	l.s.autonomy=false
	l.s.time=15*60+38
	var p=l.player()
	if not l.Nursery.request(l,"Sol",false):
		await g.close_game(5)
		return
	var plan=l.s.expected[p.family]
	for offset in [2880,1440,121]:
		l.s.time=plan.due-offset-1
		l.tick()
	g.update_sky(true)
	g.screen("Crianza")
	if not Controls.press(g,Birth.PLAN) or not Controls.press(g,"Ver la cuna"):
		await g.close_game(6)
		return
	g.advance_frame(.05)
	await Photos.capture(g,"161-Cuna")
	g.ui.set_speed(12)
	if not step(g,plan.due-14.17) or not Birth.ready(p):
		await g.close_game(7)
		return
	g.ui.set_speed(1)
	var spot=g.room.to_global(plan.spot)
	var rot=g.room.rotation.y
	g.yaw=rot+.77
	g.focus=spot+Vector3(0,1.08,-.27).rotated(Vector3.UP,rot)
	g.pitch=.203
	g.distance=2.46
	await Photos.capture(g,"162-Espera")
	if not step(g,plan.due+3.) or not View.ready(p):
		await g.close_game(8)
		return
	var child=l.s.people.back()
	var cot=g.nursery_views[child.id]
	await Photos.capture(g,"163-Bienvenida")
	var fov=g.cam.fov
	if not step(g,plan.due+9.4):
		await g.close_game(9)
		return
	g.focus=cot.figure.head.global_position.lerp(g.people[p.id].to_global(Vector3(0.,1.54,.18)),.33)
	g.cam.fov=33
	g.pitch=.46
	g.yaw=rot+.36
	g.distance=1.33
	await Photos.capture(g,"164-En-brazos")
	if not step(g,plan.due+26.) or child.get("first_arms",-1)!=p.id:
		await g.close_game(10)
		return
	g.cam.fov=fov
	View.focus_child(g,child.id,true)
	await Photos.capture(g,"165-Descanso")
	g.ui.family_tree(child.id)
	await Photos.capture(g,"166-Arbol",true)
	print("BIRTH_PHOTOS_OK")
	await g.close_game()
