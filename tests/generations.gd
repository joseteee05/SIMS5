extends SceneTree

const Life=preload("res://code/life.gd")
const Family=Life.Family
const Age=Life.Age
const Actor=preload("res://code/actor.gd")
const Archive=preload("res://code/archive.gd")
const Surface=preload("res://code/grounding.gd")

func _initialize(): run.call_deferred()

func birthdays():
	var l=Life.new()
	l.start()
	l.s.autonomy=false
	var changes=[]
	l.clothes_changed.connect(func(id): changes.append(id))
	var p=l.player()
	p.birthday=1
	for boundary in [[12,Age.CHILD,Age.TEEN],[17,Age.TEEN,Age.YOUNG],[34,Age.YOUNG,Age.ADULT],[66,Age.ADULT,Age.ELDER]]:
		p.age=boundary[0]
		if p.age==66: p.job=3
		assert(Age.stage(p)==boundary[1])
		l.s.time=1439
		changes.clear()
		l.tick()
		assert(Age.stage(p)==boundary[2] and p.age==boundary[0]+1)
		assert(changes.count(p.id)==1)
	assert(p.job==-1 and p.diary.front().contains("Jubilación"))
	l.s.aging=false
	l.s.time=1439
	changes.clear()
	l.tick()
	assert(p.age==67 and not changes)
	print("BIRTHDAYS_OK RETIREMENT_OK AGING_TOGGLE_OK")

func lineage():
	var l=Life.new()
	l.start()
	var seen=[]
	for p in l.s.people:
		if p.world!=0: continue
		assert(not Family.overlaps(seen,p.pos))
		seen.append(p.pos)
	var family=l.s.homes[6].members
	var elder=l.s.people[family[0]]
	var mother=l.s.people[family[1]]
	var sister=l.s.people[family[2]]
	var child=l.s.people[family[3]]
	var father=l.s.people[mother.partner]
	assert(Family.children(l,elder.id)==[mother.id])
	assert(Family.children(l,mother.id)==[sister.id,child.id])
	assert(Family.relatives(l,child).size()==3)
	assert(Family.related(l,sister,child) and Family.related(l,elder,child))
	assert(not Family.related(l,mother,father) and l.romance(mother,father))
	assert(not l.romance(elder,child))
	for p in [sister,child]:
		assert(p.skin in [mother.skin,father.skin] and p.iris in [mother.iris,father.iris])
		for key in Family.FEATURES+["height","width","freckles"]:
			assert(p[key]>=minf(mother[key],father[key]) and p[key]<=maxf(mother[key],father[key]))
	var grown=child.duplicate(true)
	grown.age=24
	grown.family=77
	assert(not l.romance(grown,elder) and not l.romance(grown,father))
	assert(not Family.can_tell(l,child,elder))
	l.switch_to(elder.id)
	l.s.autonomy=false
	assert(Family.tell_story(l,child.id))
	assert(not Family.tell_story(l,child.id))
	var before=elder.links[child.id]
	for i in 6: l.tick()
	assert(Archive.save(81,l.s,"Relato"))
	l.s=Archive.load_slot(81).state
	Archive.remove(81)
	for i in 10: l.tick()
	elder=l.player()
	child=l.s.people[family[3]]
	assert(elder.tasks.is_empty() and child.tasks.is_empty())
	assert(elder.links[child.id]==before+8 and child.links[elder.id]==before+8)
	assert(child.diary.front().contains("primera casa") and elder.diary.front().contains("Lara García"))
	assert(Family.tell_story(l,child.id))
	child.tasks.clear()
	l.tick()
	assert(not elder.tasks and elder.stories==1)
	assert(not Family.tell_story(l,100002))
	print("FAMILY_TREE_OK STORY_SAVE_OK INHERITANCE_OK")

