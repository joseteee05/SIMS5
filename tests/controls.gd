extends SceneTree
func _initialize(): run.call_deferred()
func key(g,code):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	g._unhandled_input(e)
func run():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated" or FileAccess.file_exists("user://preferencias.cfg"):
		push_error("Ejecuta esta prueba con tools/test.sh y un perfil aislado")
		quit(2)
		return
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	g.screen("")
	key(g,KEY_R)
	assert(g.ui.page=="Recetario")
	key(g,KEY_ESCAPE)
	g.inside(g.sim.household().lot)
	g.build_item=0
	var old=g.build_angle
	key(g,KEY_R)
	assert(g.ui.page=="" and is_equal_approx(g.build_angle,old+PI/2))
	key(g,KEY_ESCAPE)
	g.screen("")
	g.outside()
	print("HOTKEY_OK")
	var box=g.city.sight_boxes[0]
	var axis=Vector3.BACK
	var focal=box.get_center()-axis*(box.size.z*.5+2.)
	var clear=g.city.follow_distance(focal,axis,7.)
	assert(clear>1.8 and clear<2.)
	assert(is_equal_approx(g.city.follow_distance(focal,-axis,7.),7.))
	var tree=g.city.camera_trees.front()
	var center=tree.position+Vector3.UP*1.1
	g.city.place_camera(center+axis*2.,center-axis*2.,true)
	assert(not tree.visible)
	g.city.place_camera(center+axis*2.,center-axis*2.,false)
	assert(tree.visible)
	print("OCCLUSION_OK")
	for speed in [1,4,12]:
		g.sim.start()
		g.reload_world()
		g.sim.s.autonomy=false
		g.sim.s.speed=speed
		key(g,KEY_R)
		g.ui.kitchen_panel.order(0)
		var chef=g.sim.player()
		var frames=0
		g.frozen=false
		for i in 320:
			g._process(.15)
			var actor=g.people[0]
			if chef.tasks.is_empty(): break
			var t=chef.tasks.front()
			if t.get("shown",false):
				assert(actor.position.distance_to(t.indoors)<.05)
				assert(actor.utensils and actor.utensils.visible)
				frames+=1
			elif t.get("approach",0)>0:
				assert(t.left==5)
		g.frozen=true
		assert(frames>0 and g.sim.household().fridge.size()==1)
		g.outside()
		print("COOK_FAST_OK ",speed)
	g.go_to_person()
	g.screen("Refugio")
	g.sim.adopt(1,"Mila",2,3)
	g.sim.adopt(0,"Bruno",1,2)
	g.refresh_pets()
	g.see_pet(0)
	assert(g.pet_camera==0)
	key(g,KEY_P)
	assert(g.ui.page=="Foto")
	key(g,KEY_P)
	assert(g.pet_camera==0)
	key(g,KEY_F)
	assert(g.follow and g.pet_camera<0)
	g.screen("Ajustes")
	g.preferences.change_quality(0,g)
	g.preferences.change_volume(.29,"music",g)
	g.screen("")
	assert(not g.sun.shadow_enabled)
	var other=load("res://code/preferences.gd").new()
	other.load_file()
	assert(other.quality==0 and is_equal_approx(other.music,.29))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(other.PATH))
	print("CAMERA_RESTORE_OK SETTINGS_RELOAD_OK")
	await g.close_game()
