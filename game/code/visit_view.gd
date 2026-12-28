extends Node3D
const Studio=preload("studio.gd")
const V=preload("visits.gd")
const Atlas=preload("atlas.gd")
const Motion=preload("nursery_view.gd")
const TABLE=Vector3(2.16,.619,.83)
const PALETTE=["ef846b","ffd485","51c8b0","f5e6bf"]
var flames=[]
var ribbons=[]
var light
var event

static func focus(g,force=false):
	var e=V.current(g.sim,g.sim.player())
	if not e or e.stage in [V.STREET,V.LEAVE] or (not e.focus and not force): return false
	e.focus=false
	g.follow=false
	g.pet_camera=-1
	if e.stage==V.HELLO:
		if g.room: g.outside()
		g.focus=Atlas.doorstep(e.lot)+Vector3(0,1.22,.52*Atlas.face(e.lot))
		g.yaw=(0. if Atlas.face(e.lot)>0 else PI)+.12
		g.pitch=.09
		g.distance=3.45 if e.members.size()>2 else 2.45
	else:
		if not g.room or g.city.open_lot!=e.lot: g.inside(e.lot)
		var four=e.members.size()==4
		g.focus=g.room.to_global(Vector3(1.72 if four else 2.17,1.135,.04))
		g.yaw=g.room.rotation.y+(.67 if four else -.18)
		g.pitch=.21
		g.distance=2.79 if four else 2.21
	g.view()
	return true

static func wave(a,p,e,g,delta):
	var peer=e.members[1] if p.id==e.host and e.members[0]==e.host else e.members[0]
	if p.id!=e.host: peer=e.host
	var offset=g.people[peer].position-a.position
	var turn=atan2(offset.x,offset.z)
	var front=0. if Atlas.face(e.lot)>0 else PI
	a.rotation.y=lerp_angle(a.rotation.y,lerp_angle(front,turn,.59),1.-exp(-8.*delta))
	var t=e.elapsed+g.accum
	var host=p.id==e.host
	var side=1 if a.to_local(g.people[peer].position).x>0 else -1
	var offset_time=.52*(e.members.find(p.id)%3)
	var weight=smoothstep(.15,1.42,t-offset_time)*(1.-smoothstep(3.54,5.75,t-offset_time*.25))
	var beat=sin(t*5.36+p.id)
	var scale=a.figure.scale.y
	a.rotate_joint("head",.07*beat,wrapf(turn-a.rotation.y,-PI,PI)*.5,.04*weight)
	a.shape("Smile",.76)
	if host:
		a.shape("Speech",(.14+.34*absf(beat))*weight)
		Motion.hand_to(a,side,Vector3(.32*side,1.21+.047*beat,.36)*scale,weight)
		return
	var arm="_l" if side==1 else "_r"
	var up=1.48 if p.age>65 else 1.59
	Motion.hand_to(a,side,Vector3(side*(.296+.064*beat),up+.035*cos(t*4.),.237)*scale,weight)
	var wrist=a.Posture.joint(a,"hand"+arm)
	var palm=a.Posture.joint(a,"middle_01"+arm)
	a.reach_for("hand"+arm,"middle_01"+arm,palm.lerp(wrist+Vector3(.04*beat,.096,.021),weight))

static func update(g):
	var e=V.Use.gathering(g.sim,g.sim.world(),g.city.open_lot) if g.room else {}
	var seated=e and e.stage in [V.ENTER,V.TEA]
	if not g.room: return
	if g.tea and (not seated or not is_same(g.tea.event,e)):
		g.tea.queue_free()
		g.tea=null
	if g.room.visiting and not e:
		g.room.visiting=false
		if g.sim.player().tasks and g.sim.player().tasks.front().verb=="Volver a casa":
			g.go_to_person()
			return
	if e and g.sim.s.active in e.members: g.room.visiting=true
	for item in g.room.table_decor: item.visible=not seated
	if not seated: return
	if not g.tea:
		g.tea=load("res://code/visit_view.gd").new()
		g.room.add_child(g.tea)
		g.tea.setup(e)
	g.tea.perform(g)

