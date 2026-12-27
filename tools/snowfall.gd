extends "weather.gd"

func outdoor(time,label):
	await scene(4,time,Vector3(-1.35,1.66,-3.95),-.57,.145,8.05,label)
	print("SNOW_MM ",label," ",snappedf(g.atmosphere.snow_mm,.1))

func capture():
	if OS.get_environment("BRISA_CAPTURE").is_empty():
		quit(2)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	var start=21*1440+12*60
	await outdoor(start-25,"105-Antes")
	await outdoor(start+55,"106-Primeros-copos")
	await outdoor(start+219,"107-Nieve-acumulada")
	g.screen("El tiempo")
	await g.snap("108-Espesor")
	await outdoor(start+52*60+1,"109-Despejado")
	print("SNOW_SCENE_OK")
	await g.close_game()
