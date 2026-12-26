extends Node3D
# Animación local de un animal de compañía. Z positivo es el frente.
var root=Node3D.new()
var head=Node3D.new()
var tail=Node3D.new()
var legs=[]
var wings=[]
var eye_nodes=[]
var mats={}
var phase=0.
var kind=""
var base_scale=1.
var tag
var home_only=false
const COATS=["af6536","827f80","3b3841","cfa779"]
const CREAM="d9c6ad"
const DARK="24202a"
func coat(color,region):
	var key=color+str(region)
	if not mats.has(key):
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://art/coat.gdshader")
		mat.set_shader_parameter("base",Color(color))
		mat.set_shader_parameter("region",region)
		mat.set_shader_parameter("canine",kind=="Perro")
		mat.set_shader_parameter("feline",kind=="Gato")
		mats[key]=mat
	return mats[key]
func finish(color):
	if color is Material: return color
	if mats.has(color): return mats[color]
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(color)
	mat.roughness=.24 if color==DARK else .79
	mat.metallic_specular=.36 if color==DARK else .15
	mat.rim_enabled=true
	mat.rim=.14
	mat.rim_tint=.68
	mats[color]=mat
	return mat
func piece(parent,mesh,at,color):
	var node=MeshInstance3D.new()
	node.mesh=mesh
	node.material_override=finish(color)
	node.position=at
	node.visibility_range_end=32
	parent.add_child(node)
	return node
func oval(parent,at,r,color):
	var mesh=SphereMesh.new()
	mesh.radial_segments=24
	mesh.rings=15
	var node=piece(parent,mesh,at,color)
	node.scale=r*2.
	return node
# Barrido de elipses de radio variable para el lomo, hocico, patas y cola.
func loft(parent,points,color):
	var path=[]
	for k in points.size()-1:
		var before=points[maxi(k-1,0)]
		var after=points[mini(k+2,points.size()-1)]
		for step in 3:
			var row=[]
			for axis in 5:
				var v=cubic_interpolate(points[k][axis],points[k+1][axis],before[axis],after[axis],step/3.)
				row.append(v if axis<3 else maxf(v,.0002))
			path.append(row)
	path.append(points.back())
	var b=SurfaceTool.new()
	b.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides=22
	for j in path.size():
		var a=path[j]
		var point=Vector3(a[0],a[1],a[2])
		var prev=path[maxi(0,j-1)]
		var next=path[mini(path.size()-1,j+1)]
		var tangent=Vector3(next[0]-prev[0],next[1]-prev[1],next[2]-prev[2]).normalized()
		var up=tangent.cross(Vector3.RIGHT)
		if up.length_squared()<.01: up=tangent.cross(Vector3.UP)
		up=up.normalized()
		var right=up.cross(tangent).normalized()
		for i in sides:
			var angle=i*TAU/sides
			b.add_vertex(point+right*a[3]*cos(angle)+up*a[4]*sin(angle))
			if j:
				var p=(j-1)*sides+i
				var q=(j-1)*sides+(i+1)%sides
				for idx in [p,p+sides,q,q,p+sides,q+sides]: b.add_index(idx)
	b.generate_normals()
	return piece(parent,b.commit(),Vector3.ZERO,color)
func setup(pet,now):
	tag=pet.tag
	phase=tag*1.72
	kind=pet.species
	home_only=kind in ["Pez","Hámster"]
	var fur=COATS[pet.coat]
	base_scale={"Gato":.62,"Perro":.94,"Conejo":.61,"Hámster":.32,"Pez":.55,"Ave":.63}[kind]
	grow(pet,now)
	add_child(root)
	root.add_child(head)
	root.add_child(tail)
	if kind=="Pez":
		axial_fish(fur)
	elif kind=="Ave":
		bird(fur)
	else:
		walker(fur)
func grow(pet,now):
	var age=clampf(float(now-pet.born)/4320.,0.,1.)
	scale=Vector3.ONE*base_scale*lerpf(.63,1.,age)
