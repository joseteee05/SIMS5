extends SceneTree
var g
func _initialize(): capture.call_deferred()

func scene(world,time,target,yaw,pitch,distance,shot):
	if g.sim.world()!=world or g.city.season!=g.sim.Climate.season_at(time,7):
		g.sim.start(world)
		g.sim.s.time=time
		g.reload_world()
	g.sim.s.time=time
	g.sim.s.autonomy=false
	g.screen("")
	g.follow=false
	g.focus=target
	g.distance=distance
	g.yaw=yaw
	g.pitch=pitch
	g.view()
	g.update_sky(true)
	g.weather_view(.1)
	g.ui.refresh()
	await process_frame
	await g.snap(shot)
	print("WEATHER_SCENE ",shot," ",g.sim.Climate.NAMES[g.sim.s.weather])

func capture():
	if OS.get_environment("BRISA_CAPTURE").is_empty():
		quit(2)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	await scene(2,21*60+38,Vector3(-2,1.41,.63),1.52,.096,6.1,"93-Tormenta")
	await scene(2,9*60+18,Vector3(-2,1.41,.63),1.52,.096,6.1,"94-Manana")
	await scene(5,18*60+31,Vector3(14,2.4,50.7),1.64,.077,8.6,"95-Atardecer")
	await scene(0,14*60+28,Vector3(-1.7,1.8,-5.7),-.54,.057,8.6,"96-Lluvia")
	await scene(0,14*1440+9*60+20,Vector3(-1.7,1.8,-5.7),-.54,.057,8.6,"97-Otono")
	await scene(4,21*1440+13*60+17,Vector3(-1.7,1.8,-5.7),-.54,.057,8.6,"98-Nieve")
	g.screen("El tiempo")
	await g.snap("99-Prevision")
	print("FORECAST_SCENE_OK")
	await g.close_game()
