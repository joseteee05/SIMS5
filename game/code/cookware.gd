extends Node3D
# The pan, spoon and food use the cook's local frame. Only the hand moves the spoon.
var handle
var bowl
var drops=[]
var stew
var pan


var glaze=["e7bd60","74a042","cb5c37","e8b947","d39435","de976d","6b973e","8e412a","e0bb71","b74a65"]
func make(shape,at,color,shine=.63):
	var part=MeshInstance3D.new()
	part.mesh=shape
	part.position=at
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(color)
	mat.roughness=shine
	mat.metallic_specular=.32
	part.material_override=mat
	add_child(part)
	return part
func oval(at,radii,color):
	var shape=SphereMesh.new()
	shape.rings=8
	shape.radial_segments=16
	var part=make(shape,at,color)
	part.scale=radii*2.
	return part
func setup():
	var rod=CylinderMesh.new()
	rod.top_radius=.009
	rod.bottom_radius=.0065
	rod.radial_segments=10
	rod.height=1.
	handle=make(rod,Vector3.ZERO,"a76c3d")
	bowl=oval(Vector3.ZERO,Vector3(.026,.043,.012),"a36539")
	var skillet=CylinderMesh.new()
	skillet.top_radius=.118
	skillet.bottom_radius=.093
	skillet.height=.044
	pan=make(skillet,Vector3(.132,.984,.499),"332d30",.36)
	var ring=TorusMesh.new()
	ring.inner_radius=.112
	ring.outer_radius=.119
	make(ring,Vector3(.132,1.006,.499),"6b6560",.24)
	var disk=CylinderMesh.new()
	disk.top_radius=.112
	disk.bottom_radius=.11
	disk.height=.006
	stew=make(disk,Vector3(.132,1.005,.499),"ba4932",.33)
	for i in 16:
		var bit=oval(Vector3(.132+.085*cos(i*2.39),1.01,.499+.062*sin(i*1.74)),Vector3(.013,.005,.009),["c0a23a","659137","ca5533","e2d88c"][i%4])
		bit.rotation.y=i*.96

	for j in 6:
		var mist=oval(Vector3.ZERO,Vector3.ONE,"e0eef0")
		mist.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mist.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		drops.append(mist)
func stir(held,phase,category):
	var ladle=Vector3(.132+.061*sin(phase*1.8),1.022+.004*cos(phase*3.6),.499+.052*cos(phase*1.8))
	var d=held-ladle
	var up=d.normalized()
	var align=Basis(Quaternion(Vector3.UP,up))
	handle.transform=Transform3D(align.scaled_local(Vector3(1.,d.length()+.085,1.)),(ladle+held)*.5+up*.0425)
	bowl.transform=Transform3D(align.scaled_local(Vector3(.052,.085,.023)),ladle)
	stew.material_override.albedo_color=Color(glaze[category])
	for i in drops.size():
		var puff=drops[i]
		var t=fposmod(.43*phase+float(i)/drops.size(),1.)
		puff.position=Vector3(.132+.044*sin(i*1.76+phase),1.027+.28*t,.495+.04*cos(i*2.6-t))
		puff.scale=Vector3(.065,.092,.055)*(.51+t)
		puff.material_override.albedo_color=Color(.92,.933,1.,.049*sin(t*PI) if category in range(2,8) else 0.)
