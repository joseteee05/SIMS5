extends RefCounted

# A decimetre grid for the room itself. Unlike the street grid its axes follow the lot.
const Placement=preload("placement.gd")
const Atlas=preload("atlas.gd")
const ENTRANCE=Vector2i(0,20)
const CLEARANCE=.15
var grid=AStarGrid2D.new()
var barriers=[]
var room: Transform3D

func _init(lot,places,extra=0.):
	room=Transform3D(Basis(Vector3.UP,PI if Atlas.face(lot)<0 else 0.),Atlas.center(lot))
	grid.region=Rect2i(-39,-39,79,61)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for entry in places:
		var k=entry[0]
		var at=entry[1]
		if Placement.ITEMS[k][9] in ["textil","techo","pared"] or at.y>.20: continue
		var area=obstacle(k,at,entry[2]).grow(extra)
		if k in [12,13,14]: barriers.append(area)
		block(area)

static func obstacle(k,at,angle):
	# The desk chair extends beyond the table, centered on its front edge.
	if k==7: at+=Vector3(0,0,.37).rotated(Vector3.UP,angle)
	return Placement.footprint(k,at,angle).grow(CLEARANCE)

static func crosses(rect,a,b):
	if rect.has_point(a) or rect.has_point(b): return true
	if a.is_equal_approx(b): return false
	var box=AABB(Vector3(rect.position.x,0,rect.position.y),Vector3(rect.size.x,1.,rect.size.y))
	return box.intersects_segment(Vector3(a.x,.5,a.y),Vector3(b.x,.5,b.y))!=null

func separated(a,b):
	for wall in barriers:
		if crosses(wall,Vector2(a)*.1,Vector2(b)*.1): return true
	return false

func block(area):
	var start=Vector2i((area.position*10.).ceil())
	var end=Vector2i((area.end*10.).floor())
	var section=Rect2i(start,end-start+Vector2i.ONE).intersection(grid.region)
	if section.has_area(): grid.fill_solid_region(section)

func cell(pos):
	var v=room.inverse()*pos
	return Vector2i(roundi(v.x*10),roundi(v.z*10))
func point(id):
	return room*Vector3(id.x*.1,Placement.FLOOR,id.y*.1)
func clear(id):
	return grid.is_in_boundsv(id) and not grid.is_point_solid(id)

func route(start,destination):
	var result=PackedVector3Array()
	if not clear(start) or not clear(destination): return result
	var ids=grid.get_id_path(start,destination)
	for i in ids.size():
		if i>0 and i<ids.size()-1 and ids[i+1]-ids[i]==ids[i]-ids[i-1]: continue
		result.append(point(ids[i]))
	return result

func approach(start,seat):
	var center=cell(seat.position)
	var front=seat.facing-room.basis.get_euler().y
	var forward=Vector2(sin(front),cos(front))
	var preferred=Vector2(center)+forward*(3. if seat.kind!=7 else -5.)
	if seat.kind in [1,20]: preferred=Vector2(center)
	# Search near the chosen place, never across a wall or along a diagonal through a solid corner.
	var candidates=[]
	var reach=15 if seat.kind in [1,2,20] else 10
	for x in range(-reach,reach+1):
		for z in range(-reach,reach+1):
			var dest=center+Vector2i(x,z)
			if not clear(dest) or x*x+z*z>reach*reach: continue
			if seat.kind in [0,3,18,37,38] and forward.dot(Vector2(x,z))<1.: continue
			candidates.append(dest)
	candidates.sort_custom(func(a,b):return preferred.distance_squared_to(a)<preferred.distance_squared_to(b))
	for dest in candidates:
		if separated(dest,center): continue
		var path=route(start,dest)
		if path.size(): return path
	return PackedVector3Array()

static func assign(task,points,lot):
	var length=0.
	for i in range(1,points.size()): length+=points[i].distance_to(points[i-1])
	task.walk=points
	task.walk_lot=lot
	task.walk_length=length
	task.walk_time=maxi(1,ceili(length/1.26))
	task.approach=task.walk_time

static func sample(task,subminute):
	var left=task.walk_length*clampf((task.walk_time-task.approach+subminute)/task.walk_time,0.,1.)
	for i in range(1,task.walk.size()):
		var span=task.walk[i-1].distance_to(task.walk[i])
		if left<=span: return task.walk[i-1].move_toward(task.walk[i],left)
		left-=span
	return task.walk[-1]
