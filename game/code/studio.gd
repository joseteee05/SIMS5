extends RefCounted
# Small local-space modelling vocabulary. Each batch becomes one MultiMesh per primitive.
static var shapes={}
static var prefabs={}
static var foliage={}
var batches={}
var origin=Transform3D.IDENTITY
var parent
var rng=RandomNumberGenerator.new()
const IVORY="fff5df"
const INK="253745"
const WOOD="ac6036"
func _init(p,seed_value=1):
	parent=p
	rng.seed=seed_value
func rnd(a,b):
	return rng.randf_range(a,b)
func choose(items):
	return items[rng.randi()%items.size()]
static func shape(k):
	if shapes.has(k): return shapes[k]
	var m
	if k in SURFACES:
		var recipe=SURFACES[k]
		m=BoxMesh.new()
		var surface=ShaderMaterial.new()
		surface.shader=preload("res://art/paving.gdshader") if k in ["asphalt","stone"] else preload("res://art/pbr.gdshader")
		surface.set_shader_parameter("diffuse",load("res://art/surfaces/"+recipe[0]+"_diff_1k.jpg"))
		surface.set_shader_parameter("normal_tex",load("res://art/surfaces/"+recipe[0]+"_nor_gl_1k.jpg"))
		surface.set_shader_parameter("span",recipe[1])
		surface.set_shader_parameter("reflectivity",recipe[2])
		m.material=surface
		shapes[k]=m
		return m
	match k:
		"box","stripe","lit","glass","tower","pane": m=BoxMesh.new()
		"orb","bush":
			m=SphereMesh.new()
			m.radial_segments=12 if k=="orb" else 8
			m.rings=7 if k=="orb" else 4
		_:
			m=CylinderMesh.new()
			m.height=1
			m.top_radius={"cone":0.0,"pot":0.66,"canopy":.022,"cap":0.08,"pipe":0.5,"taper":0.36,"disc":0.5}.get(k,0.5)
			m.radial_segments=32 if k=="disc" else 12
			m.rings=0
			if k=="canopy":
				m.cap_bottom=false
				m.cap_top=false
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.roughness=0.82
	if k=="canopy": mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	if k=="tower":
		var facade=ShaderMaterial.new()
		facade.shader=preload("res://art/facade.gdshader")
		facade.set_shader_parameter("city_map",preload("res://art/potsdamer_platz.hdr"))
		m.material=facade
		shapes[k]=m
		return m
	if k=="pane":
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color=Color(.73,.89,.98,.12)
		mat.roughness=.07
		mat.metallic=.18
		mat.cull_mode=BaseMaterial3D.CULL_BACK
	if k=="glass":
		var glass=ShaderMaterial.new()
		glass.shader=preload("res://art/window.gdshader")
		glass.set_shader_parameter("exterior",preload("res://art/greenwich_park_02.hdr"))
		m.material=glass
		shapes[k]=m
		return m
	if k=="lit":
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material=mat
	shapes[k]=m
	return m
func put(k,p,s,c,r=Vector3.ZERO):
	if not batches.has(k): batches[k]=[]
	batches[k].append([origin*Transform3D(Basis.from_euler(r).scaled_local(s),p),Color(c).srgb_to_linear()])
func b(x,y,z,w,h,d,c,rot=Vector3.ZERO):
	put("box",Vector3(x,y,z),Vector3(w,h,d),c,rot)
func o(x,y,z,w,h,d,c):
	put("orb",Vector3(x,y,z),Vector3(w,h,d),c)
func pole(x,y,z,w,h,c,k="pipe"):
	put(k,Vector3(x,y,z),Vector3(w,h,w),c)
func flush():
	for k in batches:
		var inst=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.mesh=shape(k)
		mm.instance_count=batches[k].size()
		for j in mm.instance_count:
			mm.set_instance_transform(j,batches[k][j][0])
			mm.set_instance_color(j,batches[k][j][1])
		inst.multimesh=mm
		if k in ["asphalt","stone","grass","snow","sand","stripe"]: inst.layers=2
		if k=="pane": inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(inst)
	batches.clear()
func signboard(title,p,width):
	var s=Label3D.new()
	s.text=title.to_upper()
	s.font=preload("res://art/OutfitSemi.ttf")
	s.font_size=80
	s.outline_size=0
	s.pixel_size=minf(0.005,width/(title.length()*56.0))
	s.modulate=Color(IVORY)
	s.transform=origin*Transform3D(Basis.IDENTITY,p)
	parent.add_child(s)
const SURFACES={
	"sand":["sand_01",5.5,0.9],"snow":["snow_02",7.5,0.84],
	"rug":["fabric_pattern_05",1.17,0.93],"linen":["rough_linen",1.57,0.94],
	"marble":["marble_tiles",1.64,0.51],"parquet":["herringbone_parquet",2.5,0.72],
	"brick":["red_bricks_04",2.32,0.86],"plaster":["white_stucco",2.95,0.91],
	"stone":["concrete_pavement_02",2.78,0.78],"asphalt":["asphalt_02",3.9,0.84],
	"slate":["roof_slates_02",2.87,0.72],"tile":["clay_roof_tiles_02",2.42,0.83],
	"oak":["wood_table",1.77,0.55],"grass":["leafy_grass",2.98,0.85]}
