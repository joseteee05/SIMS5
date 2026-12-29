extends RefCounted

const Outing=preload("toddler_walk.gd")
const Bedtime=preload("bedtime.gd")

static func focus(g,task):
	var route=task.outing
	var box=AABB(route.path[0],Vector3.ZERO)
	for v in route.path: box=box.expand(v)
	box=box.expand(task.walk[-1])
	g.focus=box.get_center()+Vector3.UP*.60
	g.yaw=route.facing+1.11
	g.pitch=.59
	g.distance=2.+box.size.length()*.84
	g.view()

# Solve the hip and knee against a moving ankle target. The supporting ankle
# travels backwards by exactly the distance covered by the body on a straight.
static func step(leg,phase,stride,height,weight):
	var swing=phase>.5
	var progress=phase*2.-(1. if swing else 0.)
	var arc=sin(PI*progress) if swing else 0.
	var z=(smoothstep(0.,1.,progress)-.5 if swing else .5-progress)*stride*weight
	var rise=.038*arc*arc*weight
	var down=height-.088-.0295-rise
	var span=clampf(Vector2(down,z).length(),.0021,.21799)
	var flex=acos(clampf((span*span-.11*.11-.108*.108)/(.22*.108),-1.,1.))
	var hip=-atan2(z,down)-atan2(.108*sin(flex),.11+.108*cos(flex))
	leg[0].rotation=Vector3(hip,0.,0.)
	leg[1].rotation=Vector3(flex,0.,0.)
	leg[2].rotation=Vector3(-flex-hip+.22*sin(TAU*progress)*arc*weight,0.,0.)

static func child(view,route,state):
	var f=view.figure
	var walk=state.moving
	var hug=state.hug
	var steps=maxi(4,roundi(route.length/(.117*f.tall)))
	var stride=route.length/steps/f.tall
	var travel=state.distance if state.turn<.5 else route.length-state.distance
	var cycle=travel*steps/route.length*.5
	var bob=sin(cycle*TAU)
	var height=.321-.008*walk+.006*bob*bob*walk
	var mat=1.-smoothstep(.19,.34,state.distance)
	var point=view.to_local(state.point)
	point.y=height*f.tall+.016*mat
	f.position=point
	var turn=smoothstep(.03,.94,state.leg)
	f.rotation=Vector3(0.,lerp_angle(PI,state.yaw-view.global_rotation.y,turn),0.)
	f.chest.rotation=Vector3(.058*walk+.13*hug,.107*bob*walk,.064*bob*walk+.087*hug)
	f.head.rotation=Vector3(-.103-.17*hug+.037*walk*cos(cycle*TAU*2.),.051*bob*walk-.39*hug,.14*hug)
	f.shape("Smile",.24+.24*walk+.18*hug)
	f.shape("Speech",.1*walk)
	f.shape("Blink",lerpf(f.expression("Blink"),.96,hug))
	f.face.set_instance_shader_parameter("gaze",Vector2(.005*bob,-.014*walk))
	for i in 2:
		var s=1 if i else -1
		var phase=fposmod(cycle+.5*i,1.)
		step(f.legs[i],phase,stride,height,walk)
		var upper=f.arms[i][0]
		var forearm=f.arms[i][1]
		var balance=lerpf(.72,.39,(f.age-1.)*.25)
		var wave=s*cos(cycle*TAU)
		upper.rotation=Vector3(lerpf(-.45+(.38*wave-.31)*walk,-1.91,hug),0.,s*lerpf(.33+balance*walk,.45,hug))
		forearm.rotation=Vector3(lerpf(-.63-.23*walk,-.16,hug),-s*.24*hug,s*lerpf(-.31,-.42,hug))
	# Keep the torso clear of the legs while the adult draws the child close.
	f.chest.position.z=.036*hug

static func adult(view,a,state):
	var f=view.figure
	var hug=state.hug
	var low=smoothstep(.04,1.9,state.time) if state.turn<.99 else smoothstep(.25,3.7,state.leg)
	Bedtime.crouch(a,low,.29)
	a.rotate_joint("neck_01",(.079+.015*hug)*low,.051*hug,.23*hug)
	a.rotate_joint("head",(.093+.048*hug)*low,.164*hug,.10*hug)
	a.rotate_joint("spine_02",(.151+.035*hug)*low,0.,.123*hug)
	a.shape("Smile",.81*low)
	var wave=sin(state.time*4.5)*(1.-hug)
	for side in [-1,1]:
		var suffix="_l" if side==1 else "_r"
		var welcome=Vector3(side*(.4+.036*wave),.66+.055*wave*side,.52)
		var shoulder=f.chest.to_global(Vector3(-side*.107,.016,-.018))
		var wrist=welcome.lerp(a.to_local(shoulder),hug)
		view.hand_to(a,side,wrist,low)
		var hand=a.Posture.joint(a,"hand"+suffix)
		var knuckle=a.Posture.joint(a,"middle_01"+suffix)
		var goal=hand+Vector3(-side*(.04+.067*hug),.026,.061)
		a.reach_for("hand"+suffix,"middle_01"+suffix,knuckle.lerp(goal,low))
		for digit in ["index","middle","ring","pinky"]:
			a.rotate_joint(digit+"_02"+suffix,.11+.27*hug,0.,-side*(.14+.09*hug))

static func animate(view,g,person,task,p):
	if task.has("outing"):
		var route=task.outing
		var state=Outing.sample(route,route.total-task.left+g.accum)
		child(view,route,state)
		adult(view,g.people[person.id],state)
	elif p.has("homeward"):
		var state=Outing.comeback(p.homeward,g.sim.s.time+g.accum)
		child(view,p.homeward.route,state)