func eyes(radius,y,z,x):
	for side in [-1,1]:
		var eye=Node3D.new()
		head.add_child(eye)
		eye.position=Vector3(side*x,y,z)
		eye.rotation.y=side*.37
		eye.rotation.z=side*.11
		eye_nodes.append(eye)
		var cat=kind=="Gato"
		oval(eye,Vector3.ZERO,Vector3(radius*1.16,radius*.98,radius*.52),DARK)
		oval(eye,Vector3(0,0,radius*.23),Vector3(radius*.84,radius*.82,radius*.41),"96a35c" if cat else "644127")
		oval(eye,Vector3(0,0,radius*.52),Vector3(radius*(.33 if cat else .61),radius*.69,radius*.22),DARK)
		oval(eye,Vector3(-radius*.23,radius*.36,radius*.71),Vector3.ONE*radius*.16,"fffdf4")
func walker(fur):
	var pup=kind=="Perro"
	var cat=kind=="Gato"
	var rabbit=kind=="Conejo"
	var chubby=kind=="Hámster" or rabbit
	var short=.74 if chubby else 1.
	var length=.73 if chubby else 1.
	root.scale=Vector3(1.,short,length)
	loft(root,[[0,.312,-.344,.002,.003],[0,.315,-.305,.084,.085],[0,.32,-.22,.13,.145],[0,.32,-.13,.124,.143],[0,.32,-.022,.119,.13],[0,.31,.16,.135,.17],[0,.322,.24,.122,.14],[0,.34,.28,.081,.099],[0,.36,.322,.001,.001]],coat(fur,1))
	loft(root,[[0,.25,.16,.08,.063],[0,.322,.205,.135,.126],[0,.415,.245,.127,.106],[0,.50,.285,.109,.09],[0,.55,.3,.06,.062]],coat(fur,0))
	loft(root,[[0,.176,.239,.002,.002],[0,.253,.281,.062,.015],[0,.356,.321,.078,.028],[0,.449,.335,.072,.028],[0,.49,.357,.046,.017]],coat(CREAM,0))
	head.position=Vector3(0,.535,.303)
	head.scale=Vector3(.945 if pup else 1.,.945/short,1./length)
	loft(head,[[0,.015,-.145,.003,.003],[0,.021,-.085,.106,.101],[0,.015,-.023,.139,.129],[0,.006,.054,.134,.117],[0,-.002,.097,.109,.091],[0,-.01,.128,.073,.066],[0,-.025,.147,.05,.039],[0,-.035,.162,.003,.003]],coat(fur,2))
	var muzzle=.245 if pup else .167
	if pup:
		loft(head,[[0,-.015,.082,.08,.075],[0,-.017,.148,.061,.05],[0,-.022,.211,.047,.034],[0,-.025,.24,.03,.02]],coat(CREAM,0))
		loft(head,[[0,-.052,.101,.072,.047],[0,-.074,.159,.059,.03],[0,-.073,.203,.044,.024],[0,-.066,.223,.003,.003]],coat("997159",0))
		oval(head,Vector3(0,-.061,.193),Vector3(.052,.018,.045),"382328")
		oval(head,Vector3(0,-.081,.227),Vector3(.024,.024,.016),"ba6262")
	for side in [-1,1]:
		if pup:
			loft(head,[[side*.065,.107,-.024,.012,.02],[side*.115,.105,-.023,.041,.063],[side*.151,.062,-.017,.035,.075],[side*.169,-.013,-.012,.025,.073],[side*.184,-.093,-.035,.023,.064],[side*.176,-.137,-.047,.017,.041],[side*.175,-.159,-.056,.002,.003]],coat(fur,4))
		elif cat or rabbit:
			var ear=loft(head,[[side*.086,.047,.005,.056,.039],[side*.102,.109,-.009,.052,.034],[side*.12,.153,-.016,.031,.023],[side*.141,.204,-.023,.003,.003]],coat(fur,0))
			ear.scale.y=1.77 if rabbit else 1.
			oval(head,Vector3(side*.109,.218 if rabbit else .132,.012),Vector3(.026,.093 if rabbit else .049,.011),"b57870").rotation.z=side*-.27
		else:
			oval(head,Vector3(side*.119,.096,.0),Vector3(.054,.06,.024),fur)
		if pup:
			oval(head,Vector3(side*.063,.052,.102),Vector3(.029,.011,.015),coat(fur,0)).rotation.z=side*-.18
		oval(head,Vector3(side*.032,-.04,.183 if pup else .125),Vector3(.044,.033,.053 if pup else .041),coat(CREAM,0))
		for j in 3:
			var spot=Vector3(side*(.049-.006*j),-.035-.008*j,muzzle-(.022 if pup else .006))
			oval(head,spot,Vector3.ONE*.0028,"674e40")
			if not pup:
				var w=oval(head,spot+Vector3(side*.061,.015-j*.015,.015),Vector3(.093,.00085,.00088),"d5c6af")
				w.rotation.y=-side*.25
				w.rotation.z=side*(.22-.26*j)
		for fore in [-1,1]:
			var limb=Node3D.new()
			root.add_child(limb)
			limb.position=Vector3(side*.082,.30,fore*.18)
			legs.append(limb)
			var bend=-.052 if fore<0 else -.008
			loft(limb,[[0,.094,0,.022,.037],[0,.025,0,.062,.079],[0,-.066,.016,.055,.068],[0,-.153,bend,.032,.034],[0,-.223,bend*.61,.026,.03],[0,-.274,.0,.033,.029]],coat(fur,3))
			oval(limb,Vector3(0,-.273,.019),Vector3(.043,.027,.059),coat(CREAM,0))
			for toe in [-1,0,1]:
				oval(limb,Vector3(toe*.023,-.28,.062-.006*abs(toe)),Vector3(.017,.019,.023),coat(CREAM,0))
	eyes(.019 if pup else .024,.017,.128,.062)
	oval(head,Vector3(0,-.015,muzzle),Vector3(.031 if pup else .018,.016,.015),DARK if pup else "955253")
	if not chubby:
		var collar=oval(root,Vector3(0,.434,.26),Vector3(.132,.027,.124),"1b645f")
		collar.rotation.x=-.35
		oval(root,Vector3(0,.399,.37),Vector3(.019,.024,.008),"bf8b3c")
	tail.position=Vector3(0,.349,-.258)
	if chubby:
		oval(tail,Vector3(0,.018,-.064),Vector3.ONE*.064,CREAM)
	else:
		var rise=.46 if cat else .26
		loft(tail,[[0,0,0,.053,.052],[0,.043,-.104,.044,.044],[0,rise*.55,-.164,.036,.038],[0,rise*.85,-.179,.036,.036],[0,rise,-.142,.022,.023],[0,rise+.016,-.11,.002,.002]],coat(fur,5))
