extends RefCounted

const Cloth=preload("textiles.gd")
const Studio=preload("studio.gd")

static func focus(g,child):
	g.focus=g.room.to_global(child.nursery_at+Vector3(-.057,1.21,-.292))
	g.pitch=.318
	g.yaw=g.room.rotation.y+.53
	g.distance=1.95
	g.view()

static func plaque(view,title):
	var d=Studio.new(view)
	d.b(0,.719,.256,.356,.104,.012,"205759")
	for side in [-1,1]:
		d.b(.139*side,.78,.26,.013,.069,.009,"dfaf6c")
		d.o(.139*side,.719,.263,.015,.015,.009,"f8c685")
		d.o(.139*side,.719,.264,.021,.006,.007,"ffe89e")
		d.o(.139*side,.719,.264,.006,.026,.007,"ffe89e")
	d.flush()
	var label=Label3D.new()
	label.text=title.get_slice(" ",0)
	label.font=preload("res://art/OutfitSemi.ttf")
	label.font_size=82
	var width=label.font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.font_size).x
	label.pixel_size=minf(.00078,.232/maxf(1.,width))
	label.position=Vector3(0,.72,.265)
	label.modulate=Color("ffedc3")
	label.outline_size=0
	label.double_sided=false
	label.alpha_cut=Label3D.ALPHA_CUT_DISCARD
	view.add_child(label)

# The parent's breathing quickens gradually. Keep both feet planted, and
# move the mobile before the delivery so that the newborn has a clear path.
static func breathe(view,a,left):
	var last=1.-smoothstep(0.,36.,left)
	var wave=.5+.5*cos(.94*left+.008*left*left/(1.+.04*left))
	var exhale=wave*wave*(.51+.49*last)
	var gather=1.-smoothstep(.0,4.,left)
	view.hinge.rotation.y=-2.51*(1.-smoothstep(2.,9.,left))
	a.rotate_joint("spine_01",.012+.085*exhale,0.,.019*wave)
	a.rotate_joint("spine_02",.021+.102*exhale,-.042*wave,0.)
	a.rotate_joint("neck_01",.076+.065*exhale,0.,0.)
	a.rotate_joint("head",.159+.16*exhale,-.076*wave,.023)
	a.shape("Brow",-.24*exhale)
	a.shape("Smile",.06+.18*(1.-wave))
	a.shape("Speech",.25*wave)
	a.shape("Blink",.96*smoothstep(.57,.98,exhale))
	for s in [-1,1]:
		var suffix="_l" if s==1 else "_r"
		var mid=a.Posture.joint(a,"spine_01")
		var aim=mid+Vector3(.157*s,.023+.047*s+.012*wave,.269+.022*exhale)
		var arms=Vector3(.163*s,1.14*a.figure.scale.y-.073*s,.281)
		view.hand_to(a,s,aim.lerp(arms,gather),1.)
		var wrist=a.Posture.joint(a,"hand"+suffix)
		a.reach_for("hand"+suffix,"middle_01"+suffix,wrist+Vector3(-.078*s,.014,.078))
		for finger in ["index","middle","ring","pinky"]:
			a.remember_joint(finger+"_02"+suffix)
			a.rotate_joint(finger+"_02"+suffix,.26,0.,-.078*s)

static func tuck(view):
	var f=view.figure
	if not view.blanket:
		view.blanket=MeshInstance3D.new()
		view.blanket.mesh=Cloth.mesh("wrap")
		var wool=ShaderMaterial.new()
		wool.shader=preload("res://art/swaddle.gdshader")
		view.blanket.material_override=wool
		f.add_child(view.blanket)
	view.blanket.show()
	for i in 2:
		f.legs[i][0].hide()
		var s=-1 if i==0 else 1
		f.arms[i][0].rotation=Vector3(-.87,0.,.41*s)
		f.arms[i][1].rotation=Vector3(-1.41,0.,-s*.64)

static func hold(view,a,task,progress):
	tuck(view)
	var f=view.figure
	var instant=task.get("at_birth",false)
	var lift=(1. if instant else smoothstep(.08,.27,progress))*(1.-smoothstep(.73,.927,progress))
	var weight=(1. if instant else smoothstep(0.,.115,progress))*(1.-smoothstep(.878,1.,progress))
	var sway=sin(progress*TAU*3.)
	var near=smoothstep(.11,.41,progress)*(1.-smoothstep(.51,.68,progress))
	view.lift=lift
	view.hinge.rotation.y=-2.51*weight
	view.mattress.set_shader_parameter("contact",1.-smoothstep(.0,.48,lift))
	var lower=weight-lift
	a.rotate_joint("spine_01",.253*lower+.03*near,0.,0.)
	a.rotate_joint("spine_02",.312*lower+.033*near,-.041*lift,.032*sway*lift)
	a.rotate_joint("neck_01",.18*weight,0.,0.)
	a.rotate_joint("head",.315*weight,-.283*lift,.09*lift)
	a.shape("Smile",.22+.58*lift)
	a.shape("Brow",.16*near)
	a.shape("Speech",.156*lift*(.5+.5*cos(progress*TAU*14.)))
	var center=Vector3(.026+.038*sway,(1.162+.076*near)*a.figure.scale.y,.308-.043*near)
	center.y+=.014*sin(progress*TAU*6.)
	var basis=Basis(Vector3.RIGHT,-.128-.061*near)*Basis(Vector3.BACK,-.348+.055*sway)*view.home_pose.basis
	var carrying=view.global_transform.affine_inverse()*a.global_transform*Transform3D(basis,center)
	var frame=view.home_pose.interpolate_with(carrying,lift)
	frame.origin.y+=.124*sin(lift*PI)
	f.transform=frame.scaled_local(Vector3.ONE*f.tall)
	f.head.rotation=Vector3(.044,.014-.16*lift,-.066*lift)
	var rest=1.-smoothstep(.02,.23,progress)+smoothstep(.67,.867,progress)
	f.shape("Blink",.975*maxf(rest,1.-smoothstep(.0,.011,absf(progress-.48))))
	f.shape("Smile",.12+.31*near)
	f.shape("Speech",.062*near)
	for i in 2:
		var s=-1 if i==0 else 1
		var sleeve=f.arms[i]
		sleeve[0].rotation=Vector3(-.87-.13*sway,0.,.41*s)
		sleeve[1].rotation=Vector3(-1.41-.23*near,0.,-s*.64)
		var aim=a.to_local(f.to_global(Vector3(0.,-.172 if i else .135,-.083)))
		aim+=Vector3(.049*s,.002 if i else -.017,.023 if i else -.006)
		view.hand_to(a,s,aim,weight)
		var suffix="_l" if i else "_r"
		var palm=a.Posture.joint(a,"middle_01"+suffix)
		var wrist=a.Posture.joint(a,"hand"+suffix)
		var support=wrist+Vector3(-.052*s,.045 if i else .024,.076)
		a.reach_for("hand"+suffix,"middle_01"+suffix,palm.lerp(support,weight))
		for finger in ["index","middle","ring","pinky"]:
			a.remember_joint(finger+"_02"+suffix)
			a.rotate_joint(finger+"_02"+suffix,.11*weight,0.,-.098*s)
			a.remember_joint(finger+"_01"+suffix)
			var base=a.Posture.joint(a,finger+"_01"+suffix)
			var mid=a.Posture.joint(a,finger+"_02"+suffix)
			var curl=Vector3(-.011,.033,.026) if i else Vector3(-.014,.016,.039)
			a.reach_for(finger+"_01"+suffix,finger+"_02"+suffix,mid.lerp(base+curl,weight))
