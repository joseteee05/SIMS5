extends RefCounted

const Atlas=preload("atlas.gd")
const Catalog=preload("catalog.gd")
# Carpet-level pivot, rotation, contact surface and accessible slots, in the object's local frame.
const PROFILES={
	0:["sit",.533,.205,0.,[0.,-.669,.669]],
	1:["sleep",.592,.045,0.,[-.343,.343]],
	2:["eat",.462,0.,PI*.5,[-.62,.76]],
	3:["sit",.445,.012,0.,[0.]],
	7:["study",.489,.724,PI,[0.]],
	18:["sit",.552,.092,2.13,[0.]],
	20:["nap",.514,.025,PI*.5,[0.]],
	37:["sit",.502,.126,0.,[0.]],
	38:["sit",.455,.052,0.,[0.]],
	46:["sit",.696,.024,0.,[0.]]
}
# Index and local coordinates shared with the home layout.
const BED=[1,-3.26,-2.73]
const SOFA=[0,2.3,-.41]
const DESK=[7,.31,-3.49]
const CHAIR=[18,.43,.99]
const Walk=preload("walk.gd")
const HEARTH=Vector3(2.87,.18,-3.69)
const FIXED=[
	[12,Vector3(-1.78,.18,-3.39),0.,false],
	[12,Vector3(-1.78,.18,-1.84),0.,false],
	[12,Vector3(-3.43,.18,-.21),PI/2,false],
	[32,Vector3(-1.278,.18,-1.318),.41,false],
	[33,Vector3(3.77,.18,-1.74),-.97,false],
	[25,Vector3(1.88,1.71,-.79),0.,false],
	[25,Vector3(-3.18,1.71,-1.62),0.,false]]
const BASE={
		"home":[BED,[17,-2.18,-3.83],SOFA,[15,2.18,0.82],[16,2.16,0.83],[6,HEARTH.x,HEARTH.z],[19,-0.93,-3.77],[8,-3.62,1.54],[9,-2.57,1.79],DESK,[12,-1.91,1.43],[5,3.88,-0.43],CHAIR,[19,3.72,1.74]],
		"music":[[10,2,-3.8],[10,-2,-3.8],[15,0,-0.45],[0,2.63,-1.7],[0,-2.67,-1.7],[5,-3.8,-3.2],[5,3.8,-3.2]],
		"food":[[6,2.67,-3.6],[6,0.66,-3.6],[2,-2.66,-1.7],[2,2.29,0.44],[2,-2.6,1.1],[4,-0.2,-2.8],[11,-2.65,-4]],
		"work":[[7,2.75,-1.22],[7,0,-1.22],[7,-2.75,-1.22],[11,0,-3.85],[4,3.5,-3.7],[4,-3.5,-3.7]],
		"study":[[11,-2.58,-3.87],[11,0,-3.87],[11,2.58,-3.87],[7,-2,-1],[7,2,-1],[0,1,1.5]]}
const SPANS={"sit":35,"sleep":180,"nap":55,"study":60,"eat":22}
const HEIGHT={0:1.04,1:.78,2:1.02,3:.94,6:1.15,7:1.19,8:2.05,9:.64,10:1.25,11:2.37,18:1.,20:1.02,21:.92,22:.47,37:1.16,38:.93,42:.08,46:.74,47:1.09}
static func hit(places,ray,dir):
	var nearest=INF
	var found={}
	for entry in places:
		var k=entry[0]
		var row=Catalog.ITEMS[k]
		if row[2].is_empty(): continue
		var frame=Transform3D(Basis(Vector3.UP,entry[2]),entry[1])
		var start=frame.inverse()*ray
		var local_dir=frame.basis.inverse()*dir
		var size=Vector3(row[5],HEIGHT.get(k,.48),row[6])
		var offset=Vector3(-size.x*.5,0.,-size.z*.5)
		if k==7:
			offset.z=-.45
			size.z=1.77
		var pos=AABB(offset,size).intersects_ray(start,local_dir)
		if pos==null: continue
		var dist=start.distance_squared_to(pos)
		if dist>=nearest: continue
		nearest=dist
		found={"entry":entry,"x":pos.x}
	return found

static func gathering(sim,world,lot):
	for e in sim.s.get("visits",{}).values():
		if e.world==world and e.lot==lot: return e
	return {}

