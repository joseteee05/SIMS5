extends SceneTree
const Infant=preload("res://code/infant.gd")
const Life=preload("res://code/life.gd")

func _initialize(): run.call_deferred()

func run():
	var sim=Life.new()
	sim.start()
	sim.switch_to(sim.s.greenvale_family+1)
	sim.s.autonomy=false
	assert(sim.Nursery.request(sim,"Sol",true))
	var p=sim.s.people.back()
	var size=1.
	var growth=-1.
	for day in [0,3,28,56,84,112,140]:
		p.age=day/28
		p.days_old=day
		var child=Infant.new()
		root.add_child(child)
		child.dress(p)
		var crown=child.head.get_node("Crown")
		assert(crown.visible==(day>=28))
		assert(child.head.scale.x<size and child.growth>growth)
		assert(is_equal_approx(child.expression("Growth"),child.growth))
		assert(is_equal_approx(crown.get_blend_shape_value(crown.find_blend_shape_by_name("Growth")),child.growth))
		size=child.head.scale.x
		growth=child.growth
		var parts=[]
		for i in child.face.mesh.get_surface_count():
			parts.append(child.face.mesh.surface_get_material(i).resource_name)
			assert(child.face.get_surface_override_material(i))
		for key in ["eyes","cornea","face","lashes","brows"]: assert(key in parts)
		for key in Infant.Actor.FEATURES:
			assert(is_equal_approx(child.expression(key),.63*p[key]+(.21 if key=="Eyes" else 0.)))
		var before=child.face.scale
		child.pose(2.5,"",false)
		assert(child.expression("Blink")>.9)
		child.pose(.26,sim.Nursery.PLAY,false)
		assert(child.expression("Blink")<.01 and child.expression("Speech")>.1)
		child.pose(.1,"",true)
		assert(child.expression("Blink")>.93 and child.expression("Speech")==0.)
		assert(child.face.scale==before)
		var portrait=Infant.new()
		root.add_child(portrait)
		portrait.dress(p,true)
		assert(portrait.face.mesh==child.face.mesh)
		assert(portrait.head.transform.origin==child.head.transform.origin)
		assert(portrait.expression("Growth")==child.expression("Growth"))
		assert(portrait.expression("Blink")==0.)
		portrait.free()
		child.free()
	print("CHILD_FACE_OK 7 BLINK_OK GROWTH_OK PORTRAITS_OK")
	quit()
