extends SceneTree
const Life=preload("res://code/life.gd")
const N=Life.Nursery
const Birth=N.Birth
const Save=preload("res://code/archive.gd")
const Controls=preload("res://code/word_photos.gd")
const Photos=preload("res://code/birth_photos.gd")
const SLOT=91

func _initialize(): run.call_deferred()

static func reload_slot(l):
	assert(Save.save(SLOT,l.s,"La espera"))
	var copy=Save.load_slot(SLOT)
	assert(copy and not copy.recovered)
	l.s=copy.state
	Save.remove(SLOT)

static func start(l):
	l.start()
	l.switch_to(l.s.greenvale_family+1)
	l.s.autonomy=false
	assert(N.request(l,"Sol",false))
	var plan=l.s.expected[l.household().id]
	l.s.time=plan.due-N.DAY-1
	l.tick()
	assert(l.player().trimester==3)
	l.s.time=plan.due-Birth.WINDOW-1
	return plan

static func finish(l,p):
	for i in 270:
		l.tick()
		if not p.tasks: return
	assert(false,"Acción sin terminar")

func travel():
	var l=Life.new()
	var plan=start(l)
	var p=l.player()
	assert(Birth.toggle(l) and plan.return_home and not p.tasks)
	l.switch_to(p.id-1)
	assert(not Birth.toggle(l))
	l.switch_to(p.id)
	assert(Birth.toggle(l) and not plan.return_home)
	assert(l.queue(p,"Descansar",null,5))
	assert(Birth.toggle(l))
	reload_slot(l)
	p=l.player()
	for i in 5:
		assert(p.tasks[0].verb=="Descansar")
		l.tick()
	assert(not p.tasks)
	l.tick()
	assert(Birth.waiting(p) and p.tasks.front().birth_due==plan.due)
	p.tasks.clear()
	l.tick()
	assert(not p.tasks)
	l.travel(1,2,true)
	assert(p.world==1)
	assert(Birth.toggle(l))
	l.s.time=plan.due-2
	l.tick()
	assert(not p.tasks and l.s.people.size()==300)
	l.tick()
	var child=l.s.people.back()
	assert(not p.tasks and child.world==1 and not child.has("first_arms"))
	l.return_trip()
	assert(child.world==0 and l.s.people.size()==301 and not l.s.expected)
	print("BIRTH_PLAN_OK MANUAL_QUEUE_OK TRAVEL_OK")

func late():
	var l=Life.new()
	var plan=start(l)
	var p=l.player()
	l.s.time=plan.due-1
	p.pos=l.Atlas.doorstep(10)
	assert(Birth.toggle(l) and Birth.waiting(p) and p.tasks.front().path)
	reload_slot(l)
	p=l.player()
	l.tick()
	var baby=l.s.people.back()
	assert(not p.tasks.front().at_birth and p.tasks.front().care_child==baby.id)
	assert(not N.care(l,l.s.people[p.id-1],baby.id,N.FEED))
	finish(l,p)
	assert(baby.first_arms==p.id and baby.links[p.id]==84 and not Birth.eligible(baby))
	assert(not N.care(l,p,baby.id,Birth.HOLD))
	assert(N.care(l,p,baby.id,N.FEED))
	finish(l,p)
	assert(not baby.has("tucked_until"))
	assert(N.request(l,"Teo",true))
	var adopted=l.s.people.back()
	assert(adopted.adopted and Birth.eligible(adopted))
	assert(N.care(l,p,adopted.id,Birth.HOLD))
	finish(l,p)
	assert(adopted.first_arms==p.id and adopted.care_count==1 and adopted.diary.front().contains(p.name))
	adopted.minutes_old=168*N.DAY-1
	l.tick()
	reload_slot(l)
	assert(l.s.people.back().age==6 and l.s.people.back().first_arms==p.id)
	p=l.player()
	assert(N.request(l,"Río",true))
	var third=l.s.people.back()
	assert(N.care(l,p,third.id,Birth.HOLD))
	third.minutes_old=3*N.DAY-1
	l.tick()
	assert(not p.tasks and not third.has("first_arms") and Birth.HOLD not in N.options(third))
	print("BIRTH_LATE_OK ADOPTION_OK HOLD_ONCE_OK THREE_DAYS_OK")

