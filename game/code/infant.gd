extends Node3D
# Local origin at the chest. The articulated figure can lie in the cot, move
# into the caregiver's arms or stand on the play mat without changing mesh.
const Actor=preload("actor.gd")
const Age=preload("age.gd")
const Nursery=preload("nursery.gd")
const IRIS=preload("wardrobe.gd").IRIS
var head
var eyes=[]
var lips
var arms=[]
var legs=[]
var chest
var skin
var hair
var cloth
var trim
var tall=1.
var age=0
var timer=0.
var mouth=Vector3(0,-.045,.076)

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

# A continuous tapered stroke with a small number of facets.
static func stroke(parent,points,width,mat):
	var mesh=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(1,points.size()):
		var axis=points[i-1].direction_to(points[i])
		var across=axis.cross(Vector3.BACK).normalized()
		if across.length_squared()<.1: across=Vector3.UP
		var forward=axis.cross(across)
		for j in 8:
			for corner in [0,1,2,2,1,3]:
				var angle=(j+(corner%2))*TAU/8.
				var normal=across*cos(angle)+forward*sin(angle)
				var k=i-1+corner/2
				mesh.set_normal(normal)
				mesh.add_vertex(points[k]+normal*width*(.32 if k==0 or k==points.size()-1 else 1.))
	return show_mesh(parent,Vector3.ZERO,mesh.commit(),mat)

func sculpt(p):
	# A rounded skull with a narrower jaw, cheek pads, eye sockets and a
	# shallow bridge blended into the nose. Blush is painted per vertex.
	var ball=SphereMesh.new()
	ball.radial_segments=96
	ball.rings=64
	var arrays=ball.get_mesh_arrays()
	var points=arrays[Mesh.ARRAY_VERTEX]
	var colors=PackedColorArray()
	var cheek_shape=p.get("Cheek",0.)
	var jaw=p.get("Chin",0.)
	var nose=p.get("Nose",0.)
	for i in points.size():
		var a=points[i]*2.
		var x=absf(a.x)
		var y=a.y
		var front=smoothstep(.02,.62,a.z)
		var cheek=exp(-19.*pow(x-.49,2)-25.*pow(y+.30,2))*front
		var socket=exp(-22.*pow(x-.36,2)-42.*pow(y+.07,2))*front
		var bridge=exp(-88.*x*x-12.*pow(y+.16,2))*front
		var tip=exp(-114.*x*x-119.*pow(y+.262,2))*front
		var chin=smoothstep(.29,.98,-y)
		var width=1.-(.133-.05*jaw)*chin+.053*cheek
		points[i]=Vector3(a.x*width*.09,y*.102,a.z*.086+(.011+.005*cheek_shape)*cheek-.005*socket+.006*bridge+(.011+.004*nose)*tip+.009*chin*front)
		colors.append(Color(1.,1.-.32*cheek-.11*tip,1.-.26*cheek-.11*tip))
	arrays[Mesh.ARRAY_VERTEX]=points
	arrays[Mesh.ARRAY_COLOR]=colors
	var raw=ArrayMesh.new()
	raw.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var sculpted=SurfaceTool.new()
	sculpted.create_from(raw,0)
	sculpted.generate_normals()
	var painted=skin.duplicate()
	painted.vertex_color_use_as_albedo=true
	show_mesh(head,Vector3.ZERO,sculpted.commit(),painted)

func features(p):
	var liner=surface("52312a")
	var ivory=surface("fff5e8")
	var iris=surface(IRIS[p.iris],.26)
	var pupil=surface("291f24",.24)
	var blush=surface(Color(Actor.SKINS[p.skin]).darkened(.13))
	for s in [-1,1]:
		oval(head,Vector3(.089*s,-.019,0.),Vector3(.032,.050,.034),skin)
		oval(head,Vector3(.095*s,-.020,.009),Vector3(.015,.027,.02),blush)
		var eye=part(head,Vector3(.034*s,-.009,.0764))
		eye.rotation.y=.36*s
		eyes.append(eye)
		var size=1.+p.get("Eyes",0.)*.13
		oval(eye,Vector3.ZERO,Vector3(.034,.022*size,.012),ivory)
		oval(eye,Vector3(-.001*s,.0005,.004),Vector3(.021,.021,.007),iris)
		oval(eye,Vector3(-.001*s,.0007,.0065),Vector3(.013,.014,.004),pupil)
		oval(eye,Vector3(-.004,.004,.0084),Vector3(.0046,.0046,.002),ivory,12)
		stroke(eye,[Vector3(-.016,0,.001),Vector3(-.009,.009,.004),Vector3(0,.011,.004),Vector3(.009,.009,.004),Vector3(.016,0,.001)],.0015,liner)
		stroke(head,[Vector3(.018*s,.013,.084),Vector3(.031*s,.019,.081),Vector3(.043*s,.02,.075),Vector3(.054*s,.016,.068)],.0018,hair)
		oval(head,Vector3(.005*s,-.031,.094),Vector3(.004,.002,.003),blush,12)
		var line=stroke(head,[Vector3(.016*s,-.043,.079),Vector3(.010*s,-.047,.080),Vector3(0,-.048,.081)],.0026,surface("ae6057"))
		line.scale.x=1.+.21*p.get("Mouth",0.)
	lips=oval(head,Vector3(0,-.048,.079),Vector3(.021,.007,.006),surface("7b3b38"))
	if age>0:
		preload("child_hair.gd").mount(head,hair)
	else:
		var crown=oval(head,Vector3(0,.030,-.016),Vector3(.18,.161,.166),hair,36)
		crown.rotation.x=-.19
		for i in 12:
			var offset=i*.0053-.036
			stroke(head,[Vector3(offset,.096,.008),Vector3(offset+.025,.094,.035),Vector3(offset+.024,.080,.055),Vector3(offset+.008,.066+.005*cos(i*.53),.066),Vector3(offset-.003,.062+.005*cos(i*.53),.069)],.0046,hair)
		# Ribbed cap and a folded brim.
		oval(head,Vector3(0,.060,-.009),Vector3(.199,.143,.193),cloth,40)
		for j in 3:
			var band=oval(head,Vector3(0,.042+.0065*j,.001),Vector3(.202,.026,.188),trim if j==0 else cloth,48)
			band.rotation.x=.038
		oval(head,Vector3(.013,.129,-.014),Vector3(.054,.039,.049),trim)

func dress(p,portrait=false):
	age=p.age
	tall=(.91 if Age.stage(p)==Age.NEWBORN else 1.11) if not age else 1.49+.132*(age-1)
	scale=Vector3.ONE*tall
	skin=surface(Actor.SKINS[p.skin])
	hair=surface(Actor.HAIR[p.hair])
	trim=surface("fff3db")
	cloth=ShaderMaterial.new()
	cloth.shader=preload("res://art/nursery.gdshader")
	cloth.set_shader_parameter("tint",Color(["50898b","c46d56","6489ac","a87393"][p.shirt%4]))
	chest=part(self,Vector3.ZERO)
	head=part(chest,Vector3(0,.178,0))
	sculpt(p)
	features(p)
	oval(chest,Vector3(0,.089,0),Vector3(.094,.085,.089),skin)
	if portrait: return
	oval(chest,Vector3(0,.008,0),Vector3(.155,.229,.145),cloth,36)
	oval(chest,Vector3(0,.083,0),Vector3(.124,.041,.107),trim)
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
	for eye in eyes: eye.scale.y=.06 if asleep else 1.-.94*blink
	lips.scale.y=.002 if asleep else .005+(.016 if lively else .006)*smile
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
