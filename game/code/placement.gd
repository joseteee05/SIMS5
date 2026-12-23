extends RefCounted

const ITEMS=preload("catalog.gd").ITEMS
const FLOOR=.18
const AREA=Rect2(-4.146,-4.162,8.292,6.426)
const DOOR=Rect2(-.52,1.58,1.04,.7)
const FIRE="Deja libre la entrada de la vivienda"
const OUTSIDE="El objeto debe quedar dentro de la estancia"
const OCCUPIED="El objeto se solapa con otro mueble"
const HIGH="No cabe en esta superficie"
static func footprint(kind,v,angle):
	var row=ITEMS[kind]
	var size=Vector2(row[5],row[6])
	if absf(sin(angle))>.5: size=Vector2(size.y,size.x)
	return Rect2(Vector2(v.x,v.z)-size*.5,size)
static func plane_hit(ray,dir,height):
	return Plane(Vector3.UP,height).intersects_ray(ray,dir)
static func project(kind,turn,ray,dir,placed,free=false):
	var anchor=ITEMS[kind][9]
	var pitch=.01 if free else (.05 if anchor=="apoyo" else .25)
	var v=plane_hit(ray,dir,FLOOR)
	if v==null: return {}
	v=v.snapped(Vector3(pitch,.01,pitch))
	if anchor=="apoyo":
		# Intersect the actual upper surface in local coordinates so perspective
		# does not offset the object from the pointer.
		var highest=FLOOR
		for e in placed:
			var height=ITEMS[e[0]][7]
			if height<=0. or e[1].y+height<=highest: continue
			var hit=plane_hit(ray,dir,e[1].y+height)
			if hit==null: continue
			if footprint(e[0],e[1],e[2]).has_point(Vector2(hit.x,hit.z)):
				highest=e[1].y+height
				v=Vector3(snappedf(hit.x,pitch),highest,snappedf(hit.z,pitch))
	elif anchor=="techo":
		v.y=1.71 if kind==25 else 2.894
	elif anchor=="pared":
		var wall=Plane(Vector3.BACK,-4.195).intersects_ray(ray,dir)
		if wall==null: return {}
		v=Vector3(snappedf(wall.x,pitch),clampf(snappedf(wall.y,.05),1.1,2.38),-4.195)
		turn=0.
	var reason=reason_for(kind,v,turn,placed)
	return {"pos":v,"turn":turn,"kind":kind,"error":reason}

static func reason_for(kind,v,turn,placed):
	var layer=ITEMS[kind][9]
	var area=footprint(kind,v,turn)
	if layer=="pared":
		if absf(v.x)+area.size.x*.5>4.1: return OUTSIDE
		for x in [-1.98,1.98]:
			if absf(v.x-x)<1.17+area.size.x*.5: return "Evita el marco y las cortinas"
		if absf(v.x)<.79 and v.y>1.5: return "Deja espacio para la balda y el reloj"
	else:
		if not AREA.encloses(area): return OUTSIDE
		if layer not in ["techo","textil"] and area.intersects(DOOR): return FIRE
	var supported=layer!="apoyo" or is_equal_approx(v.y,FLOOR)
	for e in placed:
		var other=ITEMS[e[0]]
		var rect=footprint(e[0],e[1],e[2])
		if not area.intersects(rect): continue
		if layer=="techo" or other[9]=="techo":
			if layer==other[9]: return OCCUPIED
			continue
		if layer=="pared" or other[9]=="pared":
			if layer==other[9] and absf(v.y-e[1].y)<.82: return OCCUPIED
			continue
		if layer=="textil" or other[9]=="textil":
			if layer==other[9]: return OCCUPIED
			continue
		if layer=="apoyo" and other[7]>0. and is_equal_approx(v.y,e[1].y+other[7]):
			if not rect.encloses(area): return HIGH
			supported=true
			continue
		if not is_equal_approx(v.y,e[1].y) and layer=="apoyo" and other[9]=="apoyo":
			continue
		return OCCUPIED
	return "" if supported else HIGH
