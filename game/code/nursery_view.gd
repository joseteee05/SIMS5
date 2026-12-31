extends Node3D
const Nursery=preload("nursery.gd")
const Birth=Nursery.Birth
const Welcome=preload("birth_pose.gd")
var blanket
const Infant=preload("infant.gd")
const Studio=preload("studio.gd")
const Age=preload("age.gd")
const Bedtime=preload("bedtime.gd")
const Hug=preload("hug_pose.gd")
const WordLesson=preload("word_lesson.gd")
var lesson
var bedtime
var toys
var child_id
var figure
var mobile
var hinge
var bottle
var mattress
var home_pose
var lift=0.
var time=0.

func setup(p):
	child_id=p.id
	position=p.nursery_at
	if p.age==0:
		cradle()
		if Age.stage(p)==Age.NEWBORN: Welcome.plaque(self,p.name)
	else: play_mat()
	figure=Infant.new()
	add_child(figure)
	figure.dress(p)
	if p.age:
		bedtime=Bedtime.new()
		add_child(bedtime)
		bedtime.setup(figure.tall)
	if p.age==0:
		mattress.set_shader_parameter("child_scale",figure.tall)
		home_pose=Transform3D(Basis(Vector3.UP,PI*.5)*Basis(Vector3.RIGHT,-PI*.5),Vector3(-.03,.59+.094*figure.tall,.0))
		figure.transform=home_pose.scaled_local(Vector3.ONE*figure.tall)
		bottle=Infant.part(self,Vector3.ZERO)
		var d=Studio.new(bottle)
		d.pole(0,.028,0,.052,.022,"619d98")
		d.pole(0,.097,0,.057,.12,"faf3de")
		d.o(0,.159,0,.057,.016,.057,"eff0d6")
		d.put("taper",Vector3(0,.010,0),Vector3(.026,.023,.026),"d7ae8b")
		for i in 7: d.b(0,.053+i*.011,.028,.016 if i%2==0 else .009,.002,.003,"b97e42")
		d.flush()
		bottle.hide()

func play_mat():
	var d=Studio.new(self)
	d.put("rug",Vector3(0,.008,0),Vector3(.98,.017,.56),"a6d6c6")
	d.flush()
	toys=Node3D.new()
	add_child(toys)
	d=Studio.new(toys)
	for i in 5:
		d.b(.335+.069*(i%2),.04+.067*(i/2),-.063,.064,.064,.064,["df965a","84b8ac","d47166","f6c55a","5e859b"][i],Vector3(0,i*.16,0))
	d.pole(-.355,.02,-.085,.134,.038,"e8b284")
	for i in 4:
		d.pole(-.355,.058+.038*i,-.085,.126-i*.018,.034,["498380","84b8ac","df7558","fbc663"][i])
	d.o(-.355,.219,-.085,.052,.065,.052,"f4e3ba")
	d.flush()

