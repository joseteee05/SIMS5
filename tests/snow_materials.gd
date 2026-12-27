extends SceneTree

const Studio=preload("res://code/studio.gd")

func _initialize(): render.call_deferred()

func sample():
	for i in 3: await RenderingServer.frame_post_draw
	var frame=root.get_texture().get_image()
	var levels=[]
	for lane in 2:
		var light=0.
		for x in 20:
			for y in 20:
				var u=.5*lane+.10+.015*x
				var v=.25+.025*y
				light+=frame.get_pixel(int(u*frame.get_width()),int(v*frame.get_height())).get_luminance()
		levels.append(light/400.)
	return levels

func render():
	if DisplayServer.get_name()=="headless":
		quit(2)
		return
	var scene=Node3D.new()
	root.add_child(scene)
	var camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=2.
	camera.position=Vector3.UP*3.
	camera.rotation.x=-PI*.5
	scene.add_child(camera)
	var sun=DirectionalLight3D.new()
	sun.rotation.x=-PI*.45
	scene.add_child(sun)
	var materials=[]
	var noise=FastNoiseLite.new()
	var drift=ImageTexture.create_from_image(noise.get_image(64,64))
	for key in ["asphalt","grass"]:
		var tile=MeshInstance3D.new()
		tile.mesh=Studio.shape(key)
		tile.scale=Vector3(2.,.18,2.)
		tile.position.x=-1. if key=="asphalt" else 1.
		scene.add_child(tile)
		var material=tile.mesh.material
		material.set_shader_parameter("drift_map",drift)
		material.set_shader_parameter("powder",preload("res://art/surfaces/snow_02_diff_1k.jpg"))
		material.set_shader_parameter("powder_normal",preload("res://art/surfaces/snow_02_nor_gl_1k.jpg"))
		materials.append(material)
	var bare=await sample()
	for m in materials: m.set_shader_parameter("cover",1.)
	var white=await sample()
	print("SNOW_LIGHT ",bare," -> ",white)
	Studio.shapes.clear()
	for i in 2:
		if white[i]<=bare[i]+.05:
			push_error("La nieve no se distingue sobre la superficie")
			quit(3)
			return
	print("SNOW_MATERIAL_OK ",RenderingServer.get_current_rendering_method())
	quit()