static func reserved(sim,p,lot,origin,k,slot=-1,all_homes=false):
	var e=gathering(sim,p.world,lot)
	if e:
		for seat in e.seats:
			if seat.kind==k and seat.origin.is_equal_approx(origin) and (slot==-1 or seat.slot==slot): return true
	var ids=range(sim.s.people.size()) if all_homes else sim.s.homes[p.family].members
	for id in ids:
		if not all_homes and id==p.id and slot!=-1: continue
		var other=sim.s.people[id]
		if other.world!=p.world: continue
		for task in other.tasks:
			if not task.has("furn"): continue
			var seat=task.furn
			if seat.lot==lot and seat.kind==k and seat.origin.is_equal_approx(origin) and (slot==-1 or seat.slot==slot):
				return true
	return false

static func locate(sim,p,lot,entry,aim=0.):
	var k=entry[0]
	if not PROFILES.has(k): return {}
	var profile=PROFILES[k]
	var slots=profile[4]
	var best=INF
	var pick=-1
	for i in slots.size():
		var offset=absf(slots[i]-aim)
		if offset<best and not reserved(sim,p,lot,entry[1],k,i):
			pick=i
			best=offset
	if pick<0: return {}
	var angle=entry[2]+(PI if Atlas.face(lot)<0 else 0.)
	var rel=Vector3(slots[pick],0,profile[2])
	var facing=angle+profile[3]
	if k==2 and pick==1: facing+=PI
	if k==18: rel=rel.rotated(Vector3.UP,profile[3])
	var pos=Atlas.center(lot)+entry[1].rotated(Vector3.UP,angle-entry[2])+rel.rotated(Vector3.UP,angle)
	return {"kind":k,"origin":entry[1],"turn":entry[2],"lot":lot,"slot":pick,"pose":profile[0],
		"height":profile[1],"position":pos,"facing":facing,"custom":entry[3]}

static func navigation(sim,p,lot,child_id=-1):
	var kind=Atlas.kind(p.world,lot)
	var places=FIXED.duplicate() if kind=="home" else []
	for row in BASE.get(kind,[]): places.append([row[0],Vector3(row[1],.18,row[2]),0.,false])
	for e in sim.s.furniture.get("%s/%s"%[p.world,lot],[]): places.append([e.kind,e.pos,e.turn,true])
	var nav=Walk.new(lot,places,.10 if child_id>=0 else 0.)
	var h=sim.s.homes[p.family]
	if lot==sim.Nursery.lot(sim,p):
		for spot in sim.Nursery.areas(sim,h.id):
			if child_id>=0 and spot==sim.s.people[child_id].nursery_at: continue
			nav.block(sim.Nursery.bounds(spot).grow(.25 if child_id>=0 else Walk.CLEARANCE))
	return nav

static func start_cell(nav,p,lot):
	if p.tasks:
		var t=p.tasks.back()
		if t.get("walk_lot",-1)==lot: return nav.cell(t.walk[-1])
		if t.get("cook_lot",-1)==lot and nav.clear(nav.cell(t.indoors)): return nav.cell(t.indoors)
	elif p.get("rest_lot",-1)==lot and p.pos.distance_to(Atlas.doorstep(lot))<1.6:
		var cell=nav.cell(p.rest_point)
		if nav.clear(cell): return cell
	return Walk.ENTRANCE

static func blocks_route(sim,lot,entry):
	if Catalog.ITEMS[entry.kind][9] in ["textil","techo","pared"] or entry.pos.y>.20: return false
	if gathering(sim,sim.world(),lot): return true
	var area=Walk.obstacle(entry.kind,entry.pos,entry.turn)
	var h=sim.household()
	if lot==sim.Nursery.lot(sim,sim.player()):
		for spot in sim.Nursery.areas(sim,h.id):
			if area.intersects(sim.Nursery.bounds(spot)) or area.has_point(Vector2(spot.x,spot.z-.6)): return true
	var transform=Transform3D(Basis(Vector3.UP,PI if Atlas.face(lot)<0 else 0.),Atlas.center(lot)).inverse()
	for id in sim.household().members:
		var person=sim.s.people[id]
		if person.world!=sim.world(): continue
		if person.has("homeward") and sim.Nursery.Outing.blocks(person.homeward.route,area,lot,transform): return true
		if person.get("rest_lot",-1)==lot:
			var at=transform*person.rest_point
			if area.has_point(Vector2(at.x,at.z)): return true
		for task in person.tasks:
			if task.has("outing") and sim.Nursery.Outing.blocks(task.outing,area,lot,transform): return true
			if task.get("walk_lot",-1)!=lot or task.approach==0: continue
			var from=transform*task.walk[0]
			for v in task.walk:
				var to=transform*v
				if Walk.crosses(area,Vector2(from.x,from.z),Vector2(to.x,to.z)): return true
				from=to
	return false