func setup(e):
	event=e
	position=TABLE
	var d=Studio.new(self)
	var party=e.honour>=0
	# A porcelain stand, two fruit layers and hand-piped frosting.
	d.pole(0,.01,0,.206,.019,"fff8e4","disc")
	d.pole(0,.044,0,.065,.066,"77a69e","taper")
	d.pole(0,.078,0,.409,.019,"f5e9d1","disc")
	d.pole(0,.087,0,.419,.008,"deab5e","disc")
	d.pole(0,.093,0,.403,.007,"fff5da","disc")
	if party: cake(d)
	else:
		for i in 9:
			var angle=i*TAU/9.
			var x=.119*cos(angle)
			var z=.119*sin(angle)
			d.pole(x,.119,z,.082,.041,"ba7446","pot")
			d.o(x,.146,z,.097,.038,.097,"edb364")
			d.o(x,.161,z,.056,.024,.056,"fff8e4")
			d.o(x,.176,z,.022,.023,.022,"7f233c")
	for i in e.members.size():
		var side=1 if i%2 else -1
		var x=side*(.35 if i<2 else .319)
		var z=-.122 if i<2 else .098
		d.pole(x,.006,z,.158,.012,"faf0d7","disc")
		d.pole(x,.015,z,.131,.006,PALETTE[i],"disc")
		d.pole(x,.061,z,.092,.088,PALETTE[i],"pot")
		d.pole(x,.105,z,.122,.006,"fdf2d9","disc")
		d.pole(x,.109,z,.108,.003,"b46129","disc")
		for j in 10:
			var angle=-1.52+j*.36
			d.o(x+side*(.056+.026*cos(angle)),.065+.031*sin(angle),z,.016,.018,.014,PALETTE[i])
	d.flush()

func cake(d):
	d.pole(0,.185,0,.349,.175,"f8c79e","disc")
	for y in [.132,.195,.255]:
		d.pole(0,y,0,.35,.017,"af4050","disc")
		d.pole(0,y+.014,0,.353,.013,"fff2d6","disc")
	d.pole(0,.277,0,.361,.028,"ffe8c7","disc")
	for i in 42:
		var theta=i*TAU/42.
		var x=cos(theta)
		var z=sin(theta)
		d.o(x*.168,.263,z*.168,.033,.031+.024*(i%3),.033,"fff2d8")
		d.o(x*.166,.108,z*.166,.036,.034,.036,"fdf6e3")
		if i%2==0:
			d.o(x*.148,.301,z*.148,.046,.039,.046,"fffcf0")
			d.o(x*.148,.324,z*.148,.026,.032,.026,"c32e44" if i%4==0 else "403457")
	for i in 3:
		var point=Vector3((i-1)*.08,.291,-.033 if i==1 else .018)
		d.pole(point.x,.362,point.z,.017,.145,PALETTE[i])
		for j in 5: d.pole(point.x,.307+j*.027,point.z,.018,.006,"fff5de")
		d.pole(point.x,.439,point.z,.004,.014,"54393b")
		var flame=MeshInstance3D.new()
		flame.mesh=SphereMesh.new()
		flame.material_override=StandardMaterial3D.new()
		flame.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		flame.material_override.albedo_color=Color("ffde70")
		flame.position=point+Vector3.UP*.172
		add_child(flame)
		flames.append(flame)
	light=OmniLight3D.new()
	add_child(light)
	light.position=Vector3(0,.54,0)
	light.light_color=Color("ffac51")
	light.omni_range=1.65
	# Paper pennants on a gently sagging cord against the back wall.
	for i in 18:
		var x=-1.97+i*.213
		var y=1.48+.066*x*x
		var z=-1.49
		d.b(x,y,z,.225,.009,.009,"ffeaca",Vector3(0,0,x*.132))
		for j in 8:
			d.b(x,y-.012-j*.021,z,.184-.022*j,.023,.006,PALETTE[i%4],Vector3(0,0,x*.132))
	for i in 40:
		var chip=MeshInstance3D.new()
		chip.mesh=BoxMesh.new()
		chip.mesh.size=Vector3(.019,.046,.002)
		chip.material_override=StandardMaterial3D.new()
		chip.material_override.albedo_color=Color(PALETTE[i%4])
		add_child(chip)
		ribbons.append(chip)

func candles(t):
	var on=t<V.BLOW
	light.visible=on
	light.light_energy=.51+.05*sin(11.*t)
	for i in flames.size():
		var f=flames[i]
		f.visible=on
		f.scale=Vector3(.021,.048+.007*sin(t*16.+i),.022)
		f.rotation.z=.14*sin(9.*t+i)-.53*smoothstep(V.BLOW-.8,V.BLOW,t)
		f.rotation.x=.87*smoothstep(V.BLOW-.8,V.BLOW,t)
	for i in ribbons.size():
		var part=ribbons[i]
		var u=(t-V.BLOW-.04*(i%12))/(3.1+.39*(i%7))
		part.visible=u>=0. and u<1.
		if not part.visible: continue
		part.position=Vector3(sin(187.2*i)*1.51+sin(i+u*6.)*.12,1.91-u*u*2.35,.27*cos(i*68.)-.31*u)
		part.rotation=Vector3(i+u*9.,u*11.,sin(i+u*8.)*2.)

