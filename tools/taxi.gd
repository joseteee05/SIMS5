extends SceneTree

var g

func _initialize(): capture.call_deferred()

func advance(minutes):
	for i in minutes:
		g.sim.tick()
		g.sync_taxi()
		g.city.motion(1./1.5)
	g.update_sky(true)
	g.ui.refresh()

func street(label,angle,elevation,radius):
	g.follow=false
	g.focus=g.city.service_car.position+Vector3.UP*.89
	g.distance=radius
	g.yaw=angle
	g.pitch=elevation
	g.view()
	g.weather_view(.12)
	await process_frame
	await g.snap(label)
	print("TAXI_SCENE ",label," ",g.sim.now()," ",g.city.service_car.position)

func capture():
	if DisplayServer.get_name()=="headless" or OS.get_environment("BRISA_CAPTURE").is_empty():
		quit(2)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	g.sim.start(2)
	g.sim.s.autonomy=false
	g.sim.s.time=1296
	g.reload_world()
	g.ui.choose_lot(4)
	await g.snap("115-Reserva")
	var buttons=g.ui.pane.find_children("*","Button",true,false)
	var hire=buttons.filter(func(b):return b.text.begins_with("Pedir taxi"))
	if hire.size()!=1:
		await g.close_game(3)
		return
	hire[0].pressed.emit()
	advance(1)
	await street("116-Recogida",-.97,.118,7.88)
	advance(2)
	await street("117-En-marcha",-1.92,.133,7.83)
	advance(2)
	await street("118-Cruce",.91,.25,9.3)
	print("TAXI_CAPTURE_OK")
	await g.close_game()
