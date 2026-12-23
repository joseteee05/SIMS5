extends SceneTree
func _initialize():
	start.call_deferred()
func start():
	var scene = load("res://main.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	for i in 6: await process_frame
	for b in scene.find_children("*","Button",true,false):
		if b.text.strip_edges()=="Salir" and b.is_visible_in_tree() and not b.disabled:
			print("EXIT_BUTTON_VISIBLE")
			b.pressed.emit()
			return
	print("NO_BUTTON")
	quit(1)