func cradle():
	var d=Studio.new(self)
	var wood="d99761"
	var wood2="f2d3a1"
	for s in [-1,1]:
		for u in [-1,1]:
			d.put("oak",Vector3(.391*s,.28,u*.194),Vector3(.053,.57,.047),wood,Vector3(.12*u,0.,-.18*s))
			d.put("oak",Vector3(.437*s,.655,.228*u),Vector3(.048,.414,.048),wood2)
			d.o(.437*s,.867,.228*u,.061,.061,.061,"dfa66d")
		d.put("oak",Vector3(0,.509,.211*s),Vector3(.911,.079,.062),wood)
		d.put("oak",Vector3(0,.792,.223*s),Vector3(.911,.041,.039),wood2)
		for j in 15:
			d.pole(.054*(j-7),.657,.224*s,.017,.253,"f4e7ca")
		d.put("oak",Vector3(.437*s,.669,0),Vector3(.04,.31,.464),wood2)
		d.put("oak",Vector3(.437*s,.817,0),Vector3(.047,.035,.465),wood)
		d.put("oak",Vector3(.37*s,.287,0),Vector3(.034,.031,.408),wood)
	d.put("oak",Vector3(0,.219,0),Vector3(.804,.033,.036),wood)
	var foam=BoxMesh.new()
	foam.size=Vector3(.844,.083,.423)
	mattress=ShaderMaterial.new()
	mattress.shader=preload("res://art/cot_linen.gdshader")
	Infant.show_mesh(self,Vector3(0,.55,0),foam,mattress)
	d.put("rug",Vector3(0,.006,0),Vector3(1.05,.014,.66),"86b4a1")
	d.pole(-.463,.99,0,.017,.714,"edbe89")
	d.pole(-.463,1.34,.0,.029,.045,"f4cd8a")
	d.flush()
	hinge=Infant.part(self,Vector3(-.463,1.351,0.))
	var arm=Studio.new(hinge)
	arm.put("pipe",Vector3(.115,0.,0.),Vector3(.015,.232,.015),"c69466",Vector3(0,0,PI*.5))
	arm.flush()
	mobile=Infant.part(hinge,Vector3(.231,.002,0.))
	var chime=Studio.new(mobile)
	chime.pole(0,-.038,0,.003,.076,"d7bf9c")
	for i in 4:
		var angle=i*PI*.5
		var point=Vector3(sin(angle),0,cos(angle))*.155
		var size=.095+.033*i
		chime.put("pipe",point*.5+Vector3.DOWN*.082,Vector3(.009,.16,.009),"c99e6e",Vector3(PI*.5,angle,0.))
		chime.pole(point.x,-.083-size*.5,point.z,.0025,size,"b28a60")
		var pos=point+Vector3.DOWN*(.081+size)
		var shade=["e49e55","6faaa6","edce70","cc7868"][i]
		chime.o(pos.x,pos.y+.039,pos.z,.018,.018,.018,"e9c278")
		for k in 5:
			var a=TAU*k/5.
			chime.put("orb",pos+Vector3(sin(a),cos(a),0)*.013,Vector3(.024,.047,.021),shade,Vector3(0.,0.,-a))
	chime.flush()

static func focus_child(g,id,close):
	var child=g.sim.s.people[id]
	var lot=Nursery.lot(g.sim,child)
	if not g.room or g.city.open_lot!=lot: g.inside(lot)
	else: g.screen("")
	g.pet_camera=-1
	g.follow=false
	var toddler=child.age>0
	g.focus=g.room.to_global(child.nursery_at+(Vector3(0,.52 if toddler else .68,0) if close else Vector3(0,.84 if toddler else 1.08,-.23)))
	g.yaw=g.room.rotation.y+((2.48 if toddler else .43) if close else (1.29 if toddler else .31))
	g.pitch=(.19 if toddler else .99) if close else .21
	g.distance=(1.68 if toddler else 1.25) if close else (2.62 if toddler else 1.92)
	if close and toddler:
		var parent=Nursery.caregiver(g.sim,id)
		if parent and ready(parent) and parent.tasks.front().has("outing"):
			Hug.focus(g,parent.tasks.front())
			return
		if child.has("homeward"):
			g.focus=Nursery.Outing.comeback(child.homeward,g.sim.s.time+g.accum).point+Vector3.UP*.51
	g.view()

static func ready(p):
	if not p.tasks: return false
	var t=p.tasks.front()
	return t.has("care_child") and not t.path and t.approach==0

static func focus_birth(g,p,spot,with_parent):
	var lot=Nursery.lot(g.sim,p)
	if lot<0: return
	if not g.room or g.city.open_lot!=lot: g.inside(lot)
	else: g.screen("")
	g.pet_camera=-1
	g.follow=false
	g.focus=g.room.to_global(spot+Vector3(0,1.15 if with_parent else .78,-.31 if with_parent else 0.))
	g.yaw=g.room.rotation.y+(.83 if with_parent else .24)
	g.pitch=.18 if with_parent else .48
	g.distance=2.31 if with_parent else 1.92
	g.view()

