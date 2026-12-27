extends "weather.gd"

func capture():
	if OS.get_environment("BRISA_CAPTURE").is_empty() or RenderingServer.get_current_rendering_method()!="forward_plus":
		quit(2)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	await scene(2,21*60+38,Vector3(-2,1.41,.63),1.52,.096,6.1,"100-Noche-Forward")
	await scene(2,3*1440+6*60+23,Vector3(-1,2.4,.51),-1.42,.022,8.6,"101-Niebla-Forward")
	print("FORWARD_WEATHER_OK")
	await g.close_game()
