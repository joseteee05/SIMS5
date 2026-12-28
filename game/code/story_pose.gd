extends RefCounted

# A listener looks up and nods. The storyteller opens the hands towards
# the listener, pauses, then draws a shape in the air with the right hand.
static func perform(a,role,amount):
	var time=a.face_time
	var listening=role=="Escuchar"
	var breath=sin(time*2.7)
	var speak=.5+.5*sin(time*2.4)
	var nod=.13*sin(time*5.7)*smoothstep(.0,.56,sin(time*2.15))
	a.rotate_joint("head",a.attention.x*.69+amount*(nod if listening else -.047*breath),a.attention.y*.46,.061*breath*amount)
	if listening:
		a.rotate_joint("spine_02",-.046*amount,0.,.023*breath)
		a.shape("Smile",.5+.32*speak)
		a.shape("Brow",.32*amount)
		return
	a.rotate_joint("spine_02",.048*amount,.14*breath*amount,.029*breath)
	for side in [-1,1]:
		var suffix="_l" if side==1 else "_r"
		var active=.5+.5*side*sin(time*2.08)
		var gesture=smoothstep(.04,.87,active)
		var shoulder=a.Posture.joint(a,"upperarm"+suffix)
		var elbow=shoulder+Vector3(side*(.052+.035*gesture),-.215+.065*gesture,.015+.094*gesture)*a.figure.scale
		var wrist=elbow+Vector3(side*(-.085+.123*gesture),-.14+.28*gesture,.11+.085*gesture)*a.figure.scale
		for data in [["upperarm","lowerarm",elbow],["lowerarm","hand",wrist]]:
			var pos=a.Posture.joint(a,data[1]+suffix)
			a.reach_for(data[0]+suffix,data[1]+suffix,pos.lerp(data[2],amount))
		var hand=a.rig.find_bone("hand"+suffix)
		var knuckle=a.rig.find_bone("middle_01"+suffix)
		var axis=a.rig.get_bone_rest(knuckle).origin.normalized()
		var twist=Quaternion(axis,side*gesture*amount*1.45)
		a.rig.set_bone_pose_rotation(hand,(twist*Quaternion.from_euler(Vector3(.23*gesture,.09*breath,.1*side))).normalized())