static func update_waiting(g,dt):
	var h=g.sim.household()
	var plan=g.sim.s.get("expected",{}).get(h.id,{})
	if not plan or g.city.open_lot!=h.lot or g.sim.world()!=h.world:
		if g.waiting_cot:
			g.waiting_cot.hide()
			g.waiting_cot.queue_free()
			g.waiting_cot=null
		return
	if not g.waiting_cot:
		var cot=g.NurseryView.new()
		g.room.add_child(cot)
		cot.position=plan.spot
		cot.cradle()
		cot.mattress.set_shader_parameter("contact",0.)
		Welcome.plaque(cot,plan.name)
		g.waiting_cot=cot
	var waiting=g.waiting_cot
	waiting.time+=dt
	waiting.mobile.rotation.y=sin(.55*waiting.time)*.87
	var p=g.sim.s.people[plan.parents.front()]
	var at_cot=Birth.ready(p) and p.id in g.people
	waiting.hinge.rotation.y=0.
	if at_cot: Welcome.breathe(waiting,g.people[p.id],plan.due-g.sim.s.time-g.accum)

static func reveal(g,p):
	if Birth.ready(p) and p.tasks.front().get("reveal",false):
		p.tasks.front().reveal=false
		focus_birth(g,p,g.sim.s.expected[p.family].spot,true)
		return
	if ready(p) and p.tasks.front().get("reveal",false):
		var t=p.tasks.front()
		t.reveal=false
		focus_child(g,t.care_child,false)
		if t.verb==Birth.HOLD:
			Welcome.focus(g,g.sim.s.people[t.care_child])
			return
		if t.has("outing"):
			Hug.focus(g,t)
			return
		if t.verb==Nursery.TEACH:
			WordLesson.focus(g,p)
			return
		Bedtime.focus(g,p)

static func hand_to(a,s,target,weight):
	var suffix="_l" if s==1 else "_r"
	var wrist=a.Posture.joint(a,"hand"+suffix)
	var goal=wrist.lerp(target,weight)
	var shoulder=a.Posture.joint(a,"upperarm"+suffix)
	var elbow=a.Posture.joint(a,"lowerarm"+suffix)
	var l1=elbow.distance_to(shoulder)
	var l2=wrist.distance_to(elbow)
	var axis=shoulder.direction_to(goal)
	var length=clampf(shoulder.distance_to(goal),.001,l1+l2-.001)
	var along=(length*length+l1*l1-l2*l2)/(2.*length)
	var bend=Vector3(.59*s,-1.,-.51).slide(axis).normalized()
	var point=shoulder+axis*along+bend*sqrt(maxf(0.,l1*l1-along*along))
	a.reach_for("upperarm"+suffix,"lowerarm"+suffix,point)
	a.reach_for("lowerarm"+suffix,"hand"+suffix,goal)
	a.rotate_joint("hand"+suffix,.04,-.24*s,.19*s)

