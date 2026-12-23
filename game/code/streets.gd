extends RefCounted
const Atlas=preload("atlas.gd")
var grid=AStarGrid2D.new()
func _init(world):
	grid.region=Rect2i(-93,-77,187,175 if world in [1,5] else 155)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for x in range(-93,94):
		for z in range(grid.region.position.y,grid.region.end.y):
			var path=abs(wrapi(z+18,0,36)-18)
			var cross=abs(wrapi(x,0,36)-18)
			if path<=5 or cross<=5:
				grid.set_point_weight_scale(Vector2i(x,z),1.85 if path>=5 or cross>=6 and cross<=8 else 4.5)
	for i in 20:
		var v=index(Atlas.center(i))
		var side=Atlas.face(i)
		var k=Atlas.kind(world,i)
		if k!="garden":
			grid.fill_solid_region(Rect2i(v+Vector2i(-9,-9 if side==1 else -5),Vector2i(19,15)))
		else:
			grid.fill_solid_region(Rect2i(v-Vector2i(4,4),Vector2i(9,9)))
		for a in [-1,1]:
			grid.fill_solid_region(Rect2i(v+Vector2i(a*11-1,-9),Vector2i(3,19)))
			if k in ["food","home"]:
				grid.fill_solid_region(Rect2i(v+Vector2i(a*6-3,side*8-1),Vector2i(7,3)))
func index(v):
	return Vector2i(roundi(v.x*2.0),roundi(v.z*2.0))
func clear_cell(v):
	var c=index(v)
	c.x=clampi(c.x,-93,93)
	c.y=clampi(c.y,-77,grid.region.end.y-1)
	if not grid.is_point_solid(c): return c
	for r in range(1,30):
		for dir in [Vector2i.DOWN,Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT]:
			var p=c+dir*r
			if grid.is_in_boundsv(p) and not grid.is_point_solid(p): return p
	return Vector2i.ZERO
func route(from,to):
	var ids=grid.get_id_path(clear_cell(from),clear_cell(to))
	var path=PackedVector3Array()
	for i in range(1,ids.size()):
		if i<ids.size()-1 and ids[i+1]-ids[i]==ids[i]-ids[i-1]: continue
		var cell=ids[i]
		path.append(Vector3(cell.x*0.5,0.14,cell.y*0.5))
	return path
