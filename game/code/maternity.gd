extends RefCounted

# Fit the body and every layer in the same rest-space frame, keeping the
# original UVs, bone indices and weights. Never edit cached wardrobe meshes.
static func fit(source,style,trimester):
	var mesh=ArrayMesh.new()
	var center=.972 if style%2 else 1.058
	var amount=[0.,.019,.089,.161][trimester]
	for i in source.get_surface_count():
		var a=source.surface_get_arrays(i)
		var points=a[Mesh.ARRAY_VERTEX]
		var normals=a[Mesh.ARRAY_NORMAL]
		for k in points.size():
			var v=points[k]
			if v.z<.004 or absf(v.x)>.244 or absf(v.y-center)>.296: continue
			var x=v.x/.223
			var y=(v.y-center)/.254
			var radius=x*x+y*y
			if radius>=1.: continue
			var falloff=1.-radius
			var delta=amount*falloff*falloff*smoothstep(.004,.126,v.z)
			points[k]+=Vector3(v.x*1.1,-.078,1.)*delta
			var slope=4.*delta/falloff
			var n=normals[k]
			normals[k]=(n+Vector3(x/.223,y/.254,0.)*slope*n.z).normalized()
		a[Mesh.ARRAY_VERTEX]=points
		a[Mesh.ARRAY_NORMAL]=normals
		mesh.add_surface_from_arrays(source.surface_get_primitive_type(i),a)
		mesh.surface_set_material(i,source.surface_get_material(i))
	return mesh
