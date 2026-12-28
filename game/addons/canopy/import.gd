@tool
extends EditorScenePostImport

# Group each leaf by connectivity, including vertices split at texture seams.
# The built-in simplifier can remove almost every leaf from a distant tree.
static func root_of(parents,i):
	while parents[i]!=i:
		parents[i]=parents[parents[i]]
		i=parents[i]
	return i

static func components(vertices,indices):
	var joined={}
	var parents=PackedInt32Array()
	for i in vertices.size():
		var p=vertices[i]
		if not joined.has(p): joined[p]=i
		parents.append(joined[p])
	for f in range(0,indices.size(),3):
		var a=root_of(parents,indices[f])
		var b=root_of(parents,indices[f+1])
		var c=root_of(parents,indices[f+2])
		parents[b]=a
		parents[c]=a
	var groups={}
	for f in range(0,indices.size(),3):
		var a=vertices[indices[f]]
		var b=vertices[indices[f+1]]
		var c=vertices[indices[f+2]]
		var area=(b-a).cross(c-a).length()
		if area<.0000001: continue
		var id=root_of(parents,indices[f])
		if not groups.has(id): groups[id]=[0.,Vector3.ZERO,[]]
		var item=groups[id]
		item[0]+=area
		item[1]+=(a+b+c)*(area/3.)
		item[2].append(f)
	for item in groups.values(): item[1]/=item[0]
	return groups.values()

# Pick the largest intact leaf in each cell. Enlarge it around its own centre
# to retain the canopy's projected area without filling the gaps between branches.
static func level(arrays,leaves,spacing):
	var cells={}
	for leaf in leaves:
		var key=Vector3i((leaf[1]/spacing).floor())
		if not cells.has(key): cells[key]=[leaf,0.]
		var cell=cells[key]
		if leaf[0]>cell[0][0]: cell[0]=leaf
		cell[1]+=leaf[0]
	var indices=arrays[Mesh.ARRAY_INDEX]
	var vertices=arrays[Mesh.ARRAY_VERTEX]
	var normals=arrays[Mesh.ARRAY_NORMAL]
	var uv=arrays[Mesh.ARRAY_TEX_UV]
	var tangents=arrays[Mesh.ARRAY_TANGENT]
	var result=PackedInt32Array()
	for cell in cells.values():
		var seed=cell[0]
		var centre=seed[1]
		var scale_factor=clampf(sqrt(cell[1]/seed[0]),1.,3.7)
		var mapped={}
		for f in seed[2]:
			for j in 3:
				var src=indices[f+j]
				if not mapped.has(src):
					mapped[src]=vertices.size()
					vertices.append(centre+(vertices[src]-centre)*scale_factor)
					normals.append(normals[src])
					uv.append(uv[src])
					if tangents!=null:
						for k in 4: tangents.append(tangents[src*4+k])
				result.append(mapped[src])
	return result

static func replace_canopy(source):
	var mesh=ArrayMesh.new()
	mesh.resource_name=source.resource_name
	for i in source.get_surface_count():
		var material=source.surface_get_material(i)
		var arrays=source.surface_get_arrays(i)
		var lods={}
		if material and material.resource_name.ends_with("_leaves"):
			var leaves=components(arrays[Mesh.ARRAY_VERTEX],arrays[Mesh.ARRAY_INDEX])
			lods[.021]=level(arrays,leaves,.145)
			lods[.054]=level(arrays,leaves,.245)
			print("CANOPY ",material.resource_name," ",arrays[Mesh.ARRAY_INDEX].size()/3," ",lods[.021].size()/3," ",lods[.054].size()/3)
		else:
			var surface=RenderingServer.mesh_get_surface(source.get_rid(),i)
			for lod in surface.get("lods",[]):
				if surface.vertex_count>65535:
					lods[lod.edge_length]=lod.index_data.to_int32_array()
				else:
					var short=PackedInt32Array()
					for offset in range(0,lod.index_data.size(),2):
						short.append(lod.index_data.decode_u16(offset))
					lods[lod.edge_length]=short
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],lods)
		mesh.surface_set_material(i,material)
		mesh.surface_set_name(i,source.surface_get_name(i))
	return mesh

func _post_import(scene):
	var nodes=scene.find_children("*","MeshInstance3D",true,false)
	if scene is MeshInstance3D: nodes.append(scene)
	for item in nodes: item.mesh=replace_canopy(item.mesh)
	return scene
