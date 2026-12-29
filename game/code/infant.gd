extends Node3D
# Local origin at the chest. The articulated figure can lie in the cot, move
# into the caregiver's arms or stand on the play mat without changing mesh.
const Actor=preload("actor.gd")
const Age=preload("age.gd")
const Nursery=preload("nursery.gd")
const IRIS=preload("wardrobe.gd").IRIS
var head
var face:MeshInstance3D
var growth=0.
var arms=[]
var legs=[]
var chest
var skin
var cloth
var trim
var tall=1.
var age=0
var timer=0.
var mouth

static func part(parent,at):
	var joint=Node3D.new()
	parent.add_child(joint)
	joint.position=at
	return joint

static func surface(color,rough=.63):
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(color)
	mat.roughness=rough
	mat.metallic_specular=.28
	return mat

static func show_mesh(parent,at,mesh,mat):
	var n=MeshInstance3D.new()
	n.mesh=mesh
	n.material_override=mat
	n.position=at
	parent.add_child(n)
	return n

static func oval(parent,at,radii,mat,segments=20):
	var mesh=SphereMesh.new()
	mesh.radial_segments=segments
	mesh.rings=segments/2
	var n=show_mesh(parent,at,mesh,mat)
	n.scale=radii
	return n

func shape(key,value):
	face.set_blend_shape_value(face.find_blend_shape_by_name(key),value)

func expression(key):
	return face.get_blend_shape_value(face.find_blend_shape_by_name(key))

# Both ages share topology. Growth deforms the hair, lids and eyes along
# with the face, while head size changes independently of shoulder width.
func features(p,portrait):
	var newborn=Age.stage(p)==Age.NEWBORN
	growth=.0 if newborn else (.146 if not age else .26+.145*(age-1))
	var size=(.94 if newborn else .9) if not age else .815-.036*(age-1)
	head=preload("res://art/people/infant.gltf").instantiate()
	chest.add_child(head)
	head.scale=Vector3.ONE*size
	head.position=Vector3(0,.098+.082*size,.004)
	face=head.get_node("Expressions")
	var crown=head.get_node("Crown")
	crown.visible=age>0
	crown.set_blend_shape_value(crown.find_blend_shape_by_name("Growth"),growth)
	shape("Growth",growth)
	var colors={"face":Actor.SKINS[p.skin],"hair":Actor.HAIR[p.hair],"eyes":IRIS[p.iris],
		"brows":Actor.HAIR[p.hair],"lashes":"342528","cornea":"ffffff"}
	var scatter=not portrait and RenderingServer.get_current_rendering_method()!="gl_compatibility"
	for mesh in [face,crown]:
		for i in mesh.mesh.get_surface_count():
			var base=mesh.mesh.surface_get_material(i)
			var key=base.resource_name
			var id="infant/"+key+"/"+colors[key]+str(scatter)
			var finish=Actor.surface_finish(base,key,id,colors,scatter,p)
			if key=="face":
				finish=finish.duplicate()
				finish.set_shader_parameter("youth",1.)
				finish.set_shader_parameter("infancy",1.)
				if not age: finish.set_shader_parameter("down_color",Color(Actor.HAIR[p.hair]))
				finish.set_shader_parameter("blush",.28)
				finish.set_shader_parameter("freckles",clampf(p.get("freckles",0.)*growth,0.,1.))
			if key in ["brows","lashes"]:
				finish=finish.duplicate()
				finish.set_shader_parameter("density",.55 if key=="brows" else .42)
			mesh.set_surface_override_material(i,finish)
	for key in Actor.FEATURES:
		var value=p.get(key,0.)*.63
		if key=="Eyes": value+=.21
		shape(key,value)
	shape("Smile",.29)
	mouth=Vector3(0,-.059,.09).lerp(Vector3(0,-.056,.09),growth)
	if newborn:
		oval(head,Vector3(0,.057,-.001),Vector3(.164,.127,.196),cloth,48)
		for j in 3:
			var band=oval(head,Vector3(0,.031+.006*j,.0),Vector3(.164,.022,.194),trim if j==0 else cloth,48)
			band.rotation.x=.053
		oval(head,Vector3(.017,.118,-.016),Vector3(.041,.032,.038),trim)

