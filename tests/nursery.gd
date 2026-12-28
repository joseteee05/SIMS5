extends SceneTree

const Life=preload("res://code/life.gd")
const Nursery=Life.Nursery
const Family=Life.Family
const Age=Life.Age
const Archive=preload("res://code/archive.gd")

func _initialize(): run.call_deferred()

func household():
	var l=Life.new()
	l.start()
	l.switch_to(l.s.greenvale_family+1)
	l.s.autonomy=false
	return l

func save_reload(l):
	assert(Archive.save(89,l.s,"Crianza"))
	var copy=Archive.load_slot(89)
	assert(copy and not copy.recovered)
	l.s=copy.state
	Archive.remove(89)

func finish_care(l,p,id,verb):
	assert(Nursery.care(l,p,id,verb))
	assert(not Nursery.care(l,p,id,verb))
	# Allow the journey from the arrival stop to the guest house.
	for i in 210:
		l.tick()
		if not p.tasks: return
	assert(false,"Cuidado sin terminar")

func family():
	var l=household()
	var p=l.player()
	var q=l.s.people[p.partner]
	var teen=l.s.people[p.id+1]
	l.switch_to(teen.id)
	assert(not Nursery.request(l,"Luz",true))
	l.switch_to(p.id)
	assert(not Nursery.request(l,"  ",false))
	assert(Nursery.request(l,"Luz",false))
	assert(not Nursery.request(l,"Ana",true))
	l.switch_to(q.id)
	assert(not Nursery.request(l,"Ana",false))
	l.switch_to(p.id)
	var due=l.s.expected[p.family].due
	l.s.time+=Nursery.DAY-1
	l.tick()
	assert(p.trimester==2 and p.diary.front().contains("Trimestre 2"))
	save_reload(l)
	l.s.time=due-1
	assert(l.s.people.size()==300)
	l.tick()
	assert(l.s.people.size()==301 and not l.s.expected)
	p=l.player()
	q=l.s.people[p.partner]
	var b=l.s.people[300]
	assert(not p.has("trimester"))
	assert(b.parents==[p.id,q.id] and b.id in l.household().members)
	assert(b.skin in [p.skin,q.skin] and b.hair in [p.hair,q.hair] and b.iris in [p.iris,q.iris])
	for k in Family.FEATURES+["freckles","width","height"]:
		assert(b[k]>=minf(p[k],q[k]) and b[k]<=maxf(p[k],q[k]))
	assert(Family.related(l,b,teen) and Family.related(l,b,l.s.people[l.s.greenvale_family]))
	assert(Age.stage(b)==Age.NEWBORN and not b.adopted)
	assert(not l.action("Conversar",300) and not l.queue(b,"Trabajar"))
	l.switch_to(300)
	assert(l.player().id==p.id)
	assert(not Nursery.care(l,teen,300,Nursery.FEED))
	assert(not Nursery.care(l,p,300,Nursery.PLAY))
	assert(Nursery.care(l,p,300,Nursery.FEED))
	assert(not Nursery.care(l,l.s.people[l.s.greenvale_family],300,Nursery.CHANGE))
	for i in 9: l.tick()
	save_reload(l)
	p=l.player()
	b=l.s.people[300]
	for i in 19: l.tick()
	assert(not p.tasks and b.needs[0]>95 and b.care_count==1 and b.links[p.id]==77)
	assert(b.diary.front().contains(p.name))
	var before=b.minutes_old
	l.s.aging=false
	for i in 25: l.tick()
	assert(b.minutes_old==before)
	l.s.aging=true
	b.minutes_old=3*1440-1
	l.tick()
	assert(Age.stage(b)==Age.BABY)
	finish_care(l,p,300,Nursery.PLAY)
	assert(b.laughed and b.diary.front().contains("carcajada"))
	finish_care(l,p,300,Nursery.CHANGE)
	assert(b.needs[2]>95 and b.needs[3]>95)
	finish_care(l,p,300,Nursery.SOOTHE)
	assert(b.sleep_until>l.s.time)
	b.minutes_old=28*1440-1
	l.tick()
	assert(Age.stage(b)==Age.TODDLER and not Nursery.care(l,p,300,Nursery.CHANGE))
	finish_care(l,p,300,Nursery.STEP)
	finish_care(l,p,300,Nursery.TEACH)
	assert(b.steps==1 and b.words==1 and b.diary.front().contains("agua"))
	b.minutes_old=168*1440-1
	l.s.time=28*1440-1
	l.tick()
	assert(Age.stage(b)==Age.CHILD and b.age==6 and not Nursery.young(b))
	assert(not l.s.little_ones and not Nursery.care(l,p,300,Nursery.STEP))
	l.switch_to(300)
	assert(l.player().id==300 and l.queue(b,"Caminar"))
	print("BIRTH_OK GENES_OK CARE_SAVE_OK EARLY_YEARS_OK")

