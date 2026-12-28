extends Node3D
const Actor=preload("actor.gd")
var model
var spin=0.205
var close=false
var gear
var lens
var target
var previous
func setup(actor,camera):
	lens=camera
	previous=camera.fov
	var backdrop=MeshInstance3D.new()
	backdrop.mesh=BoxMesh.new()
	backdrop.mesh.size=Vector3(42,14,0.3)
	backdrop.position=Vector3(0,4,-3)
	var fabric=StandardMaterial3D.new()
	fabric.albedo_color=Color("354963")
	fabric.roughness=1
	backdrop.material_override=fabric
	add_child(backdrop)
	var floor_node=MeshInstance3D.new()
	floor_node.mesh=PlaneMesh.new()
	floor_node.mesh.size=Vector2(45,45)
	floor_node.material_override=fabric
	floor_node.position.y=-.027
	add_child(floor_node)
	var contact=MeshInstance3D.new()
	contact.mesh=PlaneMesh.new()
	contact.mesh.size=Vector2(1.02,.58)
	var shade=GradientTexture2D.new()
	shade.fill=GradientTexture2D.FILL_RADIAL
	shade.fill_from=Vector2(.5,.5)
	shade.fill_to=Vector2(1.,.5)
	shade.gradient=Gradient.new()
	shade.gradient.colors=PackedColorArray([Color(.009,.013,.024,.72),Color(.009,.013,.024,0)])
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture=shade
	contact.material_override=mat
	contact.position=Vector3(0,-.025,.053)
	add_child(contact)
	for x in [-2,1.3]:
		var soft=OmniLight3D.new()
		soft.position=Vector3(x,2.4 if x>0 else 1.8,1.5)
		soft.light_color=Color("fff0da") if x>0 else Color("b9e3ff")
		soft.light_energy=2.05 if x>0 else 1.22
		soft.omni_range=6
		add_child(soft)
	var halo=OmniLight3D.new()
	halo.light_color=Color("b3dfff")
	halo.position=Vector3(-.72,2.17,-1.65)
	halo.light_energy=3.1
	halo.omni_range=6
	add_child(halo)
	var rim=OmniLight3D.new()
	rim.position=Vector3(-.47,1.98,-.38)
	rim.light_color=Color("ffdda5")
	rim.light_energy=.77
	rim.omni_range=1.6
	add_child(rim)
	rebuild(actor)
func rebuild(actor):
	if model: model.queue_free()
	target=actor
	model=Actor.new()
	add_child(model)
	model.dress(actor)
	model.feeling="Felicidad"
	model.express(0,"")
	reframe()
func reframe():
	var height=Actor.Age.height(target)
	var span=.59*Actor.Age.head_scale(target.age)*Actor.Age.stature(target.age) if close else 1.32*height
	lens.fov=28
	lens.position=Vector3(-0.233*span,height*(0.87 if close else 0.482),span*2.08)
	lens.rotation=Vector3.ZERO
	model.rotation.y=spin
func turn(delta):
	spin+=delta
	reframe()
func zoom():
	close=not close
	reframe()
func _process(dt):
	if model:
		model.animate(minf(dt,0.066),false,"")
		# A slight counterturn keeps the face engaged during small rotations.
		var turn_back=-.17*sin(spin*2.)
		model.rotate_joint("head",-.02,turn_back+.031*sin(model.phase*.39),-.064+.021*sin(model.phase))
		model.rotate_joint("spine_02",.01,.028*cos(model.phase*.45),.026)

# Local landmarks sampled from the skin UVs, measured from the head joint in metres.
const LANDMARKS={
	"Eyes":Vector3(.03,.036,.088),"Cheek":Vector3(.047,.006,.078),
	"Nose":Vector3(0,0,.123),"Mouth":Vector3(0,-.029,.11),"Chin":Vector3(0,-.064,.092)}
func landmark(key,side=1.):
	var rig=model.rig
	var transform=rig.get_bone_global_pose(rig.find_bone("head"))
	var at=LANDMARKS[key]
	at.x*=side
	if target.style%2==0:
		at.z+=.006
		if key in ["Eyes","Cheek"]: at.y+=.007
	return lens.unproject_position(rig.to_global(transform*at))

func pick_feature(point):
	if cos(spin)<.39: return ""
	var best=INF
	var found=""
	var radius=lens.get_viewport().get_visible_rect().size.y*.034*model.figure.scale.y
	for key in LANDMARKS:
		for side in [-1,1]:
			var d=point.distance_to(landmark(key,side))
			if d<radius and d<best:
				found=key
				best=d
	return found