static func go(sim,p,lot,point):
	var nav=navigation(sim,p,lot)
	var points=nav.route(start_cell(nav,p,lot),nav.cell(point))
	if points.is_empty():
		sim.tell("No hay paso libre hasta ese punto")
		return false
	if not sim.queue(p,"Caminar",Atlas.doorstep(lot),1):
		sim.tell("La cola de acciones está llena")
		return false
	Walk.assign(p.tasks.back(),points,lot)
	return true

static func order(sim,p,station,focus=true):
	if station.is_empty() or reserved(sim,p,station.lot,station.origin,station.kind,station.slot):
		if p.id==sim.s.active: sim.tell("El mueble está ocupado")
		return false
	var nav=navigation(sim,p,station.lot)
	var points=nav.approach(start_cell(nav,p,station.lot),station)
	if points.is_empty():
		if p.id==sim.s.active: sim.tell("No hay paso libre hasta el mueble")
		return false
	var verb=Catalog.ITEMS[station.kind][2]
	var door=Atlas.doorstep(station.lot)
	if not sim.queue(p,verb,door,SPANS[station.pose],-1,12 if station.pose=="study" else -1):
		if p.id==sim.s.active: sim.tell("La cola de acciones está llena")
		return false
	var t=p.tasks.back()
	t.furn=station
	t.indoors=station.position
	t.facing=station.facing
	Walk.assign(t,points,station.lot)
	t.reveal=focus
	if p.id==sim.s.active: sim.tell(Catalog.ITEMS[station.kind][0]+" · "+verb)
	return true

static func home(sim,p,verb,focus=true):
	var h=sim.s.homes[p.family]
	if h.world!=p.world: return false
	var choices=[BED] if verb=="Dormir" else ([DESK] if verb=="Estudiar" else [SOFA,CHAIR])
	for spec in choices:
		var entry=[spec[0],Vector3(spec[1],.18,spec[2]),0.,false]
		var station=locate(sim,p,h.lot,entry)
		if station and order(sim,p,station,focus): return true
	for item in sim.s.furniture.get("%s/%s"%[p.world,h.lot],[]):
		if item.kind not in PROFILES or Catalog.ITEMS[item.kind][2]!=verb: continue
		var station=locate(sim,p,h.lot,[item.kind,item.pos,item.turn,true])
		if station and order(sim,p,station,focus): return true
	return false

static func ready(p):
	if p.tasks.is_empty(): return false
	var t=p.tasks[0]
	return t.has("furn") and t.path.is_empty() and t.get("approach",0)==0

static func companion(sim,p,seat):
	if seat.kind!=0: return 0.
	for id in sim.s.homes[p.family].members:
		if id==p.id: continue
		var other=sim.s.people[id]
		if not ready(other) or other.world!=p.world: continue
		var s=other.tasks.front().furn
		if s.kind==0 and s.origin.is_equal_approx(seat.origin) and s.lot==seat.lot:
			return signf(PROFILES[0][4][s.slot]-PROFILES[0][4][seat.slot])
	return 0.

static func frame(g,p):
	if not ready(p): return
	var t=p.tasks.front()
	if not t.get("reveal",false): return
	t.reveal=false
	var s=t.furn
	if not g.room or g.city.open_lot!=s.lot: g.inside(s.lot)
	g.pet_camera=-1
	g.follow=false
	g.focus=t.indoors+Vector3.UP*(s.height+.245)
	g.yaw=t.facing+.51
	g.pitch=.19
	g.distance=2.91
	match s.pose:
		"study":
			g.yaw=t.facing+2.17
			g.pitch=.24
			g.distance=2.01
			g.focus+=Vector3(0,.115,.22).rotated(Vector3.UP,t.facing)
		"sleep":
			g.yaw=t.facing+1.12
			g.pitch=.86
			g.distance=1.83
			g.focus+=Vector3(-.34 if s.slot==1 else .34,-.03,-.31).rotated(Vector3.UP,t.facing)
		"nap":
			g.yaw=t.facing-1.21
			g.pitch=.48
		"eat":
			g.yaw=t.facing+1.19
			g.pitch=.26
		"sit":
			if s.kind==18:
				g.yaw=t.facing-.31
				g.distance=2.05
				g.pitch=.095
			if s.kind==0:
				g.yaw=t.facing-.36
				g.pitch=.143
				g.distance=2.48
				var side=companion(g.sim,p,s)
				if side!=0.:
					g.focus+=Vector3(side*.32,.035,0).rotated(Vector3.UP,t.facing)
					g.yaw=t.facing+.164
					g.distance=2.15
	g.view()
