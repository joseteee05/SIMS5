extends SceneTree
# Drive the editor and the same queue used by the wardrobe in the household menu.
func _initialize(): start.call_deferred()

func pick(d,key,index):
	d.menus[key].select(index)
	d.menus[key].item_selected.emit(index)

func start():
	if OS.get_environment("BRISA_CAPTURE").is_empty():
		quit(2)
		return
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	g.sim.s.autonomy=false
	g.screen("Personaje")
	var d=g.ui.dresser
	d.controls.freckles.value=.67
	d.pick("iris",3)
	d.pick("hair",0)
	await g.snap("85-Modelar")
	d.choose(1)
	pick(d,"cut",7)
	await g.snap("86-Estilo")
	d.choose(3)
	pick(d,"occasion",1)
	await g.snap("87-Formal")
	d.choose(2)
	pick(d,"gait",2)
	await g.snap("88-Cuerpo")
	d.accept()
	g.focus=g.people[0].position+Vector3.UP*1.35
	g.pitch=.035
	g.yaw=.78
	g.distance=1.96
	g.view()
	g.screen("Armario")
	await g.snap("89-Armario")
	g.ui.dress_for(0)
	g.frozen=false
	for i in 18: g._process(.15)
	g.frozen=true
	if g.sim.player().occasion!=0 or g.sim.player().suit!=0:
		push_error("La orden no aplicó la ropa guardada")
		quit(3)
		return
	await g.snap("90-Diario")
	g.screen("Personaje")
	d=g.ui.dresser
	pick(d,"cut",3)
	pick(d,"occasion",1)
	d.pick("hair",1)
	d.accept()
	g.screen("")
	g.view()
	await g.snap("91-Salida")
	print("WARDROBE_SCENE_OK")
	await g.close_game()
