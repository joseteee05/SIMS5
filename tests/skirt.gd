extends SceneTree

const Life=preload("res://code/life.gd")
const Actor=preload("res://code/actor.gd")

# Sample the imported Godot meshes after skinning. The renderer is not
# needed for this test, so it runs on Windows CI as well as on Linux.
var smallest=INF
var max_deflection=0.
var sample_count=0
var poses=0
func _initialize(): run.call_deferred()

static func point(a,k,frames):
	var pos=a[Mesh.ARRAY_VERTEX][k]
	var result=Vector3.ZERO
	for j in 4:
		var b=a[Mesh.ARRAY_BONES][4*k+j]
		var w=a[Mesh.ARRAY_WEIGHTS][4*k+j]
		result+=w*(frames[b]*pos)
	return result

static func sample_faces(a):
	var indices=a[Mesh.ARRAY_INDEX]
	var points=a[Mesh.ARRAY_VERTEX]
	var sample=PackedInt32Array()
	for i in range(0,indices.size(),3):
		var v=points[indices[i]]
		if v.y>.737 or v.y<.46 or v.z<.04: continue
		for j in 3: sample.append(indices[i+j])
	return sample

static func surface(a,indices,frames):
	var cache={}
	var tri=PackedVector3Array()
	for i in indices:
		if i not in cache: cache[i]=point(a,i,frames)
		tri.append(cache[i])
	return tri

static func height_at(tri,origin,dir):
	var height=-INF
	for i in range(0,tri.size(),3):
		var hit=Geometry3D.ray_intersects_triangle(origin,dir,tri[i],tri[i+1],tri[i+2])
		if hit!=null: height=maxf(height,dir.dot(hit-origin))
	return height

func run():
	var sim=Life.new()
	sim.start()
	sim.switch_to(sim.s.greenvale_family+1)
	var who=sim.player().duplicate(true)
	var seat=sim.Use.locate(sim,who,6,[0,Vector3(2.3,.18,-.41),0.,false])
	var cached
	for style in [1,3]:
		for age in [9,16,41,71]:
			who.style=style
			who.age=age
			who.trimester=3 if age==41 and style==3 else 0
			var actor=Actor.new()
			root.add_child(actor)
			actor.dress(who)
			var piece=actor.rig.get_node("Suit2")
			if not cached: cached=piece.mesh
			if not who.trimester: assert(cached==piece.mesh)
			var skin=piece.skin
			var skirt=piece.mesh.surface_get_arrays(0)
			var body=piece.mesh.surface_get_arrays(1)
			var panel=sample_faces(skirt)
			var legs=sample_faces(body)
			var edge=[]
			for i in skirt[0].size():
				var v=skirt[0][i]
				if v.y<.524 and v.z>.116 and absf(v.x)<.09: edge.append(i)
				if v.y>=.8: continue
				var total=0.
				for j in 4: total+=skirt[Mesh.ARRAY_WEIGHTS][i*4+j]
				assert(absf(total-1.)<.001)
			assert(edge.size()==3)
			edge.sort_custom(func(b,c): return skirt[0][b].x<skirt[0][c].x)
			var bones=[]
			var thighs=[]
			for i in skin.get_bind_count():
				var name=skin.get_bind_name(i)
				bones.append(actor.rig.find_bone(name))
				if name in [&"thigh_l",&"thigh_r"]: thighs.append(i)
			assert(thighs.size()==2)
			for step in range(25):
				var t=1.-absf(12.-step)/12.
				actor.animate(.053,false,"Descansar",seat,20,t)
				var frames=[]
				for i in bones.size():
					frames.append(actor.rig.get_bone_global_pose(bones[i])*skin.get_bind_pose(i))
				var mid=point(skirt,edge[1],frames)
				var centre=(point(skirt,edge[0],frames)+point(skirt,edge[2],frames))*.5
				max_deflection=maxf(max_deflection,mid.distance_to(centre))
				var fabric=surface(skirt,panel,frames)
				var skin_surface=surface(body,legs,frames)
				for index in thighs:
					var x=signf(skin.get_bind_pose(index).affine_inverse().origin.x)
					var axis=frames[index].basis*Vector3.BACK
					for y in [.56,.601,.644]:
						var ray=frames[index]*Vector3(x*.109,y,.03)
						var outer=height_at(fabric,ray,axis)
						var inner=height_at(skin_surface,ray,axis)
						assert(is_finite(outer) and is_finite(inner),str([outer,inner,style,age,t,y]))
						smallest=minf(smallest,outer-inner)
						sample_count+=1
				poses+=1
			actor.free()
	print("SKIRT_FIT poses=",poses," samples=",sample_count," smallest=",smallest," deflection=",max_deflection)
	assert(smallest>.002 and max_deflection<.025)
	assert(sample_count==1200 and poses==200)
	print("HEM_OK THIGH_CLEARANCE_OK TRANSITIONS_OK")
	Actor.materials.clear()
	Actor.templates.clear()
	quit()