func bird(fur):
	head.position=Vector3(0,.42,.072)
	oval(root,Vector3(0,.24,0),Vector3(.113,.17,.148),fur)
	oval(root,Vector3(0,.25,.078),Vector3(.086,.126,.094),CREAM)
	oval(head,Vector3.ZERO,Vector3.ONE*.116,fur)
	eyes(.017,.017,.089,.065)
	loft(head,[[0,-.018,.083,.05,.052],[0,-.032,.134,.037,.034],[0,-.065,.169,.003,.004]],"d79032")
	for side in [-1,1]:
		var wing=Node3D.new()
		root.add_child(wing)
		wings.append(wing)
		wing.position=Vector3(.09*side,.327,0)
		for i in 5:
			var f=oval(wing,Vector3(.024*side,-.08,-.034*i),Vector3(.03,.16-.012*i,.038),"39737c" if i%2 else "5198a5")
			f.rotation.x=i*.17
		oval(root,Vector3(side*.041,.076,.027),Vector3(.022,.019,.055),"b46a34")
	oval(tail,Vector3(0,.16,-.192),Vector3(.06,.029,.17),"3d666c").rotation.x=-.27
func axial_fish(fur):
	oval(root,Vector3.ZERO,Vector3(.073,.112,.205),fur)
	for x in [-1,1]:
		oval(root,Vector3(.065*x,.02,.095),Vector3.ONE*.021,DARK)
		oval(root,Vector3(.08*x,.028,.104),Vector3.ONE*.007,CREAM)
		oval(root,Vector3(.075*x,0,-.036),Vector3(.018,.04,.091),"f7a155")
	tail.position.z=-.16
	for side in [-1,1]:
		oval(tail,Vector3(0,side*.042,-.067),Vector3(.021,.055,.123),"f8ba67").rotation.x=side*.51
	var glass=BoxMesh.new()
	glass.size=Vector3(1.51,.85,.82)
	var tank=piece(self,glass,Vector3(0,.41,0),"66cbe2")
	tank.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	tank.material_override.albedo_color=Color(.31,.77,.89,.24)
	var base=BoxMesh.new()
	base.size=Vector3(1.55,.09,.86)
	piece(self,base,Vector3.ZERO,"354658")
	var lip=BoxMesh.new()
	lip.size=Vector3(1.55,.038,.86)
	piece(self,lip,Vector3(0,.841,0),"354658")
	var sand=BoxMesh.new()
	sand.size=Vector3(1.49,.068,.8)
	piece(self,sand,Vector3(0,.078,0),"be9d68")
	for i in 16:
		var rock=Vector3(.58*cos(i*1.71),.108,.28*sin(i*1.46))
		oval(self,rock,Vector3(.077,.031+.023*sin(i),.046),"917464" if i%2 else "b09c86")
	for j in 3:
		for i in 5:
			var leaf=oval(self,Vector3([-.51,.48,.23][j]+.043*i,.204+.035*i,-.26),Vector3(.038,.145+.033*i,.025),"3b8f62" if i%2 else "7eae56")
			leaf.rotation.z=.39-i*.18
	var lamp=OmniLight3D.new()
	add_child(lamp)
	lamp.position=Vector3(0,.71,.18)
	lamp.light_color=Color("bdedff")
	lamp.light_energy=.34
	lamp.omni_range=.59
