extends RefCounted
# Small local-space modelling vocabulary. Each batch becomes one MultiMesh per primitive.
static var shapes={}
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
	match k:
		"box","lit","glass": m=BoxMesh.new()
		"orb","bush":
			m=SphereMesh.new()
			m.radial_segments=12 if k=="orb" else 8
			m.rings=7 if k=="orb" else 4
		_:
			m=CylinderMesh.new()
			m.height=1
			m.top_radius={"cone":0.0,"pot":0.66,"cap":0.08,"pipe":0.5,"taper":0.36,"disc":0.5}.get(k,0.5)
			m.radial_segments=32 if k=="disc" else 12
			m.rings=0
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.roughness=0.82
	if k=="glass":
		mat.metallic=0.40
		mat.roughness=0.18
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
func flowers(x,y,z,span,shade):
	for j in 9:
		var px=x+rnd(-0.49,0.49)*span
		var pz=z+rnd(-0.26,0.26)
		o(px,y,pz,0.48,rnd(0.34,0.63),0.46,choose(["39875a","62af59","96c442"]))
		for a in 2:
			o(px+rnd(-0.13,0.13),y+rnd(0.19,0.35),pz+rnd(-0.12,0.12),0.14,0.14,0.14,shade if j%3 else "fff4d5")
func tree(x,z,h,style=0):
	pole(x,h*0.29,z,h*0.063,h*0.58,"815542","taper")
	if style==2:
		for j in 4:
			pole(x,h*(0.39+j*0.135),z,h*(0.64-j*0.095),h*0.47,["236456","26805e","3c9964","63aa62"][j],"cone")
		return
	if style==3:
		for j in 11:
			var a=j*TAU/11
			var az=rnd(-0.5,0.25)
			put("orb",Vector3(x+cos(a)*1.06,h*0.58+az,z+sin(a)*1.06),Vector3(2.95,0.24,0.76),choose(["398f56","61ad45","94c64c"]),Vector3(0,-a,az))
		return
	var tones=[["398c55","66ad50","9acd51","b9d951"],["d56887","e887a6","ffb5c3","ffd1c2"],["c45739","e87935","f5aa42","ffd260"]][clampi(style,0,2) if style!=4 else 2]
	for j in 4:
		var a=j*1.57
		put("taper",Vector3(x+cos(a)*h*0.086,h*0.42,z+sin(a)*h*0.086),Vector3(0.15,h*0.29,0.15),"80503b",Vector3(0,-a,-0.75))
	for j in 16:
		var a=j*2.4
		var rad=sin(j/15.0*PI)*h*0.21
		var size=h*rnd(0.30,0.44)
		put("bush",Vector3(x+cos(a)*rad,h*(0.49+j*0.025),z+sin(a)*rad),Vector3(size,size*0.94,size),tones[j/4],Vector3(0,a,0))
func bench(x,z):
	for j in 4:
		b(x,0.5,z+j*0.14,2.1,0.09,0.125,WOOD)
		if j<3: b(x,0.65+j*0.15,z-0.09,2.1,0.12,0.08,WOOD)
	for u in [-0.8,0.8]:
		b(x+u,0.5,z-0.12,0.08,1.05,0.09,INK)
		b(x+u,0.23,z+0.38,0.09,0.46,0.09,INK)
func umbrella(x,z,c):
	pole(x,1.23,z,0.06,2.46,WOOD)
	pole(x,2.36,z,3.2,0.65,c,"cap")
	pole(x,2.02,z,3.19,0.1,IVORY)
	o(x,2.72,z,0.13,0.13,0.13,WOOD)
	pole(x,0.45,z,0.1,0.9,INK)
	pole(x,0.89,z,1.26,0.07,IVORY,"disc")
	for d in [-1,1]:
		b(x+d*0.98,0.46,z,0.53,0.1,0.52,WOOD)
		b(x+d*1.2,0.74,z,0.09,0.56,0.52,c)
		for a in [-0.17,0.17]:
			b(x+d*0.98,0.23,z+a,0.34,0.46,0.06,INK)
