extends "weather.gd"

func capture():
	if OS.get_environment("BRISA_CAPTURE").is_empty():
		quit(2)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	g.screen("Mundos")
	g.cover.buttons[4].pressed.emit()
	g.cover.seasons[3].pressed.emit()
	await g.snap("110-Estacion")
	g.cover.play.pressed.emit()
	assert(g.ui.dresser.draft.occasion==7)
	g.ui.dresser.accept()
	assert(g.sim.day()==0 and g.sim.season()==3)
	g.follow=false
	g.pitch=.035
	g.yaw=.75
	g.focus=g.people[0].position+Vector3.UP*1.27
	g.distance=2.04
	g.view()
	g.weather_view(.12)
	await g.snap("111-Dia-uno")
	g.focus=Vector3(-1.7,1.8,-5.7)
	g.distance=8.6
	g.yaw= -.54
	g.pitch=.057
	g.view()
	g.screen("El tiempo")
	await g.snap("112-Prevision-inicial")
	print("WINTER_START_OK")
	await g.close_game()