func move_pet(dt,pet,goal,watch,playing):
	phase+=dt
	var delta=goal-position
	var walking=delta.length()>.12
	if walking:
		position=position.move_toward(goal,dt*3.35)
	var look=delta if walking else watch-position
	if not home_only and look.length_squared()>.012: rotation.y=lerp_angle(rotation.y,atan2(look.x,look.z),minf(1,dt*7))
	var wave=sin(phase*(10. if walking else 2.6))
	var tired=pet.energy<18
	var asleep=tired or pet.health<35
	for i in legs.size():
		legs[i].rotation.x=(1.1 if i%2==0 else -.68) if asleep else wave*(.44 if walking else .015)*(1 if i in [0,3] else -1)
	if kind=="Pez":
		root.position=Vector3(.39*sin(phase),.41+.075*cos(phase*2.),0)
		root.rotation.y=1.57*cos(phase)
	elif kind=="Ave":
		root.position.y=.09+.03*wave
		for i in wings.size(): wings[i].rotation.z=(1 if i else -1)*(.18+.66*absf(wave) if playing else .09)
	else:
		root.position.y=-.117 if asleep else absf(wave)*(.03 if walking else .005)
	head.rotation=Vector3(-.14+.052*wave,.19*sin(phase*1.39),.11*sin(phase*.72))
	tail.rotation.y=sin(phase*(8. if playing else 3.))*(.92 if playing else .39)
	for eye in eye_nodes: eye.scale.y=.13 if asleep or fmod(phase,3.8)<.09 else 1.
