extends SceneTree

const Studio=preload("res://code/studio.gd")

func _initialize(): run.call_deferred()

func check_tree(asset):
	var model=load("res://art/props/"+asset+".glb").instantiate()
	var mesh=model.find_children("*","MeshInstance3D",true,false)[0].mesh
	var found=false
	for i in mesh.get_surface_count():
		var surface=RenderingServer.mesh_get_surface(mesh.get_rid(),i)
		var material=mesh.surface_get_material(i)
		if not material.resource_name.ends_with("_leaves"):
			assert(not surface.get("lods",[]).is_empty())
			continue
		found=true
		var bytes=4 if surface.vertex_count>65535 else 2
		var counts=[surface.index_count/3]
		var threshold=0.
		for lod in surface.lods:
			assert(lod.edge_length>threshold)
			threshold=lod.edge_length
			var indices=lod.index_data
			assert(indices.size()%(3*bytes)==0)
			for offset in range(0,indices.size(),bytes):
				var index=indices.decode_u16(offset) if bytes==2 else indices.decode_u32(offset)
				assert(index<surface.vertex_count)
			counts.append(indices.size()/(3*bytes))
		assert(counts.size()==3 and counts[0]>counts[1]*3 and counts[1]>counts[2] and counts[2]>1000)
		print("CANOPY ",asset," ",counts)
	model.free()
	assert(found)

func run():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated":
		quit(2)
		return
	for asset in ["tree_small_02","island_tree_01"]: check_tree(asset)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	g.sim.start(2)
	g.sim.s.time=1298
	g.reload_world()
	g.screen("")
	g.preferences.change_quality(2,g)
	assert(root.use_occlusion_culling and not g.city.water)
	assert(not g.sun.shadow_enabled)
	g.weather_view(.12)
	assert(g.atmosphere.reflecting and g.atmosphere.mirror.use_occlusion_culling)
	assert(g.atmosphere.mirror.mesh_lod_threshold>root.mesh_lod_threshold)
	assert(g.atmosphere.mirror.size==Vector2i(Vector2(root.size)*minf(.5,880./root.size.x)).max(Vector2i(16,16)))
	var beds=0
	for item in g.city.find_children("*","MeshInstance3D",true,false):
		if item.material_override!=Studio.shapes.petals: continue
		beds+=1
		assert(item.mesh.get_faces().size()==336*3)
		assert(item.layers==2 and item.visibility_range_end==23.)
		assert(item.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	assert(beds>=40)
	var lot=g.sim.household().lot
	var blocker=g.city.shells[lot].get_node("Walls")
	assert(blocker.is_visible_in_tree() and blocker.occluder is BoxOccluder3D)
	g.inside(lot)
	assert(not blocker.is_visible_in_tree())
	g.outside()
	assert(blocker.is_visible_in_tree())
	g.sim.s.time=720
	g.update_sky(true)
	assert(g.sun.shadow_enabled)
	g.preferences.change_quality(0,g)
	assert(not g.sun.shadow_enabled and root.mesh_lod_threshold>1.)
	print("SCENERY_OK beds=",beds)
	await g.close_game()
