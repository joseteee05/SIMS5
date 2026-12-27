extends RefCounted

const COLORS=["ab332f","28405f","d77626","315d51","d9b677","5c345a","246a87","7f2a42"]

# Two elliptical tubes of knitted fabric overlap at the shoulder and dip at the front.
static func knitted():
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	const AROUND=56
	const RIB=12
	for wrap in 2:
		var first=wrap*(AROUND+1)*(RIB+1)
		for i in AROUND+1:
			var a=TAU*i/AROUND
			var axis=Vector3(sin(a),0,cos(a))
			var front=maxf(0.,axis.z)
			var radius=.094-.011*wrap+.004*sin(a*3.+wrap)
			var point=axis*radius
			point.z+=.012+.011*axis.z
			point.y= -.041+.041*wrap-.039*front+(.014 if wrap else -.017)*axis.x
			for j in RIB+1:
				var b=TAU*j/RIB
				var n=axis*cos(b)+Vector3.UP*sin(b)
				var fold=.026+.0025*sin(a*5.+1.2*wrap)+.0015*sin(b*3.)
				surface.set_normal(n)
				surface.set_color(Color(.5+.5*sin(b),1,1))
				surface.set_uv(Vector2(float(i)/AROUND,float(j)/RIB))
				surface.add_vertex(point+n*fold)
				if i==AROUND or j==RIB: continue
				var k=first+i*(RIB+1)+j
				for idx in [k,k+1,k+RIB+1,k+RIB+1,k+1,k+RIB+2]: surface.add_index(idx)
	return surface.commit()

static func put_on(rig,person,cache):
	var bone=rig.find_bone("spine_03")
	var neck=rig.find_bone("neck_01")
	if not cache.has("scarf"): cache.scarf=knitted()
	var anchor=BoneAttachment3D.new()
	anchor.name="Scarf"
	rig.add_child(anchor)
	anchor.bone_idx=bone
	var wool=MeshInstance3D.new()
	anchor.add_child(wool)
	wool.mesh=cache.scarf
	wool.position=rig.get_bone_global_rest(bone).affine_inverse()*rig.get_bone_global_rest(neck).origin
	if person.style%2==0: wool.scale=Vector3(1.11,1.08,1.11)
	wool.visibility_range_end=24.
	var key="wool"+str(person.shirt)
	if not cache.has(key):
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://art/scarf.gdshader")
		mat.set_shader_parameter("wool",Color(COLORS[person.shirt]))
		cache[key]=mat
	wool.material_override=cache[key]
