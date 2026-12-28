extends RefCounted

const Atlas=preload("atlas.gd")
const Streets=preload("streets.gd")
const Climate=preload("climate.gd")
const Snow=preload("snow.gd")
const PICKUP=0
const RIDING=1
const EXIT=2
const LANE=1.35
const STEP=4.8

# State = centre of a road segment (X,Z) plus the direction of travel.
# Directed segments prevent a U-turn across the centre line at the kerb.
static func right(v):
	return Vector2i(-v.y,v.x)

static func pos(v,height=.05):
	return Vector3(v.x,height,v.y)

static func pickup(point):
	var row=clampi(roundi(point.z/18.),-2,2)*18
	var side=1 if point.z>=row else -1
	if absi(row)==36: side=-signi(row)
	return Vector3i(clampi(roundi(point.x/18.),-2,2)*18,row,side)

static func stop(lot):
	var side=Atlas.face(lot)
	var center=Atlas.center(lot)
	return Vector3i(roundi(center.x),roundi(center.z)+9*side,-side)

static func curb(state):
	return Vector3(state.x,.14,state.y+3.5*state.z)

static func directed(state):
	return Vector4i(state.x,state.y,state.z,0)

static func itinerary(start,end):
	var todo=[start]
	var parent={start:start}
	var i=0
	while i<todo.size():
		var here=todo[i]
		i+=1
		if here==end:
			var route=[here]
			while here!=start:
				here=parent[here]
				route.push_front(here)
			return route
		var forward=Vector2i(here.z,here.w)
		var junction=Vector2i(here.x,here.y)+forward*9
		for heading in [forward,right(forward),-right(forward)]:
			var center=junction+heading*9
			if absi(center.x)>45 or absi(center.y)>36: continue
			var key=Vector4i(center.x,center.y,heading.x,heading.y)
			if not parent.has(key):
				parent[key]=here
				todo.append(key)
	return []

static func lane(segment):
	var direction=Vector2i(segment.z,segment.w)
	return Vector2(segment.x,segment.y)+Vector2(right(direction))*LANE

static func path(segments):
	var points=PackedVector3Array([pos(lane(segments[0]))])
	for i in range(1,segments.size()):
		var prev=segments[i-1]
		var current=segments[i]
		var a=Vector2(prev.z,prev.w)
		var b=Vector2(current.z,current.w)
		if a!=b:
			var begin=lane(prev)+a*4.5
			var finish=lane(current)-b*4.5
			var corner=begin+a*(finish-begin).dot(a)
			for k in 9:
				var t=k/8.
				points.append(pos(begin.lerp(corner,t).lerp(corner.lerp(finish,t),t)))
		points.append(pos(lane(current)))
	return points

static func quote(origin,lot):
	if lot<0 or lot>=20: return {}
	var start=pickup(origin)
	var end=stop(lot)
	if start==end or origin.distance_to(Atlas.doorstep(lot))<7.: return {}
	var route=itinerary(directed(start),directed(end))
	if not route: return {}
	var points=path(route)
	var lengths=PackedFloat32Array([0.])
	for i in range(1,points.size()):
		lengths.append(lengths[-1]+points[i-1].distance_to(points[i]))
	var fare=4+ceili(lengths[-1]*.135)
	return {"lot":lot,"fare":fare,"pickup":curb(start),"drop":curb(end),
		"points":points,"lengths":lengths,"previous":0.,"distance":0.,"phase":PICKUP}

static func current(p):
	if p.tasks.is_empty(): return {}
	return p.tasks[0].get("taxi",{})

static func reserve(sim,lot):
	var p=sim.player()
	if p.tasks.size()>=10:
		sim.tell("La cola de acciones está llena")
		return false
	for person in sim.s.people:
		if person.world!=p.world: continue
		for task in person.tasks:
			if task.has("taxi") and task.taxi.phase!=EXIT:
				sim.tell("El taxi está ocupado en este momento")
				return false
	var origin=p.pos if not p.tasks else p.tasks[-1].end
	var trip=quote(origin,lot)
	if not trip:
		sim.tell("El destino está cerca. Puedes ir andando")
		return false
	if sim.household().money<trip.fare:
		sim.tell("El taxi cuesta %d €"%trip.fare)
		return false
	if not sim.queue(p,"Recogida",trip.pickup,1): return false
	var task=p.tasks[-1]
	task.taxi=trip
	task.end=Atlas.doorstep(lot)+Vector3.UP*.14
	sim.tell("Taxi reservado · %s · %d € al subir"%[Atlas.SITES[p.world][lot],trip.fare])
	return true

static func sample(trip,metres):
	var d=clampf(metres,0.,trip.lengths[-1])
	var i=clampi(trip.lengths.bsearch(d),1,trip.points.size()-1)
	var span=trip.lengths[i]-trip.lengths[i-1]
	return trip.points[i-1].lerp(trip.points[i],(d-trip.lengths[i-1])/span)

static func walk_out(sim,p,t):
	if not sim.road.has(p.world): sim.road[p.world]=Streets.new(p.world)
	t.path=sim.road[p.world].route(p.pos,t.end)
	# The kerb and doorstep can round to the same 0.5 m navigation cell.
	if t.path.is_empty() or t.path[-1].distance_to(t.end)<.3: t.path.append(t.end)
	t.verb="Caminar"
	t.left=1
	t.taxi.phase=EXIT

# Called once per simulation minute, after walking to the pickup point.
static func advance(sim,p,t):
	var trip=t.taxi
	if trip.phase==EXIT: return false
	if trip.phase==PICKUP:
		var h=sim.s.homes[p.family]
		if h.money<trip.fare:
			walk_out(sim,p,t)
			if sim.s.active==p.id: sim.tell("El saldo ha cambiado. Continúas a pie sin cargo")
			return true
		h.money-=trip.fare
		trip.phase=RIDING
		t.verb="Taxi"
		t.left=ceili(trip.lengths[-1]/STEP)
		p.pos=trip.points[0]
		p.erase("rest_lot")
		if sim.s.active==p.id: sim.tell("En taxi a %s · −%d €"%[Atlas.SITES[p.world][trip.lot],trip.fare])
		return true
	if trip.distance>=trip.lengths[-1]:
		p.pos=trip.drop
		walk_out(sim,p,t)
		sim.memory(p,"Taxi a %s · %d €"%[Atlas.SITES[p.world][trip.lot],trip.fare])
		return true
	var weather=sim.condition(p.world)
	var speed=STEP*Climate.DRIVING[weather]*Snow.driving(Snow.depth(p.world,sim.climate_time(),sim.s.length))
	var remaining=trip.lengths[-1]-trip.distance
	var acceleration=clampf((trip.distance+1.6)/5.,.36,1.)
	var braking=clampf(remaining/6.,.4,1.)
	trip.previous=trip.distance
	trip.distance=minf(trip.lengths[-1],trip.distance+speed*minf(acceleration,braking))
	p.pos=sample(trip,trip.distance)
	t.left=1+ceili((trip.lengths[-1]-trip.distance)/speed)
	return true
