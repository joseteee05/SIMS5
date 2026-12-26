extends RefCounted
# Joint targets live in actor-local space. Bones keep their original length.
static func joint(a,bone):
	return a.to_local(a.rig.to_global(a.rig.get_bone_global_pose(a.rig.find_bone(bone)).origin))

static func sit(a,seat,amount):
	var y=seat.height
	var wave=sin(a.phase*.63)
	var glance=a.glance*(.73+.27*cos(a.face_time*.98))*amount
	var type_keys=seat.pose=="study"
	var meal=seat.pose=="eat"
	var high=seat.kind==46
	var relaxed=seat.kind in [0,18,37]
	var lean=.25 if type_keys else (.11 if meal else (-.103 if relaxed else .04))
	var bend=sin(PI*amount)
	a.rotate_joint("spine_02",(lean+.018*wave)*amount+.28*bend,.025*wave+.245*glance,.012*wave)
	a.rotate_joint("head",(.185 if type_keys or meal else .046)*amount+.012*wave,.047*wave if type_keys else .13*wave+.62*glance,.021*wave-.055*glance)
	var hip=joint(a,"pelvis")
	var seat_y=y+clampf(hip.y*.114,.068,.123)
	a.figure.position=Vector3(0,(seat_y-hip.y)*amount,.029*bend)
	for signum in [-1,1]:
		var suffix="_l" if signum==1 else "_r"
		var thigh=joint(a,"thigh"+suffix)
		var upper=thigh.distance_to(joint(a,"calf"+suffix))
		var lower=joint(a,"calf"+suffix).distance_to(joint(a,"foot"+suffix))
		var shin=lower*(.936 if relaxed else .975)
		var ankle_height=.076+(.173 if high else 0.)
		var knee_y=clampf(ankle_height+shin,seat_y-(.113 if relaxed else .10),seat_y+.057)
		if seat.kind==37: knee_y+=.041
		var knee=Vector3(signum*(absf(thigh.x)+.026),knee_y,thigh.z+upper)
		var kick=sqrt(maxf(0.,lower*lower-pow(knee_y-ankle_height,2)))
		var ankle=Vector3(knee.x,knee_y-minf(lower,knee_y-ankle_height),knee.z+kick*(-1. if high else 1.))
		a.reach_for("thigh"+suffix,"calf"+suffix,joint(a,"calf"+suffix).lerp(knee,amount))
		a.reach_for("calf"+suffix,"foot"+suffix,joint(a,"foot"+suffix).lerp(ankle,amount))
		var foot=joint(a,"foot"+suffix)
		var toe=foot+Vector3(.013*signum,-.056 if foot.y<.119 else -.092,.112)
		a.reach_for("foot"+suffix,"ball"+suffix,joint(a,"ball"+suffix).lerp(toe,amount))
		var typing=sin(a.phase*4.73+signum)
		var hand=Vector3(signum*(.147+.011*wave),seat_y+.066,.208+.009*wave)
		if type_keys:
			hand=Vector3((.114+.009*wave)*signum,.856+.009*typing,.465)
		elif meal:
			hand=Vector3(.132*signum,.93,.414)
		var shoulder=joint(a,"upperarm"+suffix)
		var forearm=joint(a,"lowerarm"+suffix)
		var arm_length=shoulder.distance_to(forearm)
		var fore_length=forearm.distance_to(joint(a,"hand"+suffix))
		var span=clampf(hand.distance_to(shoulder),.01,arm_length+fore_length)
		var along=(arm_length*arm_length-fore_length*fore_length+span*span)/(2.*span)
		var axis=shoulder.direction_to(hand)
		var bend_axis=Vector3(.48*signum,-1.,-.3).slide(axis).normalized()
		var elbow=shoulder+axis*along+bend_axis*sqrt(maxf(0.,arm_length*arm_length-along*along))
		a.reach_for("upperarm"+suffix,"lowerarm"+suffix,joint(a,"lowerarm"+suffix).lerp(elbow,amount))
		a.reach_for("lowerarm"+suffix,"hand"+suffix,joint(a,"hand"+suffix).lerp(hand,amount))
		var wrist=joint(a,"hand"+suffix)
		var palm=wrist+Vector3(-.021*signum,-.021+.008*typing if type_keys else -.029,.09)
		a.reach_for("hand"+suffix,"middle_01"+suffix,joint(a,"middle_01"+suffix).lerp(palm,amount))
		# Rotate about the wrist-to-knuckle axis so the palm rests on the knee or keyboard.
		var bone=a.rig.find_bone("hand"+suffix)
		var knuckle=a.rig.find_bone("middle_01"+suffix)
		if bone>=0 and knuckle>=0:
			var ray=a.rig.get_bone_rest(knuckle).origin.normalized()
			var twist=Quaternion(ray,signum*amount*(1.13 if type_keys else .95))
			a.rig.set_bone_pose_rotation(bone,a.rig.get_bone_pose_rotation(bone)*twist)
		if type_keys:
			for digit in ["index","middle","ring","pinky"]:
				a.rotate_joint(digit+"_02"+suffix,.17+.14*typing,0,-.22*signum)

static func sleep(a,seat,amount):
	var wave=sin(a.phase*.87)
	var hip=joint(a,"pelvis")
	a.figure.rotation.x=-PI*.5*amount
	a.figure.position=hip.lerp(Vector3(0,seat.height+.119,0),amount)-a.figure.basis*hip
	a.rotate_joint("spine_02",(.032+.013*wave)*amount,0,.024*amount)
	a.rotate_joint("head",.124*amount,.41*amount,.025*wave)
	a.shape("Blink",amount)
	a.shape("Smile",.06)
	for signum in [-1,1]:
		var side="_l" if signum==1 else "_r"
		a.rotate_joint("thigh"+side,-.043*amount,0,-.066*signum)
		a.rotate_joint("calf"+side,.11*amount,0,0)
		a.rotate_joint("foot"+side,.28*amount,.1*signum,0)
		a.rotate_joint("upperarm"+side,-.095*amount,0,-.61*signum)
		a.rotate_joint("lowerarm"+side,.34+.17*amount,0,-.18*signum)
		var wrist=joint(a,"hand"+side)
		var toward=Vector3(.228*signum,seat.height+.088,.155)
		a.reach_for("lowerarm"+side,"hand"+side,wrist.lerp(toward,amount))
		var knuckle=joint(a,"middle_01"+side)
		var palm=joint(a,"hand"+side)+Vector3(-signum*.02,-.01,.077)
		a.reach_for("hand"+side,"middle_01"+side,knuckle.lerp(palm,amount))
