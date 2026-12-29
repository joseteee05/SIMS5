extends SubViewport
const Actor=preload("actor.gd")
var identity=[]
var model
var lens=Camera3D.new()
func _ready():
	size=Vector2i(320,320)
	own_world_3d=true
	transparent_bg=true
	msaa_3d=Viewport.MSAA_4X
	render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(lens)
	lens.fov=27
	lens.environment=Environment.new()
	lens.environment.background_mode=Environment.BG_COLOR
	lens.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	lens.environment.ambient_light_color=Color("dfecff")
	lens.environment.ambient_light_energy=.38
	lens.environment.tonemap_exposure=.87
	lens.environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	for info in [[-35,-32,"ffe6cc",1.12],[-12,62,"bee8ff",.28],[-29,154,"ffe3a3",2.0]]:
		var light=DirectionalLight3D.new()
		light.rotation_degrees=Vector3(info[0],info[1],0)
		light.light_energy=info[3]
		light.light_color=Color(info[2])
		add_child(light)
func headshot(p):
	var face=[p.id,p.style,p.skin,p.shirt,p.hair,p.width,p.height,p.age,Actor.Age.stage(p),Actor.Wardrobe.cut(p),Actor.Wardrobe.iris(p),Actor.Wardrobe.suit(p),p.get("freckles",0.)]+Actor.FEATURES.map(func(key): return p.get(key,0))
	if identity!=face:
		identity=face
		if model: model.queue_free()
		if p.age<6:
			model=preload("infant.gd").new()
			add_child(model)
			model.dress(p,true)
			model.rotation.y=.19
			lens.position=Vector3(0,model.head.position.y,.565*model.head.scale.x)*model.tall
			render_target_update_mode=SubViewport.UPDATE_ONCE
			return get_texture()
		model=Actor.new()
		add_child(model)
		model.dress(p,false)
		model.feeling="Felicidad"
		model.express(0,"")
		model.rotation.y=.19
		var height=Actor.Age.height(p)
		lens.position=Vector3(0,height*.858,height*.54*Actor.Age.head_scale(p.age))
		render_target_update_mode=SubViewport.UPDATE_ONCE
	return get_texture()