func prop(asset,p,turn=0.0,sz=1.0,reach=58):
	if not asset in prefabs: prefabs[asset]=load("res://art/props/"+asset+".glb")
	var item=prefabs[asset].instantiate()
	item.transform=origin*Transform3D(Basis(Vector3.UP,turn).scaled(Vector3.ONE*sz),p)
	for m in item.find_children("*","MeshInstance3D",true,false):
		m.visibility_range_end=reach
		m.visibility_range_end_margin=3.0
		m.lod_bias=0.5
		if asset in ["tree_small_02","island_tree_01"]:
			for n in m.mesh.get_surface_count():
				var leaf=m.mesh.surface_get_material(n)
				if not leaf or not leaf.resource_name.ends_with("_leaves"): continue
				if not foliage.has(asset):
					var wind=ShaderMaterial.new()
					wind.shader=preload("res://art/leaves.gdshader")
					wind.set_shader_parameter("leaf",leaf.albedo_texture)
					wind.set_shader_parameter("detail",leaf.normal_texture)
					wind.set_shader_parameter("rough",leaf.roughness_texture)
					foliage[asset]=wind
				m.set_surface_override_material(n,foliage[asset])
	if asset in ["tree_small_02","island_tree_01"]: item.set_meta("canopy",true)
	parent.add_child(item)
	return item
func flowers(x,y,z,span,shade):
	for i in 2:
		prop("periwinkle_plant",Vector3(x,y-0.1,z-0.071*i),PI*i,span/1.49,23)
	prop("flower_gazania",Vector3(x,y-0.085,z),PI,span/1.82,21)
	if not shapes.has("petals"):
		var mat=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mat.roughness=.76
		shapes["petals"]=mat
	var bed=preload("flower_bed.gd").new()
	var color=Color(shade).srgb_to_linear()
	for j in 16:
		var px=rnd(-0.49,0.49)*span
		var pz=rnd(-0.13,0.13)
		var py=rnd(.08,.25)
		var leaf=Color(choose(["324425","233712","51602b"])).srgb_to_linear()
		bed.plant(Vector3(px,py,pz),j,leaf,color,rng)
	bed.place(parent,origin.translated_local(Vector3(x,y,z)),shapes.petals)
func tree(x,z,h,_style=0):
	var angle=rnd(-PI,PI)
	prop("tree_small_02",Vector3(x,0.01,z),angle,h/4.5,74)
	if h<9: prop("tree_small_02",Vector3(x+0.05,0.01,z),angle+PI,h/4.96,34)
func bench(x,z):
	for j in 4:
		b(x,0.5,z+j*0.14,2.1,0.09,0.125,WOOD)
		if j<3: b(x,0.65+j*0.15,z-0.09,2.1,0.12,0.08,WOOD)
	for u in [-0.8,0.8]:
		b(x+u,0.5,z-0.12,0.08,1.05,0.09,INK)
		b(x+u,0.23,z+0.38,0.09,0.46,0.09,INK)
func umbrella(x,z,c):
	prop("outdoor_table_chair_set_01",Vector3(x,0.16,z),PI/2,1.12)
	pole(x,1.38,z,0.034,2.52,"43372a")
	# A hollow canopy leaves the spokes and the underside visible at street level.
	put("canopy",Vector3(x,2.38,z),Vector3(2.64,.49,2.64),c)
	pole(x,2.65,z,0.068,0.12,"685840")
	pole(x,2.29,z,.077,.14,"81533a")
	for j in 12:
		var a=j*PI/6
		put("pipe",Vector3(x+cos(a)*.67,2.354,z+sin(a)*.67),Vector3(.013,1.396,.013),"694634",Vector3(0,-a,1.218))
		put("pipe",Vector3(x+cos(a)*.345,2.302,z+sin(a)*.345),Vector3(.011,.70,.011),"936c4e",Vector3(0,-a,1.446))
		var b=a+PI/12.
		for height in [2.089,2.126]:
			batch_trim(x,z,b,height,"8a5240")
		put("box",Vector3(x+cos(b)*1.273,2.099,z+sin(b)*1.273),Vector3(.009,.086,.687),c,Vector3(0,-b,0))
	pole(x+0.19,1.012,z+0.14,0.086,0.098,"f3ebe4","pot")
	pole(x+0.19,1.065,z+0.14,0.087,0.005,"4c291e")
	pole(x+0.19,0.967,z+0.14,0.19,0.015,IVORY)

func batch_trim(x,z,angle,y,color):
	put("box",Vector3(x+cos(angle)*1.279,y,z+sin(angle)*1.279),Vector3(.008,.009,.687),color,Vector3(0,-angle,0))
