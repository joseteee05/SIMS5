extends "weather.gd"

func capture():
	if OS.get_environment("BRISA_CAPTURE").is_empty():
		quit(2)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	g.sim.start(4)
	g.sim.s.time=21*1440+13*60+17
	g.sim.s.autonomy=false
	g.reload_world()
	g.screen("El tiempo")
	g.ui.forecast_panel.edit_outfit(7)
	var d=g.ui.dresser
	assert(d.draft.suit==4 and d.draft.occasion==7)
	d.pick("shirt",0)
	await g.snap("102-Abrigo")
	d.accept()
	g.follow=false
	g.pitch=.035
	g.yaw=.75
	g.focus=g.people[0].position+Vector3.UP*1.27
	g.distance=2.04
	g.view()
	g.weather_view(.12)
	await g.snap("103-Bufanda")
	g.focus=Vector3(-1.7,1.8,-5.7)
	g.distance=8.6
	g.yaw= -.54
	g.pitch=.057
	g.view()
	g.screen("El tiempo")
	await g.snap("104-Invierno")
	print("WINTER_LOOK_OK")
	await g.close_game()
