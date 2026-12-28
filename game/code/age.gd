extends RefCounted

enum {NEWBORN, BABY, TODDLER, CHILD, TEEN, YOUNG, ADULT, ELDER}
const NAMES=["Recién nacido","Bebé","Primera infancia","Infantil","Adolescente","Joven adulto","Adulto","Anciano"]

static func stage(p):
	if p.age==0: return NEWBORN if p.get("days_old",0)<3 else BABY
	if p.age<6: return TODDLER
	if p.age<13: return CHILD
	if p.age<18: return TEEN
	if p.age<35: return YOUNG
	if p.age<67: return ADULT
	return ELDER

static func label(p):
	if not p.get("alive",true): return "Falleció a los %d años"%p.age
	if p.age==0:
		var days=p.get("days_old",0)
		return NAMES[stage(p)]+" · "+str(days)+(" día" if days==1 else " días")
	return NAMES[stage(p)]+" · "+str(p.age)+(" año" if p.age==1 else " años")

static func stature(age):
	if age<6: return .43+.025*age
	if age<13: return lerpf(.638,.849,(age-6.)/7.)
	if age<18: return lerpf(.86,1.,(age-13.)/5.)
	return 1.-.048*smoothstep(59.,85.,age)

static func dimensions(p):
	var height=stature(p.age)
	var breadth=height*(1.+.11*(1.-smoothstep(4.,15.,p.age))+.046*smoothstep(42.,73.,p.age))
	return Vector3(p.width*breadth,p.height*height,p.width*breadth)

static func head_scale(age):
	return 1.+.39*(1.-smoothstep(2.,16.,age))

static func height(p):
	return (1.68 if p.style%2 else 1.82)*dimensions(p).y

static func speed(age):
	if age<6: return .58
	if age<13: return .82
	return 1.-.25*smoothstep(60.,83.,age)

static func age_lines(age):
	return smoothstep(32.,76.,age)

static func greying(age):
	return smoothstep(41.,76.,age)*.87

static func adapt_rig(a,p):
	a.rig.set_bone_pose_scale(a.rig.find_bone("head"),Vector3.ONE*head_scale(p.age))
	a.figure.scale=dimensions(p)
	a.maturity=age_lines(p.age)
	a.youth=1.-smoothstep(5.,17.,p.age)

static func walk(a):
	var energy=a.youth
	var sway=sin(a.phase*.73)
	var stoop=.121*a.maturity
	var watch=a.attention
	var breath=.011*sin(a.face_time*(2.1+.36*energy))
	a.rotate_joint("spine_01",stoop*.38+breath,0.,0.)
	a.rotate_joint("spine_03",stoop*.62-breath*.38,watch.y*.23,0.)
	a.rotate_joint("neck_01",-.42*stoop+watch.x*.31,watch.y*.29,.013*sway)
	if a.pace>.0 and energy>.01:
		var step=sin(PI*a.stride_cycle.steps)
		for signum in [-1,1]:
			var suffix="_l" if signum==1 else "_r"
			a.rotate_joint("lowerarm"+suffix,.39-(.43+.13*signum*step)*a.pace*energy,signum*.04,signum*.073)
