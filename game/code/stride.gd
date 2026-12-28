extends RefCounted

# A step is one heel strike to the opposite heel strike. Work in rest-skeleton
# coordinates so width, height and child scale never change bone lengths.
var legs=[]
var step_length=0.
var steps=.48
var sole=0.
var shoe_size=Vector2.ZERO
var shoe_center=0.
var lateral=.093
var clearance=.0

func prepare(a,shoe):
	var rig=a.rig
	for side in ["_l","_r"]:
		var thigh=rig.find_bone("thigh"+side)
		var knee=rig.find_bone("calf"+side)
		var ankle=rig.find_bone("foot"+side)
		var hip=rig.get_bone_global_rest(thigh).origin
		var shin=rig.get_bone_global_rest(knee).origin
		var foot=rig.get_bone_global_rest(ankle).origin
		legs.append({"thigh":thigh,"knee":knee,"ankle":ankle,"hip":hip,"foot":foot,
			"upper":hip.distance_to(shin),"lower":shin.distance_to(foot),
			"up_axis":hip.direction_to(shin),"low_axis":shin.direction_to(foot)})
	var boot=rig.get_node("Foot"+str(shoe)).get_aabb()
	var scale=a.figure.scale
	sole=(.002-boot.position.y)*scale.y
	shoe_size=Vector2(boot.size.x-absf(legs[0].foot.x)*2.,boot.size.z)*scale.x
	shoe_center=boot.get_center().z*scale.x
	lateral=absf(legs[0].hip.x)*.91
	var leg=legs[0].upper+legs[0].lower
	step_length=leg*[.745,.655,.809][a.gait]*scale.x*(1.-.21*a.maturity)
	clearance=leg*[.142,.110,.184][a.gait]*(1.-.27*a.maturity+.15*a.youth)

func advance(distance):
	steps+=distance/step_length

func solve(a):
	var weight=a.pace
	var rig=a.rig
	var width=a.figure.scale.x
	var stride=step_length/width
	# Shift the pelvis over the supporting leg. Lower it during double support.
	var support=sin(steps*PI)
	var drop=stride*stride/(8.*(legs[0].upper+legs[0].lower))
	var y_shift=-.014-drop*(1.-support*support*.92)
	var shift=Vector3(.023*support,y_shift,0.)*weight
	a.figure.position=shift*a.figure.scale
	for i in 2:
		var leg=legs[i]
		var side=1. if i==0 else -1.
		var t=fposmod(steps-i,2.)
		# The heel is fixed on the pavement for the first half of a cycle.
		# Swing through with the knee bent, then dorsiflex for heel strike.
		var swing=clampf(t-1.,0.,1.)
		var arc=sin(PI*swing)
		var forward=(.5-t+2.*smoothstep(.0,1.,swing))*stride
		var lift=clearance*arc*(1.+.32*cos(PI*swing))
		var pitch=.49*arc*cos(swing*PI)+.17*arc
		var foot=Vector3(side*lateral,leg.foot.y+lift,leg.foot.z+forward)-shift
		var neutral=Vector3(leg.hip.x*1.41,leg.foot.y,leg.foot.z+.029)
		var goal=neutral.lerp(foot,weight)
		var axis=leg.hip.direction_to(goal)
		var length=clampf(leg.hip.distance_to(goal),.001,leg.upper+leg.lower-.0002)
		var along=(leg.upper*leg.upper-leg.lower*leg.lower+length*length)/(2.*length)
		var bend=Vector3(.079*side,0.,1.).slide(axis).normalized()
		var knee=leg.hip+axis*along+bend*sqrt(maxf(0.,leg.upper*leg.upper-along*along))
		var upper=Quaternion(leg.up_axis,leg.hip.direction_to(knee))
		var lower=Quaternion(leg.low_axis,knee.direction_to(leg.hip+axis*length))
		var parent=rig.get_bone_global_pose(rig.get_bone_parent(leg.thigh)).basis.get_rotation_quaternion()
		rig.set_bone_pose_rotation(leg.thigh,(parent.inverse()*upper).normalized())
		rig.set_bone_pose_rotation(leg.knee,(upper.inverse()*lower).normalized())
		var angle=Quaternion.from_euler(Vector3(pitch*weight,.057*side,0.))
		rig.set_bone_pose_rotation(leg.ankle,(lower.inverse()*angle).normalized())