func adopt():
	var l=Life.new()
	l.start(1)
	var p=l.player()
	assert(not Nursery.request(l,"Bruno",false))
	assert(Nursery.request(l,"Bruno",true))
	assert(not Nursery.request(l,"Bruno",true))
	var b=l.s.people[300]
	assert(b.adopted and b.parents==[p.id] and b.diary.front().contains("adopción"))
	assert(l.Use.blocks_route(l,l.household().lot,{"kind":3,"pos":b.nursery_at,"turn":0.}))
	assert(Nursery.request(l,"Mara",true))
	assert(l.s.people[301].nursery_at!=b.nursery_at)
	b.needs[0]=10.
	l.plan(p)
	assert(p.tasks and p.tasks.front().care_child==300)
	save_reload(l)
	assert(l.s.little_ones==[300,301] and l.s.people[300].adopted)
	l.s.autonomy=false
	l.travel(2,2,true)
	assert(l.world()==2 and l.s.people[300].world==2 and Nursery.lot(l,l.player())>=0)
	finish_care(l,l.player(),300,Nursery.FEED)
	l.return_trip()
	assert(l.world()==1 and l.s.people[300].world==1 and l.s.people[300].care_count==1)
	print("ADOPTION_OK SIBLINGS_OK AUTONOMOUS_CARE_OK TRAVEL_OK")

func pets_and_children():
	var l=Life.new()
	l.start()
	l.s.autonomy=false
	assert(Nursery.request(l,"Sol",true))
	assert(l.adopt(1,"Nube"))
	var pet=l.household().pets.front()
	var p=l.player()
	var baby=l.s.people.back()
	assert(l.Pets.schedule(l,pet,0))
	assert(not preload("res://code/nursery_view.gd").ready(p))
	for i in 16: l.tick()
	assert(not p.tasks and pet.bonds[p.id]>10 and baby.care_count==0)
	var bond=pet.bonds[p.id]
	finish_care(l,p,baby.id,Nursery.FEED)
	assert(pet.bonds[p.id]==bond and baby.care_count==1)
	print("PET_AND_BABY_OK")

func clothes():
	var total=0
	for model in ["male","female"]:
		var scene=load("res://art/people/closet_"+model+".gltf").instantiate()
		for piece in scene.find_children("*","MeshInstance3D",true,false):
			if not piece.name.begins_with("Suit"): continue
			var shape=1 if model=="female" else 0
			var base=piece.mesh
			var original=base.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			var last=0.
			for trimester in [1,2,3]:
				var fitted=preload("res://code/maternity.gd").fit(base,shape,trimester)
				assert(fitted.get_surface_count()==base.get_surface_count())
				var greatest=0.
				for i in base.get_surface_count():
					var source=base.surface_get_arrays(i)
					var after=fitted.surface_get_arrays(i)
					assert(after[Mesh.ARRAY_BONES]==source[Mesh.ARRAY_BONES])
					for k in source[0].size():
						var v=source[0][k]
						greatest=maxf(greatest,after[0][k].z-v.z)
						if v.y<.64 or v.z<0.: assert(after[0][k].is_equal_approx(v))
				assert(greatest>last)
				last=greatest
				total+=1
			assert(original==base.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
		scene.free()
	print("MATERNITY_MESH_OK ",total)

func run():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated":
		quit(2)
		return
	family()
	adopt()
	pets_and_children()
	clothes()
	await scene()

func button(ui,title):
	var choices=ui.overlay.find_children("*","Button",true,false).filter(func(b):return b.text==title)
	assert(choices.size()==1,title)
	choices.front().pressed.emit()

func scene():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	var l=g.sim
	l.start()
	l.s.autonomy=false
	l.switch_to(l.s.greenvale_family+1)
	var p=l.player()
	g.screen("Hogar")
	button(g.ui,"Crianza")
	button(g.ui,"Ampliar familia")
	var name=g.ui.overlay.find_children("*","LineEdit",true,false).front()
	name.text="Sol"
	button(g.ui,"Iniciar embarazo")
	assert(g.ui.page=="Crianza")
	l.s.time=l.s.expected[p.family].due-1
	g.screen("")
	l.tick()
	assert(l.s.people.size()==301 and not g.people.has(300))
	g.screen("Crianza")
	button(g.ui,"Sol García")
	button(g.ui,"Ver en casa")
	assert(g.room and g.nursery_views.size()==1 and g.ui.page=="")
	g.ui.family_tree(300)
	button(g.ui,"Ver cuidados")
	button(g.ui,Nursery.SOOTHE)
	assert(g.ui.page=="" and p.tasks.front().care_child==300)
	for i in 90:
		g.advance_frame(.10)
		if g.NurseryView.ready(p) and p.tasks.front().left==12: break
	assert(g.nursery_views.has(300))
	var node=g.nursery_views[300]
	assert(node.lift>.99 and node.figure.position.y>1.0)
	assert(node.hinge.rotation.y< -2.4 and node.mobile.global_position.distance_to(node.figure.head.global_position)>.4)
	var pos=node.figure.position
	g.ui.set_speed(0)
	for i in 6: g.advance_frame(.067)
	assert(node.figure.position.is_equal_approx(pos))
	g.screen("Acciones")
	g.ui.cancel(0)
	g.screen("")
	g.ui.set_speed(1)
	g.advance_frame(.1)
	assert(not p.tasks and node.lift==0. and node.hinge.rotation.y==0. and l.s.people[300].care_count==0)
	assert(Nursery.care(l,p,300,Nursery.FEED))
	for i in 65: g.advance_frame(.1)
	assert(node.bottle.visible)
	var mouth=node.figure.head.to_global(node.figure.mouth)
	assert(mouth.distance_to(node.bottle.global_position)<.001)
	l.s.people[300].minutes_old=28*1440-1
	l.tick()
	assert(not p.tasks and g.nursery_views[300]!=node and g.nursery_views[300].figure.age==1)
	l.s.people[300].minutes_old=168*1440-1
	l.tick()
	assert(g.people.has(300) and not g.nursery_views.has(300))
	print("NURSERY_UI_OK ANIMATION_OK GROWTH_OK")
	await g.close_game()
