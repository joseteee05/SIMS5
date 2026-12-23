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
	fabric.albedo_color=Color("2b595f")
	fabric.roughness=1
	backdrop.material_override=fabric
	add_child(backdrop)
	var floor_node=MeshInstance3D.new()
	floor_node.mesh=PlaneMesh.new()
	floor_node.mesh.size=Vector2(45,45)
	floor_node.material_override=fabric
	floor_node.position.y=-0.08
	add_child(floor_node)
	for x in [-2,1.3]:
		var soft=OmniLight3D.new()
		soft.position=Vector3(x,2,1.6)
		soft.light_color=Color("ffe7cb") if x>0 else Color("94d6ff")
		soft.light_energy=1.42 if x>0 else .93
		soft.omni_range=6
		add_child(soft)
	var halo=OmniLight3D.new()
	halo.light_color=Color("89ffc9")
	halo.position=Vector3(0,1.64,-1.7)
	halo.light_energy=4.6
	halo.omni_range=6
	add_child(halo)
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
	var height=(1.68 if target.style%2 else 1.82)*target.height*(0.72 if target.age<13 else 1.0)
	var span=0.59 if close else 1.2*height
	lens.fov=28
	lens.position=Vector3(-0.233*span,height*(0.87 if close else 0.53),span*2.08)
	lens.rotation=Vector3.ZERO
	model.rotation.y=spin
func turn(delta):
	spin+=delta
	reframe()
func zoom():
	close=not close
	reframe()
func _process(dt):
	if model: model.animate(minf(dt,0.066),false,"")
