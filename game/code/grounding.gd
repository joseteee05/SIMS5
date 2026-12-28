extends RefCounted

# Heights of the street meshes in City.paint. The logical route remains level.
static func surface(p,sea):
	if sea and p.z>39.: return -.035
	var row=absf(wrapf(p.z+9.,0.,18.)-9.)
	var cross=absf(wrapf(p.x,0.,18.)-9.)
	if row<=3.6 and cross<2.75 and absf(p.z)<22.: return .0475
	if row<2.76: return .033 if cross<2.55 else .021
	if row<=2.945: return .105
	if row<3.44: return .09
	if cross<2.55: return .033
	if cross<3.57: return -.03
	if cross>=7.98 and row>=3.26 and row<6.82: return .1415
	return .09

static var mat
static func attach(a):
	if not mat:
		mat=ShaderMaterial.new()
		mat.shader=preload("res://art/footshade.gdshader")
	var n=MeshInstance3D.new()
	n.mesh=PlaneMesh.new()
	n.mesh.size=Vector2(1.42,1.52)
	n.material_override=mat
	n.layers=2
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end=24.
	n.scale=Vector3.ONE*a.figure.scale.x
	a.add_child(n)
	a.contact_shade=n

# Called after pose evaluation. An airborne foot casts a weaker contact shadow.
static func settle(a,sea):
	var height=surface(a.position,sea)-a.position.y
	a.figure.position.y+=height+a.stride_cycle.sole
	var shade=a.contact_shade
	shade.show()
	shade.position.y=height+.006
	var width=a.figure.scale.x
	var l=a.Posture.joint(a,"foot_l")
	var r=a.Posture.joint(a,"foot_r")
	var forward=a.stride_cycle.shoe_center/width-a.stride_cycle.legs[0].foot.z
	shade.set_instance_shader_parameter("ankles",Vector4(l.x/width,l.z/width+forward,r.x/width,r.z/width+forward))
	var resting=height+a.stride_cycle.sole+a.stride_cycle.legs[0].foot.y*a.figure.scale.y
	shade.set_instance_shader_parameter("pressure",Vector2(1.-smoothstep(.0,.13,l.y-resting),1.-smoothstep(.0,.13,r.y-resting)))
