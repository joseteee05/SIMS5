extends RefCounted

# The formal skirt has one continuous front panel. Pelvis weights on the
# centre line used to pull the hem between the knees as the thighs rotated.
# Fit once in bind space. The waistband, blouse and underlying legs keep
# their original skinning, including when a maternity fit is applied later.
static func fit(piece):
	var skin=piece.skin
	var ids={}
	for i in skin.get_bind_count(): ids[skin.get_bind_name(i)]=i
	var left=ids[&"thigh_l"]
	var right=ids[&"thigh_r"]
	var hip=skin.get_bind_pose(left).affine_inverse().origin.y
	var source=piece.mesh
	var fitted=ArrayMesh.new()
	for i in source.get_surface_count():
		var a=source.surface_get_arrays(i)
		var material=source.surface_get_material(i)
		if material.resource_name=="cloth2":
			var points=a[Mesh.ARRAY_VERTEX]
			var bones=a[Mesh.ARRAY_BONES]
			var weights=a[Mesh.ARRAY_WEIGHTS]
			var normals=a[Mesh.ARRAY_NORMAL]
			for k in points.size():
				var p=points[k]
				if p.y>=hip: continue
				var amount=smoothstep(.0,.13,hip-p.y)
				var front=smoothstep(.015,.125,p.z)
				# Ease around the thighs and give the front a shallow central fold.
				var fullness=.015-.006*exp(-p.x*p.x/.0018)
				points[k]+=Vector3(.069*p.x,0.,front*fullness)*amount
				var normal=normals[k]
				var slope=6.*clampf((hip-p.y)/.13,0.,1.)*(1.-clampf((hip-p.y)/.13,0.,1.))/.13
				normal.y+=slope*(.069*p.x*normal.x+front*fullness*normal.z)
				normals[k]=normal.normalized()
				# Share the centre between the legs. Feather the transition back
				# into the original four influences at the hip.
				var share=smoothstep(-.076,.076,p.x)
				var influences={}
				for slot in 4:
					var index=4*k+slot
					var joint=bones[index]
					influences[joint]=influences.get(joint,0.)+weights[index]*(1.-amount)
				influences[left]=influences.get(left,0.)+amount*share
				influences[right]=influences.get(right,0.)+amount*(1.-share)
				var ranked=influences.keys()
				ranked.sort_custom(func(b,c): return influences[b]>influences[c])
				var sum=0.
				for slot in 4:
					var index=4*k+slot
					bones[index]=ranked[slot] if slot<ranked.size() else 0
					weights[index]=influences[ranked[slot]] if slot<ranked.size() else 0.
					sum+=weights[index]
				for slot in 4: weights[4*k+slot]/=sum
			a[Mesh.ARRAY_VERTEX]=points
			a[Mesh.ARRAY_NORMAL]=normals
			a[Mesh.ARRAY_WEIGHTS]=weights
			a[Mesh.ARRAY_BONES]=bones
		fitted.add_surface_from_arrays(source.surface_get_primitive_type(i),a)
		fitted.surface_set_material(i,material)
	return fitted
