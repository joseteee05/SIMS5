extends SceneTree

func _initialize(): capture.call_deferred()

func capture():
	if OS.get_environment("BRISA_CAPTURE").is_empty():
		quit(2)
		return
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	current_scene=game
	game.frozen=true
	game.sim.s.autonomy=false
	game.screen("")
	game.audio_enabled=true
	game.music.enabled=true
	game.music.stop()
	game.screen("Radio")
	game.ui.radio_panel.toggle()
	game.ui.radio_panel.skip()
	game.focus=game.people[0].position+Vector3.UP*1.35
	game.pitch=.04
	game.yaw=.78
	game.distance=2.1
	game.view()
	await game.snap("92-Radio")
	print("RADIO_SCENE_OK")
	await game.close_game()
