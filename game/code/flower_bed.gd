extends RefCounted

# Local geometry lets the frustum, distance and building tests cull a whole bed.
var surface=SurfaceTool.new()
var next_index=0

func _init():
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)

func point(p,color):
	surface.set_color(color)
	surface.add_vertex(p)

func blade(base,axis,side,bend,color):
	var halfway=base+axis*.58
	point(base,color.darkened(.44))
	point(halfway-side,color)
	point(halfway+bend,color.lightened(.055))
	point(halfway+side,color)
	point(base+axis,color.lerp(Color.WHITE,.095))
	for i in [0,1,2,0,2,3,1,4,2,2,4,3]: surface.add_index(next_index+i)
	next_index+=5

func plant(at,index,leaf,dye,rng):
	var up=Vector3.UP
	var angle=index*2.4
	var across=Vector3(sin(angle),0,cos(angle))
	var width=across.cross(up)
	blade(at-up*.06,across*.065+up*.116,width*.024,up*.016,leaf)
	if index%2==0: return
	blade(at-up*.11,up*.11,width*.003,across*.001,leaf)
	var facing=(Vector3(0,.68,1.)+across*.62).normalized()
	var right=facing.cross(up).normalized()
	var vertical=right.cross(facing)
	for j in 6:
		var phase=j*TAU/6.+angle
		var ray=right*cos(phase)+vertical*sin(phase)
		var length=rng.randf_range(.032,.048)
		var size=rng.randf_range(.014,.019)
		var tip=rng.randf_range(-.005,.014)
		var pigment=dye.lerp(Color(["ab1e24","f03739","e86f62","b72429"][rng.randi_range(0,3)]).srgb_to_linear(),.35)
		blade(at,ray*length+facing*tip,facing.cross(ray)*size,-facing*.004,pigment)
		var gold=Color("f7af30").srgb_to_linear()
		point(at+facing*.009,gold.lightened(.16))
		point(at+ray*.012+facing*.004,gold.darkened(.2))
		point(at+(right*cos(phase+TAU/6.)+vertical*sin(phase+TAU/6.))*.012+facing*.004,gold)
		for i in 3: surface.add_index(next_index+i)
		next_index+=3

func place(parent,pose,material):
	var item=MeshInstance3D.new()
	item.name="Petals"
	surface.generate_normals()
	item.mesh=surface.commit()
	item.material_override=material
	item.transform=pose
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	item.layers=2
	item.visibility_range_end=23.
	item.visibility_range_end_margin=1.
	parent.add_child(item)