func walking():
	var l=Life.new()
	l.start()
	l.s.autonomy=false
	var p=l.player()
	p.pos=Vector3(0,.14,-3.5)
	var route=PackedVector3Array([Vector3(.32,.14,-3.5),Vector3(.32,.14,-3.18),Vector3(2,.14,-3.18)])
	l.queue(p,"Caminar")
	var t=p.tasks.front()
	t.path=route
	var half=l.walk_preview(p,t,.5)
	assert(half.is_equal_approx(Vector3(.32,.14,-3.34)))
	assert(t.path==route and p.pos.is_equal_approx(Vector3(0,.14,-3.5)))
	var end=l.walk_preview(p,t,1.)
	l.tick()
	assert(p.pos.is_equal_approx(end) and t.path.size()==1)
	assert(is_equal_approx(Surface.surface(Vector3(0,.14,-3.5),false),.1415))
	assert(is_equal_approx(Surface.surface(Vector3(3,.14,-3.5),false),.09))
	assert(is_equal_approx(Surface.surface(Vector3(3,.14,0),false),.021))
	var tested=0
	for model in 4:
		for age in [8,15,26,43,71]:
			var data=p.duplicate(true)
			data.age=age
			data.style=model
			data.gait=tested%3
			data.shoe=tested%6
			var a=Actor.new()
			root.add_child(a)
			a.dress(data)
			assert(a.rig.get_bone_pose_scale(a.rig.find_bone("head")).x>=1.)
			assert(is_equal_approx(a.complexion.get_shader_parameter("maturity"),Age.age_lines(age)))
			var cycle=a.stride_cycle
			a.pace=1.
			cycle.steps=0.
			var anchor=Vector3.ZERO
			for i in 41:
				var step=cycle.step_length/20.
				a.position.z+=step
				a.animate(.02,true,"Caminar",{},0,-1.,step)
				var ankle=a.Posture.joint(a,"foot_l")
				var knee=a.Posture.joint(a,"calf_l")
				var left=a.to_global(ankle)
				assert(ankle.is_finite() and knee.is_finite() and knee.y>ankle.y)
				if i==1: anchor=left
				if i>1 and i<=17: assert(left.distance_to(anchor)<.012,str([model,age,i,anchor,left]))
				if i==29: assert(left.y>anchor.y+.046)
			a.animate(.03,true,"Caminar",{},0,-1.,0.)
			var paused=cycle.steps
			a.animate(0.,true,"Caminar",{},0,-1.,0.)
			assert(cycle.steps==paused)
			a.free()
			tested+=1
	print("STRIDE_SUPPORT_OK ",tested," CORNERS_OK")

func run():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated":
		quit(2)
		return
	birthdays()
	lineage()
	walking()
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	g.sim.start()
	g.sim.s.autonomy=false
	g.sim.switch_to(g.sim.s.greenvale_family)
	var p=g.sim.player()
	var q=g.sim.s.people[p.id+3]
	g.ui.family_tree(q.id)
	assert(g.ui.page=="Familia")
	var buttons=g.ui.overlay.find_children("*","Button",true,false)
	var stories=buttons.filter(func(b):return b.text=="Contar una historia")
	assert(stories.size()==1)
	stories[0].pressed.emit()
	assert(g.ui.page=="")
	var a=g.people[p.id]
	var child=g.people[q.id]
	var arm=a.hand_point("_l")
	for i in 32: g.advance_frame(.03333)
	assert(a.story_weight==1. and child.story_weight==1.)
	assert(a.attention.x>.15 and child.attention.x<-.15)
	assert(a.hand_point("_l").distance_to(arm)>.06)
	g.ui.cancel(0)
	assert(not p.tasks and not q.tasks)
	g.sim.queue(p,"Caminar",p.pos+Vector3(5,0,0),1)
	for i in 10: g.advance_frame(.03)
	var moved=a.position
	g.ui.set_speed(0)
	for i in 15: g.advance_frame(.04)
	assert(a.position==moved)
	g.ui.cancel(0)
	assert(not p.tasks and p.pos==moved)
	var car=g.city.cars[0][0]
	g.city.place_camera(car.position+Vector3(0,.95,2),car.position+Vector3(0,.95,-2),true)
	assert(not car.visible)
	g.city.place_camera(Vector3.ZERO,Vector3.ZERO,false)
	assert(car.visible)
	print("GENERATIONS_UI_OK GAZE_OK VEHICLE_CAMERA_OK")
	await g.close_game()
