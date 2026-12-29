extends RefCounted

const Walk=preload("walk.gd")
const HOLD=7
const TARGETS=[Vector2i(17,-20),Vector2i(0,19),Vector2i(-11,14),Vector2i(26,-25),Vector2i(2,-16)]
const AXES=[Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN,Vector2i.RIGHT]

static func learned(child):
	return child.age>=2 or (child.age==1 and child.get("steps",0)>0)

# Compress the grid's small alternating axis / diagonal steps. At a cell
# corner both adjacent cells must be free, just like the original search.
static func straight(nav,a,b):
	var count=ceili(a.distance_to(b)*40.)
	var last=nav.cell(a)
	for i in range(1,count+1):
		var next=nav.cell(a.lerp(b,float(i)/count))
		if not nav.clear(next): return false
		if last.x!=next.x and last.y!=next.y:
			if not nav.clear(Vector2i(last.x,next.y)) or not nav.clear(Vector2i(next.x,last.y)): return false
		last=next
	return true

static func shorten(nav,points):
	var result=PackedVector3Array([points[0]])
	var index=0
	while index<points.size()-1:
		var next=points.size()-1
		while next>index+1 and not straight(nav,points[index],points[next]): next-=1
		result.append(points[next])
		index=next
	return result

# The adult reaches a free patch first. Approach the adult head-on along
# a clear final half metre. A saved path is independent of the camera.
static func plan(sim,adult,child,lot,nav):
	var from=sim.Use.start_cell(nav,adult,lot)
	var small=sim.Use.navigation(sim,child,lot,child.id)
	var home=small.cell(small.room*child.nursery_at)
	var targets=TARGETS.duplicate()
	if from!=Walk.ENTRANCE: targets.push_front(from)
	for wait in targets:
		if home.distance_to(wait)<15 or not small.clear(wait): continue
		var adult_path=nav.route(from,wait)
		if adult_path.is_empty(): continue
		for axis in AXES:
			var end=wait+axis*6
			var approach=end+axis*4
			if home.distance_squared_to(approach)>home.distance_squared_to(end): continue
			var space=true
			for i in range(-1,11):
				for j in range(-1,2):
					if not small.clear(wait+axis*i+Vector2i(axis.y,-axis.x)*j): space=false
			if not space: continue
			var path=small.route(home,approach)
			if path.is_empty(): continue
			path=shorten(small,path)
			path.append(small.point(end))
			var length=0.
			for i in range(1,path.size()):
				if Geometry3D.get_closest_point_to_segment(small.point(wait),path[i-1],path[i]).distance_to(small.point(wait))<.55:
					space=false
					break
				length+=path[i].distance_to(path[i-1])
			if not space or length>5.6: continue
			var facing=small.point(end)-small.point(wait)
			var span=ceili(length/(.302+.034*child.age))+2
			var route={"path":path,"lot":lot,"length":length,"span":span,"total":2*span+HOLD,
				"facing":atan2(facing.x,facing.z)}
			return {"adult":adult_path,"route":route}
	return {}

static func blocks(route,area,lot,transform):
	if route.lot!=lot: return false
	var last=transform*route.path[0]
	for v in route.path:
		var next=transform*v
		if Walk.crosses(area.grow(.10),Vector2(last.x,last.z),Vector2(next.x,next.z)): return true
		last=next
	return false

static func at(route,distance):
	for i in range(1,route.path.size()):
		var a=route.path[i-1]
		var b=route.path[i]
		var segment=a.distance_to(b)
		if distance<=segment: return a.move_toward(b,maxf(distance,0.))
		distance-=segment
	return route.path[-1]

# Ease only the ends of each leg so stride length stays constant through turns.
static func metres(route,t):
	var duration=route.span-1.
	t=clampf(t-.5,0.,duration)
	if t<1.: t=.5*t*t
	elif t>duration-1.: t=duration-1.-.5*pow(duration-t,2.)
	else: t-=.5
	return route.length*t/(duration-1.)

static func sample(route,elapsed):
	var t=clampf(elapsed,0.,route.total)
	var leg=minf(t,route.total-t)
	var distance=metres(route,leg)
	var direction=at(route,distance+.105)-at(route,distance-.105)
	var turn=smoothstep(route.span+HOLD-1.6,route.span+HOLD-.2,t)
	var heading=atan2(direction.x,direction.z)+PI*turn
	var walk=smoothstep(.48,1.52,leg)*(1.-smoothstep(route.span-1.52,route.span-.48,leg))
	return {"point":at(route,distance),"yaw":heading,"distance":distance,"moving":walk,
		"turn":turn,"hug":smoothstep(route.span-.5,route.span+1.4,leg)*(1.-smoothstep(route.span+HOLD-3.,route.span+HOLD-1.6,t)),
		"leg":leg,"time":t}

# The cancelled adult is released immediately. The child turns and retraces
# the already travelled portion without a second task or a completion reward.
static func recall(sim,adult,fraction):
	if not adult.tasks: return
	var t=adult.tasks.front()
	if not t.has("outing") or t.path or t.approach: return
	var route=t.outing
	var elapsed=route.total-t.left+fraction
	var leg=minf(minf(elapsed,route.total-elapsed),route.span)
	if leg<=.5: return
	var back=elapsed>=route.total-route.span
	var child=sim.s.people[t.care_child]
	child.homeward={"route":route,"start":sim.s.time+fraction,"elapsed":elapsed,
		"pivot":0. if back else 1.15,"leg":leg}

static func comeback(state,clock):
	var delta=maxf(0.,clock-state.start)
	var elapsed=state.route.total-state.leg+maxf(0.,delta-state.pivot)
	var frame=sample(state.route,elapsed)
	frame.hug=0.
	if delta<state.pivot:
		var start=sample(state.route,state.elapsed)
		var turn=smoothstep(0.,state.pivot,delta)
		frame.yaw=lerp_angle(start.yaw,frame.yaw,turn)
		frame.turn=lerpf(start.turn,frame.turn,turn)
		frame.hug=start.hug*(1.-smoothstep(0.,.32,turn))
		frame.moving=start.moving*(1.-smoothstep(0.,.34,turn))+frame.moving*smoothstep(.66,1.,turn)
	return frame
