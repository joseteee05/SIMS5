extends SceneTree
const Life=preload("res://code/life.gd")
const Actor=preload("res://code/actor.gd")
const W=Actor.Wardrobe
const Archive=preload("res://code/archive.gd")

func _init(): run.call_deferred()

func run():
	var sim=Life.new()
	sim.start()
	var p=sim.player()
	assert(not p.has("cut"))
	W.prepare(p)
	assert(p.cut==1 and p.suit==0 and p.shoe==0 and p.iris==1)
	p.freckles=.85
	p.gait=2
	W.wear(p,1)
	assert(p.suit==2 and p.shoe==3)
	p.shirt=2
	W.wear(p,0)
	assert(p.suit==0 and p.shoe==0 and p.shirt==0)
	W.wear(p,1)
	assert(p.suit==2 and p.shirt==2 and p.gait==2)
	W.save_look(p)
	assert(Archive.save(93,sim.s,"Vestuario"))
	var restored=Archive.load_slot(93).state.people[0]
	for k in W.KEYS: assert(restored[k]==p[k])
	Archive.remove(93)
	print("LOOKS_SAVE_OK")
	for style in Actor.MODELS.size():
		var a=Actor.new()
		root.add_child(a)
		var d=p.duplicate(true)
		d.style=style
		d.suit=W.SUITS[style%2].size()-1
		d.cut=5
		d.shoe=4
		a.dress(d)
		var braid=a.rig.get_node("Cut5")
		var locks=braid.mesh.surface_get_arrays(0)
		var weights=locks[Mesh.ARRAY_WEIGHTS]
		var draped=0
		for j in locks[0].size():
			if weights[j*4+1]<.7: continue
			assert(braid.skin.get_bind_name(locks[Mesh.ARRAY_BONES][j*4+1])=="spine_03")
			assert(absf(weights[j*4]+weights[j*4+1]-1.)<.001)
			draped+=1
		assert(draped>30)
		var parts=a.rig.find_children("*","MeshInstance3D",true,false)
		assert(parts.size()==4 and a.rig.get_bone_count()==53)
		assert(a.rig.has_node("Cut5") and a.rig.has_node("Foot4") and a.rig.has_node("Suit"+str(d.suit)))
		for piece in parts:
			assert(piece.skin==a.face.skin and piece.get_node(piece.skeleton)==a.rig)
		assert(a.complexion.get_shader_parameter("freckles")>.8)
		a.set_freckles(0.)
		assert(a.complexion.get_shader_parameter("freckles")==0.)
		a.free()
	var local=sim.s.people[1]
	var winter=W.for_season(local,0,3)
	assert(winter.suit==4 and winter.shoe==2 and winter.occasion==7)
	assert(not local.has("occasion") and is_same(W.for_season(local,1,3),local))
	assert(is_same(W.for_season(local,0,2),local) and is_same(W.for_season(p,1,3),p))
	for style in Actor.MODELS.size():
		var a=Actor.new()
		root.add_child(a)
		var d=p.duplicate(true)
		d.style=style
		W.wear(d,7)
		assert(d.suit==4 and d.shoe==2)
		a.dress(d)
		var anchor=a.rig.get_node("Scarf")
		assert(anchor.bone_idx==a.rig.find_bone("spine_03"))
		assert(anchor.get_child(0).mesh.get_surface_count()==1)
		assert(a.rig.has_node("Suit4") and a.rig.has_node("Foot2"))
		a.free()
	print("SCARF_OK COAT_FIT_OK")
	for sex in [0,1]:
		var pieces=Actor.templates["closet_female" if sex else "closet_male"]
		var shapes={}
		for prefix in ["Cut","Suit","Foot"]:
			shapes.clear()
			var count={"Cut":W.CUTS.size(),"Suit":W.SUITS[sex].size(),"Foot":W.SHOES.size()}[prefix]
			for i in count:
				var mesh=pieces[prefix+str(i)]
				var surface=mesh.get_surface_count()-1 if prefix=="Cut" else 0
				assert(mesh.surface_get_material(surface).albedo_texture)
				var arrays=mesh.surface_get_arrays(surface)
				var coords=arrays[Mesh.ARRAY_VERTEX]
				assert(coords.size()>500)
				for v in coords: assert(v.is_finite())
				shapes[hash(coords)]=true
				if prefix=="Suit": assert(mesh.get_surface_count()==2)
			assert(shapes.size()==(3 if prefix=="Foot" else count),str([prefix,sex,shapes.size()]))
	print("WARDROBE_MESH_OK 12 SUITS 10 CUTS 3 SHOE_SHAPES")
	Actor.materials.clear()
	Actor.templates.clear()
	quit()
