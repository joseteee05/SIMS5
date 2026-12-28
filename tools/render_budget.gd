extends "weather.gd"

# Compare the same two views of the street, including the shadow pass of each.
# A software renderer is useful for primitive counts, not for estimating GPU speed.
var frames=0
var counts={}

func stats(view):
	var result=[]
	for pass_id in [Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_TYPE_SHADOW]:
		for what in [Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME]:
			result.append(view.get_render_info(pass_id,what))
	return result

func measure():
	var mirror=g.atmosphere.mirror
	if not mirror: return
	var front=stats(root)
	var reflected=stats(mirror)
	frames+=1
	counts={"main":front,"mirror":reflected,"total":front[1]+front[3]+reflected[1]+reflected[3]}
	print("FRAME ",frames," ",counts)

func capture():
	var path=OS.get_environment("BRISA_CAPTURE")
	if DisplayServer.get_name()=="headless" or not DirAccess.dir_exists_absolute(path) or FileAccess.file_exists(path+"/Metro.png"):
		push_error("Se necesita una ventana y una carpeta de captura sin Metro.png")
		quit(2)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	g.preferences.quality=2
	g.preferences.apply_image(g)
	RenderingServer.frame_post_draw.connect(measure)
	await scene(2,21*60+38,Vector3(-2,1.41,.63),1.52,.096,6.1,"Metro")
	RenderingServer.frame_post_draw.disconnect(measure)
	var saved=Image.load_from_file(path+"/Metro.png")
	if frames<2 or counts.main[1]<=0 or counts.mirror[1]<=0 or not saved or saved.get_size()!=root.size:
		push_error("Falta la imagen de la calle o el recuento de geometría")
		await g.close_game(3)
		return
	print("STREET_OK ",RenderingServer.get_current_rendering_method()," ",root.size," ",g.atmosphere.mirror.size," ",counts.total)
	await g.close_game()
