extends Node3D
const City=preload("city.gd")
const Atlas=preload("atlas.gd")
var city
var cam=Camera3D.new()
var sun=DirectionalLight3D.new()
var env=Environment.new()
var focus=Vector3(0,2.4,-5.7)
var yaw=0.46
var pitch=0.26
var distance=17.8

func _ready():
	var stage=WorldEnvironment.new()
	stage.environment=env
	add_child(stage)
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	var sky=ProceduralSkyMaterial.new()
	sky.sky_top_color=Color("4b9ede")
	sky.sky_horizon_color=Color("cbe4fb")
	sky.sky_curve=0.28
	env.sky.sky_material=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("d4e5ff")
	env.ambient_light_energy=0.65
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=0.94
	env.tonemap_white=4
	env.fog_enabled=true
	env.fog_light_color=Color("c1e1f2")
	env.fog_density=0.0007
	env.fog_sky_affect=0.08
	env.ssao_enabled=true
	env.ssao_radius=1.1
	env.ssao_intensity=3
	add_child(sun)
	sun.rotation_degrees=Vector3(-49,-35,0)
	sun.light_energy=1.65
	sun.light_color=Color("fff1d2")
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=96
	sun.shadow_blur=1.7
	add_child(cam)
	cam.fov=41
	city=City.new()
	add_child(city)
	city.paint(0)
	view()
	if "--shot" in OS.get_cmdline_user_args():
		for i in 3: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/workspace/Capturas/02-Cafe.png")
		get_tree().quit()
func view():
	cam.position=focus+Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*distance
	cam.look_at(focus)
