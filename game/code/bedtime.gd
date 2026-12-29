extends Node3D
const Nursery=preload("nursery.gd")
const Cloth=preload("textiles.gd")
const Studio=preload("studio.gd")
const Book=preload("storybook.gd")
var book
var cushion
var cover
var rest=0.
var sit=0.

func setup(tall):
	var d=Studio.new(self)
	cushion=Cloth.place(d,"pillow",Vector3(.158*tall,.033,.039),"ffe5bb")
	cushion.scale=Vector3(.52,1.,.72)
	cover=Cloth.place(d,"junior",Vector3(-.09*tall,.02,.0),"76bbb6")
	cushion.hide()
	cover.hide()

static func focus(g,p):
	var task=p.tasks.front()
	if task.verb not in [Nursery.READ,Nursery.REST]: return
	var child=g.sim.s.people[task.care_child]
	var spot=g.room.to_global(child.nursery_at)
	g.focus=spot+Vector3.UP*.638+Vector3(0,0,-.256).rotated(Vector3.UP,g.room.rotation.y)
	g.pitch=.35
	g.yaw=g.room.rotation.y+.67
	g.distance=1.62
	g.view()

# Anchor both feet on the floor as the adult crouches at the edge of the mat.
static func crouch(a,weight,spread=.145):
	var before=a.Posture.joint(a,"foot_l")
	for s in [-1,1]:
		var suffix="_l" if s==1 else "_r"
		a.rotate_joint("thigh"+suffix,-1.23*weight,0.,s*spread*weight)
		a.rotate_joint("calf"+suffix,2.38*weight,0.,0.)
		a.rotate_joint("foot"+suffix,-1.15*weight,0.,0.)
	var now=a.Posture.joint(a,"foot_l")
	a.figure.position+=Vector3(0.,before.y-now.y,before.z-now.z)
	a.rotate_joint("spine_01",.136*weight,0.,0.)
	a.rotate_joint("spine_02",.174*weight,0.,0.)
	a.rotate_joint("neck_01",.063*weight,0.,0.)
	a.rotate_joint("head",.124*weight,.086*weight*sin(a.face_time),-.02*weight)

func pose_child(f,weight,phase):
	var tall=f.tall
	var arc=sin(PI*weight)
	f.position.y=lerpf(f.position.y,.183*tall,weight)+arc*.008
	f.position.z=lerpf(f.position.z,.082,weight)
	f.position.x=lerpf(f.position.x,-.058*tall,rest)
	f.position.y=lerpf(f.position.y,.121*tall+.021,rest)
	f.position.z=lerpf(f.position.z,.036,rest)
	f.rotation=Vector3(.055*weight,PI+.05*sin(phase)*(1.-rest),rest*PI*.5)
	f.head.rotation.x=lerpf(f.head.rotation.x,-.096+.045*sin(phase*3.),weight)
	f.head.rotation.z+=.08*sin(phase*1.6)*weight
	# As the head turns onto the cushion, compensate for its smaller radius.
	f.head.position.x=-(.098-.087*f.head.scale.x)*rest
	for i in 2:
		var s=-1 if i==0 else 1
		var leg=f.legs[i]
		var arm=f.arms[i]
		leg[0].rotation=leg[0].rotation.lerp(Vector3(-1.43,0.,s*.245),weight)
		leg[1].rotation.x=lerpf(leg[1].rotation.x,.534,weight)
		leg[0].rotation=leg[0].rotation.lerp(Vector3(-1.365-.038*s,0.,s*.043),rest)
		leg[1].rotation.x=lerpf(leg[1].rotation.x,2.63,rest)
		arm[0].rotation=arm[0].rotation.lerp(Vector3(-.86+.044*sin(phase*3.),0.,s*.32),weight)
		arm[1].rotation=arm[1].rotation.lerp(Vector3(-.25,0.,-s*.55),weight)
		arm[0].rotation=arm[0].rotation.lerp(Vector3(-.55,0.,.1*s),rest)
		arm[1].rotation=arm[1].rotation.lerp(Vector3(-1.41,0.,-s*.50),rest)
	if rest>.7:
		f.shape("Blink",.96)
		f.shape("Speech",0.)
		f.shape("Smile",.12)
		f.chest.scale.z=1.+.037*sin(phase*2.35)

func animate(view,adult,verb,remaining,progress):
	var f=view.figure
	var active=verb in [Nursery.READ,Nursery.REST]
	var reading=verb==Nursery.READ
	var weight=smoothstep(.02,.157,progress)*(1.-smoothstep(.88,1.,progress))
	var lean=smoothstep(.026,.19,progress)
	var settle=smoothstep(.711,.921,progress) if reading else smoothstep(.184,.69,progress)
	# Stand up in two stages at the end of the nap. Both amounts can be
	# recovered immediately after reloading or changing the active adult.
	sit=lean if active else smoothstep(0.,2.,remaining)
	rest=settle if active else smoothstep(2.,5.,remaining)
	view.toys.visible=sit<.09
	cushion.visible=rest>.08
	cushion.scale.y=maxf(.01,smoothstep(.08,.71,rest))
	cover.visible=rest>.7
	cover.scale=Vector3(f.tall,maxf(.001,(1.+.012*sin(view.time*2.35))*f.tall*smoothstep(.7,1.,rest)),1.)
	if sit>0.: pose_child(f,sit,view.time)
	if book: book.hide()
	if not active: return false
	crouch(adult,weight)
	var hold=0.
	if reading:
		if not book:
			book=Book.new()
			add_child(book)
			book.setup()
		hold=smoothstep(.059,.182,progress)*(1.-smoothstep(.676,.765,progress))
		book.visible=hold>.01
		book.flip(progress)
		book.rotation=Vector3(-.265,.046*sin(view.time*.95),.024*sin(view.time*1.89))
		book.position=Vector3(.041,.649+.012*sin(view.time*2.1)-.167*(1.-hold),-.259)
		book.scale=Vector3.ONE*maxf(hold,.001)
		adult.shape("Speech",(.14+.44*absf(sin(view.time*8.95)))*hold)
		adult.shape("Smile",.46+.24*hold)
	for side in [-1,1]:
		var point=Vector3(.119*side,.527-.21*rest,.444)
		if reading:
			var corner=book.to_global(Vector3(side*.287,-.045,-.046))
			if side==1: corner.y+=book.turn*.153
			point=point.lerp(adult.to_local(corner),hold)
		view.hand_to(adult,side,point,weight)
		if hold>0.:
			var suffix="_l" if side==1 else "_r"
			var wrist=adult.Posture.joint(adult,"hand"+suffix)
			var knuckle=adult.Posture.joint(adult,"middle_01"+suffix)
			var grasp=wrist+Vector3(-.035*side,.039,.079)
			adult.reach_for("hand"+suffix,"middle_01"+suffix,knuckle.lerp(grasp,hold))
		for finger in ["index","middle","ring","pinky"]:
			adult.rotate_joint(finger+"_02"+("_l" if side==1 else "_r"),.11+.28*hold,0.,-(.14+.05*hold)*side)
	return true