func scene():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	var l=g.sim
	var plan=start(l)
	var p=l.player()
	g.screen("Crianza")
	assert(Controls.press(g,Birth.PLAN) and Controls.press(g,"Ver la cuna"))
	g.advance_frame(.10)
	assert(g.waiting_cot and not g.nursery_views)
	assert(Photos.step(g,plan.due-10.))
	assert(Birth.ready(p) and g.waiting_cot and not p.tasks.front().reveal)
	var where=g.people[p.id].position
	reload_slot(l)
	g.reload_world()
	g.advance_frame(.01)
	p=l.player()
	assert(g.room and g.waiting_cot and Birth.ready(p) and where.is_equal_approx(g.people[p.id].position))
	assert(Photos.step(g,plan.due+.25))
	var child=l.s.people.back()
	var node=g.nursery_views[child.id]
	assert(not g.waiting_cot and l.s.people.size()==301 and not l.s.expected)
	assert(p.tasks.front().at_birth and node.lift>.99 and node.blanket.visible)
	assert(Photos.step(g,plan.due+7.))
	var adult=g.people[p.id]
	var head=node.figure.head.global_position
	var hips=node.figure.to_global(Vector3(0.,-.124,.0))
	var right=adult.to_global(adult.Posture.joint(adult,"middle_01_r"))
	var left=adult.to_global(adult.Posture.joint(adult,"middle_01_l"))
	assert(head.y>hips.y and head.distance_to(right)<.18 and hips.distance_to(left)<.18)
	assert(node.figure.expression("Blink")<.2 and node.mobile.global_position.distance_to(head)>.4)
	for side in ["_l","_r"]:
		var joint=adult.Posture.joint(adult,"middle_01"+side)
		var next=adult.Posture.joint(adult,"middle_02"+side)
		assert(next.y>joint.y and next.z>joint.z)
	print("BIRTH_SUPPORT_OK ",head.distance_to(right)," ",hips.distance_to(left))
	var pose=node.figure.transform
	g.ui.set_speed(0)
	for i in 8: g.advance_frame(.08)
	assert(node.figure.transform.is_equal_approx(pose))
	reload_slot(l)
	g.reload_world()
	g.advance_frame(.01)
	child=l.s.people[child.id]
	p=l.player()
	node=g.nursery_views[child.id]
	assert(node.lift>.99 and node.figure.position.distance_to(pose.origin)<.026 and node.blanket.visible)
	var hand=g.people[p.id].hand_pose.duplicate()
	assert(hand.size()==16)
	g.screen("Acciones")
	g.ui.cancel(0)
	g.screen("")
	g.ui.set_speed(1)
	g.advance_frame(.1)
	assert(not g.people[p.id].hand_pose)
	for index in hand:
		assert(g.people[p.id].rig.get_bone_pose_rotation(index).is_equal_approx(hand[index]))
	assert(not p.tasks and not node.blanket.visible and node.figure.legs[0][0].visible)
	assert(node.lift==0. and not child.has("first_arms") and child.care_count==0)
	g.ui.show_child(child.id)
	assert(Controls.press(g,Birth.HOLD))
	assert(Photos.step(g,plan.due+44.))
	node=g.nursery_views[child.id]
	assert(child.first_arms==p.id and node.blanket.visible and node.lift==0.)
	assert(child.care_count==1 and child.sleep_until>l.s.time)
	g.ui.family_tree(child.id)
	assert(g.ui.overlay.find_children("*","Label",true,false).any(func(n): return "Me recibió en brazos" in n.text))
	g.screen("")
	l.s.time=child.tucked_until
	g.advance_frame(.02)
	assert(not node.blanket.visible and node.figure.legs[0][0].visible)
	print("BIRTH_UI_OK WAIT_RELOAD_OK HOLD_PAUSE_OK HOLD_RELOAD_OK CANCEL_OK")
	await g.close_game()

func run():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated" or Save.load_slot(SLOT):
		quit(2)
		return
	travel()
	late()
	await scene()
