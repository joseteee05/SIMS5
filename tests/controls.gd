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
	g.ui.widgets.sky.pressed.emit()
	assert(g.ui.page=="El tiempo")
	var panel=g.ui.forecast_panel
	var clock=g.sim.s.time
	for world in 6:
		panel.place_list.item_selected.emit(world)
		assert(panel.world==world and panel.hours.size()==5 and panel.days.size()==5)
		assert(panel.summary==g.sim.Climate.frame(world,clock,g.sim.s.length))
		assert(g.sim.world()==0 and g.sim.s.time==clock)
		for day in panel.days:
			assert(day[2]<=day[1].temp and day[1].temp<=day[3])
	g.screen("")
	g.sim.s.time=13*60+40
	g.update_sky()
	g.weather_view(.12)
	assert(g.storms.emitting and g.storms.name=="rain" and g.city.traffic<1.)
	var original_amount=g.storms.amount_ratio
	assert(is_instance_valid(g.atmosphere.reflection))
	assert(g.atmosphere.reflection.cull_mask==1)
	for material in g.atmosphere.surfaces: assert(material.get_shader_parameter("planar"))
	var focus=g.focus
	g.focus+=Vector3(1.,0.,0.)
	g.follow=false
	g.frozen=false
	var original_speed=g.sim.s.speed
	g.sim.s.speed=0
	g._process(.01)
	assert(g.atmosphere.last_pose.is_equal_approx(g.cam.global_transform))
	g.frozen=true
	g.sim.s.speed=original_speed
	g.focus=focus
	g.follow=true
	g.view()
	for quality in [1,0]:
		g.preferences.change_quality(quality,g)
		assert(g.storms.amount_ratio<original_amount)
		assert(g.atmosphere.mirror.render_target_update_mode==SubViewport.UPDATE_DISABLED)
		for material in g.atmosphere.surfaces: assert(not material.get_shader_parameter("planar"))
	g.preferences.change_quality(2,g)
	assert(is_equal_approx(g.storms.amount_ratio,original_amount))
	for material in g.atmosphere.surfaces: assert(material.get_shader_parameter("planar"))
	g.sim.s.time=21*1440+13*60+17
	g.update_sky()
	assert(g.storms.emitting and g.storms.name=="snow")
	assert(g.sim.s.weather==g.sim.Climate.SNOW)
	assert(g.atmosphere.snow_mm>0. and g.city.traffic<g.sim.Climate.DRIVING[g.sim.Climate.SNOW])
	for material in g.atmosphere.powdered: assert(material.get_shader_parameter("cover")>0.)
	var before=g.sim.player().duplicate(true)
	g.screen("El tiempo")
	panel=g.ui.forecast_panel
	assert(panel.outfit_button and not panel.outfit_button.disabled)
	panel.outfit_button.pressed.emit()
	assert(g.ui.page=="Personaje" and g.ui.dresser.draft.occasion==7)
	key(g,KEY_ESCAPE)
	assert(g.sim.player()==before)
	g.sim.s.time=clock
	g.update_sky()
	g.weather_view(.1)
	assert(not g.storms.emitting and g.city.traffic==1.)
	for material in g.atmosphere.powdered: assert(material.get_shader_parameter("cover")==0.)
	print("FORECAST_UI_OK REFLECTIONS_OK")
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
	for lot in 20:
		if g.Atlas.kind(g.sim.world(),lot)=="music":
			g.inside(lot)
			break
	assert(g.room and g.music.context=="club")
	var speaker=g.room.places.filter(func(item):return item[0]==10)[0]
	var point=g.cam.unproject_position(g.room.to_global(speaker[1]+Vector3.UP*.75))
	g.click(point)
	assert(g.ui.page=="Radio" and g.ui.speaker==speaker)
	g.ui.radio_panel.listen("Escuchar música")
	var listening=g.sim.player().tasks.pop_back()
	assert(listening.item_lot==g.city.open_lot and listening.verb=="Escuchar música")
	g.sim.player().needs[4]=10
	g.sim.finish(g.sim.player(),listening)
	assert(g.sim.player().needs[4]==46)
	g.click(point)
	g.ui.radio_panel.listen("Bailar")
	assert(g.sim.player().tasks.pop_back().skill==18)
	g.music.tune("")
	g.outside()
	print("SPEAKER_OK")
	g.screen("Armario")
	g.ui.open_clothes()
	var editor=g.ui.dresser
	assert(editor.active==3)
	editor.choose(0)
	for name in editor.Actor.FEATURES:
		var at=g.portrait.landmark(name)
		var prev=editor.draft[name]
		var press=InputEventMouseButton.new()
		press.pressed=true
		press.button_index=MOUSE_BUTTON_LEFT
		press.position=at
		g._unhandled_input(press)
		assert(editor.dragging==name)
		var move=InputEventMouseMotion.new()
		move.position=at+Vector2(18,0)
		move.button_mask=MOUSE_BUTTON_MASK_LEFT
		g._unhandled_input(move)
		assert(editor.draft[name]>prev)
		press.pressed=false
		g._unhandled_input(press)
		assert(editor.dragging=="")
	editor.selected(7,"cut")
	editor.selected(1,"occasion")
	editor.controls.freckles.value=.62
	editor.accept()
	var owner=g.sim.player()
	assert(owner.cut==7 and owner.suit==2 and owner.looks.size()==2)
	g.screen("Armario")
	g.ui.dress_for(0)
	assert(owner.tasks.back().outfit==0)
	for i in 3: g.sim.tick()
	assert(owner.occasion==0 and owner.suit==0 and owner.cut==7)
	assert(g.people[owner.id].rig.has_node("Suit0"))
	g.screen("Personaje")
	g.ui.dresser.selected(0,"cut")
	g.ui.dresser.selected(1,"occasion")
	g.screen("")
	assert(owner.cut==7 and owner.occasion==0 and owner.looks.size()==2)
	print("SCULPT_OK CLOSET_OK")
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
	var old_clock=g.sim.s.time
	var old_world=g.sim.world()
	var old_weather=g.sim.s.weather
	g.screen("Mundos")
	g.cover.buttons[4].pressed.emit()
	g.cover.seasons[3].pressed.emit()
	assert(g.atmosphere.state.kind==g.sim.Climate.SNOW)
	key(g,KEY_ESCAPE)
	assert(g.sim.world()==old_world and g.sim.s.time==old_clock and g.sim.s.weather==old_weather)
	assert(g.atmosphere.state==g.sim.forecast())
	g.screen("Mundos")
	g.cover.buttons[4].pressed.emit()
	g.cover.seasons[3].pressed.emit()
	var shown=g.atmosphere.state
	g.cover.play.pressed.emit()
	assert(g.ui.page=="Personaje" and g.ui.dresser.draft.occasion==7)
	g.ui.dresser.accept()
	assert(g.sim.day()==0 and g.sim.season()==3 and g.sim.world()==4)
	assert(g.people[0].rig.has_node("Scarf") and g.atmosphere.state==shown)
	g.screen("El tiempo")
	assert(g.ui.forecast_panel.summary==shown)
	assert(g.ui.forecast_panel.hours[0]==g.sim.forecast(43))
	assert(g.ui.forecast_panel.days[0][1]==g.sim.forecast(1440+43))
	print("SEASON_PICKER_OK FIRST_DAY_OK")
	await g.close_game()