func dress(p,portrait=false):
	age=p.age
	tall=(.91 if Age.stage(p)==Age.NEWBORN else 1.11) if not age else 1.49+.132*(age-1)
	scale=Vector3.ONE*tall
	skin=surface(Color(Actor.SKINS[p.skin])*Color(.781,.675,.595))
	trim=surface("fff3db")
	cloth=ShaderMaterial.new()
	cloth.shader=preload("res://art/nursery.gdshader")
	cloth.set_shader_parameter("tint",Color(["50898b","c46d56","6489ac","a87393"][p.shirt%4]))
	chest=part(self,Vector3.ZERO)
	features(p,portrait)
	oval(chest,Vector3(0,.096,0),Vector3(.073,.073,.071),skin)
	if portrait: return
	oval(chest,Vector3(0,.008,0),Vector3(.155,.229,.145),cloth,36)
	oval(chest,Vector3(0,.091,0),Vector3(.122,.047,.118),trim)
	oval(chest,Vector3(0,-.076,0),Vector3(.175,.138,.151),cloth,30)
	for i in 4:
		oval(chest,Vector3(0,.054-i*.034,.069),Vector3(.012,.012,.007),trim,12)
	for s in [-1,1]:
		var arm=part(chest,Vector3(.06*s,.055,0.))
		oval(arm,Vector3(0,-.038,0),Vector3(.066,.121,.07),cloth)
		var elbow=part(arm,Vector3(0,-.079,0))
		oval(elbow,Vector3(0,-.028,0),Vector3(.059,.101,.063),cloth)
		oval(elbow,Vector3(0,-.061,0),Vector3(.059,.026,.062),trim)
		oval(elbow,Vector3(0,-.082,.002),Vector3(.049,.05,.037),skin)
		oval(elbow,Vector3(-s*.018,-.077,.009),Vector3(.021,.028,.022),skin)
		for k in 4: oval(elbow,Vector3(.009*k-.013,-.100+.002*absf(k-1.5),.004),Vector3(.012,.021,.019),skin,12)
		arms.append([arm,elbow])
		var hip=part(self,Vector3(.042*s,-.088,0))
		oval(hip,Vector3(0,-.05,0),Vector3(.085,.17,.086),cloth)
		var knee=part(hip,Vector3(0,-.110,0))
		oval(knee,Vector3(0,-.042,0),Vector3(.067,.141,.069),cloth)
		oval(knee,Vector3(0,-.085,0),Vector3(.069,.034,.071),trim)
		var ankle=part(knee,Vector3(0,-.108,0))
		oval(ankle,Vector3(0,0,.019),Vector3(.067,.059,.103),trim)
		legs.append([hip,knee,ankle])
	pose(0.,"",false)

func pose(dt,verb,asleep):
	timer+=dt
	var t=timer
	var lively=verb in [Nursery.PLAY,Nursery.STEP,Nursery.TEACH]
	var rocking=verb==Nursery.SOOTHE
	var smile=.5+.5*sin(t*4.8)
	var bob=sin(t*5.)
	var blink=1.-smoothstep(.0,.13,absf(fmod(t,3.8)-2.5))
	shape("Blink",.96 if asleep else .96*blink)
	shape("Smile",.11 if asleep else .13+(.41 if lively else .12)*smile)
	shape("Speech",0. if asleep else (.39 if lively else .052)*smile)
	shape("Brow",-.07 if asleep else .085*sin(t*2.7))
	face.set_instance_shader_parameter("gaze",Vector2(.009*sin(t*1.35),.003*sin(t*.71)-.004))
	head.position.x=0.
	chest.scale.z=1.+.021*sin(t*3.1)
	chest.rotation=Vector3.ZERO
	chest.position=Vector3.ZERO
	head.rotation=Vector3((.08*bob if lively else 0.)+.06,-.17*sin(t*1.76) if not asleep else .1,.07*cos(t*2.))
	for i in 2:
		var s=1 if i else -1
		var wiggle=(.17 if not asleep else .03)*sin(t*3.9+s*1.5)
		var arm=arms[i]
		var leg=legs[i]
		leg[2].rotation=Vector3.ZERO
		arm[0].rotation=Vector3(-.45-wiggle-(.92+.56*bob if lively else 0.),0.,s*(.33+wiggle))
		arm[1].rotation=Vector3(-.56+wiggle,0.,-s*.54)
		var step=bob*s if verb==Nursery.STEP else 0.
		leg[0].rotation=Vector3(-.075-.32*step if age else -.48-wiggle,0.,.11*s)
		leg[1].rotation.x=.12+.4*maxf(0.,step) if age else .52+wiggle
	if age:
		position.y=.331*tall+.017*absf(bob) if verb==Nursery.STEP else .331*tall
		position.x=.041*bob if verb==Nursery.STEP else 0.
		position.z=0.
		rotation=Vector3(0.,PI+.11*sin(t*2.),0.)
	elif rocking: head.rotation.z+=.05*bob