func animate(g,dt):
	time+=dt
	if mobile:
		mobile.rotation.y=sin(.55*time)*.87
		hinge.rotation.y=0.
	var p=g.sim.s.people[child_id]
	var parent=Nursery.caregiver(g.sim,child_id)
	var active=parent and ready(parent) and g.people.has(parent.id)
	var task=parent.tasks.front() if active else {}
	var verb=task.verb if active else ""
	var remaining=maxf(0.,p.get("sleep_until",0)-g.sim.s.time-g.accum) if not active else 0.
	figure.pose(dt,verb,remaining>(3. if p.age else 0.) or verb==Nursery.SOOTHE)
	var duration=task.outing.total if task.has("outing") else Nursery.SPANS.get(verb,1)
	var progress=clampf(1.-(task.left-g.accum)/duration,0.,1.) if active else 0.
	if lesson: lesson.hide()
	if bedtime and bedtime.animate(self,g.people[parent.id] if active else null,verb,remaining,progress): return
	if verb==Nursery.TEACH:
		if not lesson:
			lesson=WordLesson.new()
			add_child(lesson)
			lesson.setup()
		lesson.act(self,g.people[parent.id],task,g.sim.day(),p,progress)
		return
	if task.has("outing") or p.has("homeward"):
		Hug.animate(self,g,parent,task,p)
		return
	if bottle:
		bottle.hide()
		mattress.set_shader_parameter("contact",1.)
	if verb==Birth.HOLD:
		Welcome.hold(self,g.people[parent.id],task,progress)
		return
	if not active and not p.age and p.get("tucked_until",0)>g.sim.s.time:
		Welcome.tuck(self)
	elif blanket:
		blanket.hide()
		for leg in figure.legs: leg[0].show()
	if not active:
		lift=0.
		if not p.age: figure.transform=home_pose.scaled_local(Vector3.ONE*figure.tall)
		return
	var a=g.people[parent.id]
	var weight=smoothstep(.0,.113,progress)*(1.-smoothstep(.88,1.,progress))
	var swing=sin(time*2.86)
	var held=verb in [Nursery.SOOTHE,Nursery.FEED]
	if verb==Nursery.STEP: figure.position.z=-.105*weight*sin(progress*PI)
	lift=smoothstep(.072,.234,progress)*(1.-smoothstep(.76,.936,progress)) if held else 0.
	var lean=weight*(.57 if not p.age else .41)-lift*.51
	a.rotate_joint("spine_01",lean*.44,0.,0.)
	a.rotate_joint("spine_02",lean*.56,.045*swing,.032*swing*lift)
	a.rotate_joint("neck_01",.21*weight,0.,0.)
	a.rotate_joint("head",.28*weight,-.33*lift,.076*swing*weight)
	if p.age==0:
		# Swing the mobile away before lifting the baby out of the cot.
		hinge.rotation.y=-2.51*weight
		mattress.set_shader_parameter("contact",1.-smoothstep(0.,.61,lift))
		var center=Vector3(0,1.17*a.figure.scale.y,.312)
		center.x+=.048*swing
		center.y+=.023*cos(time*2.86)
		var pose=Basis(Vector3.RIGHT,.32)*Basis(Vector3.BACK,-.34+.055*swing)*home_pose.basis
		var carrying=global_transform.affine_inverse()*a.global_transform*Transform3D(pose,center)
		var frame=home_pose.interpolate_with(carrying,lift)
		frame.origin.y+=.09*sin(lift*PI)
		figure.transform=frame.scaled_local(Vector3.ONE*figure.tall)
		if verb==Nursery.FEED and lift>.94:
			bottle.show()
			bottle.position=to_local(figure.head.to_global(figure.mouth))
			bottle.rotation=Vector3(.39,0.,-.97+.04*swing)
	for s in [-1,1]:
		var aim=Vector3(s*.163,.79,.51)
		if verb==Nursery.PLAY:
			var peek=.5+.5*sin(time*4.)
			aim=Vector3(s*(.087+.221*peek),a.Posture.joint(a,"head").y,.35+.085*peek)
		elif p.age:
			aim=Vector3(s*.15,.945+.079*swing*s,.41)
			if verb==Nursery.STEP:
				var sleeve=figure.arms[0 if s==1 else 1][1]
				aim=a.to_local(sleeve.to_global(Vector3(0,-.076,0)))+Vector3(.022*s,.029,-.035)
		elif held:
			aim=a.to_local(figure.to_global(Vector3(0.,-.06 if s==1 else .131,-.073)))
			aim.x+=s*.062
			if s==1 and bottle.visible:
				aim=a.to_local(bottle.to_global(Vector3(0,.084,0)))+Vector3(.07,.012,-.015)
		else:
			aim+=Vector3(.062*swing,0,.034*swing*s)
		hand_to(a,s,aim,weight)
