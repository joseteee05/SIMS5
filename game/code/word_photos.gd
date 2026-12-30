extends RefCounted

const Photos=preload("visit_photos.gd")
const N=preload("nursery.gd")
const View=preload("nursery_view.gd")

static func press(g,label):
	for item in g.ui.overlay.find_children("*","Button",true,false):
		if item.text==label:
			item.pressed.emit()
			return true
	return false

static func advance(g,point):
	for i in 550:
		g.advance_frame(.05)
		var parent=g.sim.player()
		if View.ready(parent) and N.SPANS[N.TEACH]-parent.tasks.front().left+g.accum>=point: return true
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
	if not N.request(l,"Sol",true):
		await g.close_game(5)
		return
	var child=l.s.people.back()
	child.minutes_old=56*N.DAY-1
	l.tick()
	View.focus_child(g,child.id,true)
	g.advance_frame(.03)
	g.ui.show_child(child.id)
	if not press(g,N.TEACH):
		await g.close_game(6)
		return
	await Photos.capture(g,"156-Palabras",true)
	if not press(g,"Flor") or not advance(g,3.67):
		await g.close_game(7)
		return
	var model=g.nursery_views[child.id]
	var card=model.lesson
	var rot=g.room.rotation.y
	g.focus=model.to_global(Vector3(0,.71,-.25))
	g.yaw=rot+1.23
	g.pitch=.255
	g.distance=2.19
	await Photos.capture(g,"157-Leccion")
	g.focus=card.global_position+Vector3.UP*.075
	g.pitch=.2
	g.yaw=rot+.64
	g.distance=1.46
	var old=g.cam.fov
	g.cam.fov=27
	await Photos.capture(g,"158-Flor")
	if not advance(g,6.63):
		await g.close_game(8)
		return
	g.focus=model.figure.head.global_position.lerp(card.global_position,.39)
	g.yaw=rot+2.32
	g.pitch=.213
	g.cam.fov=32
	g.distance=1.31
	await Photos.capture(g,"159-Respuesta")
	g.cam.fov=old
	for i in 140:
		if not l.player().tasks: break
		g.advance_frame(.1)
	if child.get("vocabulary",[])!=["flor"] or card.visible:
		await g.close_game(9)
		return
	g.ui.family_tree(child.id)
	await Photos.capture(g,"160-Recuerdo",true)
	print("WORD_PHOTOS_OK")
	await g.close_game()
