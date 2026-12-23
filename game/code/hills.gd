extends MeshInstance3D
# Exterior de las calles. La malla arranca por debajo de las aceras y cae al mar.
const WIDTH=126
const SIZE=4.
static var surfaces={}
static func elevation(noise,x,z,coast,maximum):
	var edge=maxf(absf(x)-48.,absf(z)-39.)
	var base=smoothstep(1.,25.,edge)
	var peaks=smoothstep(9.,160.,edge)
	var h=noise.get_noise_2d(x,z)
	var ridge=noise.get_noise_2d(.39*x+20,.39*z+113)
	var level=base*(6.4+4.8*h)+peaks*maximum*(.41+.38*h+.6*ridge)
	if coast: level*=1.-smoothstep(20.,40.,z)
	return level-1.42
static func build(city):
	var coast=city in [1,5]
	var maximum=[65.,54.,44.,60.,117.,51.][city]
	var noise=FastNoiseLite.new()
	noise.seed=1689+city*72
	noise.frequency=.021
	noise.fractal_octaves=5
	var grid=PackedVector3Array()
	var faces=PackedInt32Array()
	for i in WIDTH:
		var x=(i-WIDTH*.5)*SIZE
		for j in WIDTH:
			var z=(j-WIDTH*.5)*SIZE
			grid.append(Vector3(x,elevation(noise,x,z,coast,maximum),z))
			if i==0 or j==0 or (coast and z>48.): continue
			var n=grid.size()-1
			faces.append_array(PackedInt32Array([n-WIDTH-1,n-1,n,n,n-WIDTH,n-WIDTH-1]))
	var normals=PackedVector3Array()
	normals.resize(grid.size())
	for i in range(0,faces.size(),3):
		var a=faces[i]
		var b=faces[i+1]
		var c=faces[i+2]
		var normal=(grid[c]-grid[a]).cross(grid[b]-grid[a])
		for j in [a,b,c]: normals[j]+=normal
	for i in grid.size():
		normals[i]=normals[i].normalized() if normals[i].length_squared()>.01 else Vector3.UP
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=grid
	arrays[Mesh.ARRAY_INDEX]=faces
	arrays[Mesh.ARRAY_NORMAL]=normals
	var geometry=ArrayMesh.new()
	geometry.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return geometry
func init(city,season):
	if not city in surfaces: surfaces[city]=build(city)
	mesh=surfaces[city]
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var soil=ShaderMaterial.new()
	soil.shader=preload("res://art/foothills.gdshader")
	soil.set_shader_parameter("wild",preload("res://art/surfaces/leafy_grass_diff_1k.jpg"))
	soil.set_shader_parameter("rock",preload("res://art/surfaces/concrete_pavement_02_diff_1k.jpg"))
	if city not in [1,5]:
		soil.set_shader_parameter("forest",Color(["285726","2b5325","79522c","214047"][season]))
		soil.set_shader_parameter("field",Color(["99ba54","b0a254","df8f3f","aec5c1"][season]))
		soil.set_shader_parameter("snow_line",1.3 if season==3 else (25. if city==4 else 100.))
	material_override=soil