func perform(g):
	var t=event.elapsed+g.accum if event.stage==V.TEA else 0.
	if light: candles(t)
	if t<=0.: return
	var n=event.members.size()
	var speaker=int(t/4.)%n
	var time=fmod(t,4.)
	var blend=smoothstep(0.,.78,time)*(1.-smoothstep(3.21,4.,time))
	var claps=(smoothstep(13.45,14.7,t)*(1.-smoothstep(19.2,20.5,t))) if light else 0.
	var blow=(smoothstep(10.,13.4,t)*(1.-smoothstep(14.1,16.3,t))) if light else 0.
	for i in n:
		var id=event.members[i]
		var a=g.people[id]
		if a.seated<.95: continue
		var speaking=i==speaker
		var attention=(speaker+1)%n if speaking else speaker
		var target=g.people[event.members[attention]].position
		var look=a.to_local(target)
		var turn=clampf(atan2(look.x,look.z),-.92,.92)*blend*(1.-maxf(claps,blow))
		var watching=0.
		if light and id!=event.honour:
			watching=maxf(blow,claps)
			var child=a.to_local(g.people[event.honour].position)
			turn+=clampf(atan2(child.x,child.z),-.88,.88)*watching
		var motion=sin(t*3.1+i)
		var lean=blow if id==event.honour else 0.
		var applause=claps*(1.-lean)
		var talk=blend*(1.-maxf(claps,blow)) if speaking else 0.
		a.shape("Smile",.63+.26*claps-.39*lean)
		a.shape("Brow",.12+.17*lean+.09*motion)
		a.shape("Speech",(.14+.46*absf(sin(t*7.)))*talk+.29*lean)
		a.rotate_joint("spine_01",.28*lean,.13*turn,0.)
		a.rotate_joint("spine_02",-.074+.37*lean+.09*talk,.22*turn,.018*motion)
		a.rotate_joint("head",.04+.067*motion+.11*watching-.31*lean,.61*turn,.037*sin(t+i))
		var size=a.figure.scale.y
		var shoulder=a.Posture.joint(a,"upperarm_r").y
		for side in [-1,1]:
			var hand=Vector3(.15*side*size,a.contact.height+.19*size,.245*size)
			Motion.hand_to(a,side,hand,maxf(lean,absf(turn)*.7))
		if applause>0.:
			var gap=.064+.143*absf(sin(t*5.6+i*.38))
			for side in [-1,1]:
				var suffix="_l" if side==1 else "_r"
				var wrist=Vector3(side*gap*size,shoulder-.071*size,(.325+.025*motion)*size)
				Motion.hand_to(a,side,wrist,applause)
				var palm=a.Posture.joint(a,"hand"+suffix)+Vector3(-.028*side,.042,.078)*size
				a.reach_for("hand"+suffix,"middle_01"+suffix,palm)
				face_palms(a,suffix,applause)
		elif talk>0.:
			Motion.hand_to(a,1,Vector3((.228+.045*motion)*size,shoulder+(-.147+.067*motion)*size,.334*size),talk)

# Roll the wrist around the middle finger until the two palms face one another.
static func face_palms(a,suffix,amount):
	var hand=a.rig.find_bone("hand"+suffix)
	var finger=a.rig.find_bone("middle_01"+suffix)
	var index=a.rig.find_bone("index_01"+suffix)
	var pinky=a.rig.find_bone("pinky_01"+suffix)
	if min(hand,finger,index,pinky)<0: return
	var wrist=a.rig.get_bone_global_pose(hand)
	var axis=wrist.origin.direction_to(a.rig.get_bone_global_pose(finger).origin)
	var edge=a.rig.get_bone_global_pose(index).origin-a.rig.get_bone_global_pose(pinky).origin
	var up=Vector3.UP.slide(axis).normalized()
	var angle=edge.slide(axis).normalized().signed_angle_to(up,axis)
	var roll=Quaternion(a.rig.get_bone_rest(finger).origin.normalized(),angle*amount)
	a.rig.set_bone_pose_rotation(hand,a.rig.get_bone_pose_rotation(hand)*roll)
