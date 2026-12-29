extends SceneTree
const Life=preload("res://code/life.gd")
const N=Life.Nursery
const View=preload("res://code/nursery_view.gd")
const Save=preload("res://code/archive.gd")

func _initialize(): run.call_deferred()

static func reload_slot(sim):
	assert(Save.save(94,sim.s,"Lectura"))
	var copy=Save.load_slot(94)
	assert(copy and not copy.recovered)
	sim.s=copy.state
	Save.remove(94)

static func grow(sim,p,age):
	p.minutes_old=age*28*N.DAY-1
	sim.tick()
	assert(p.age==age)

static func care(l,child,verb):
	assert(N.care(l,l.player(),child.id,verb))
	for i in 200:
		l.tick()
		if not l.player().tasks: return
	assert(false)

func family():
	var l=Life.new()
	l.start()
	l.switch_to(l.s.greenvale_family+1)
	l.s.autonomy=false
	var clara=l.player()
	assert(N.request(l,"Sol",true))
	var sol=l.s.people.back()
	assert(not N.care(l,clara,sol.id,N.READ))
	grow(l,sol,1)
	assert(not N.care(l,l.s.people[clara.id+1],sol.id,N.READ))
	for day in [0,0,1,2]:
		if day>l.day(): l.s.time=day*N.DAY+19*60
		care(l,sol,N.READ)
		assert(sol.first_reader==clara.id and sol.book_days==day+1)
		assert(sol.sleep_until==l.s.time+100)
	assert(sol.diary.front().contains("Ya sé cómo termina"))
	reload_slot(l)
	sol=l.s.people[sol.id]
	clara=l.player()
	assert(sol.book_days==3 and sol.first_reader==clara.id)
	var count=sol.skills.get(8,0)
	grow(l,sol,6)
	assert(sol.skills[8]==count+35 and not sol.has("sleep_until"))
	assert(sol.diary.front().contains(clara.name))
	assert(not N.care(l,clara,sol.id,N.READ))
	# Adult Sol can share the same book with a child of her own.
	sol.age=25
	l.switch_to(sol.id)
	assert(N.request(l,"Mar",true))
	var mar=l.s.people.back()
	grow(l,mar,2)
	var affinity=mar.links.get(clara.id,0)
	care(l,mar,N.READ)
	assert(mar.first_reader==sol.id and mar.book_days==1)
	assert(mar.links[clara.id]==affinity+8 and mar.links[clara.id]==clara.links[mar.id])
	assert(mar.diary.front().contains(clara.name) and sol.diary[1].contains(clara.name))
	care(l,mar,N.SNACK)
	assert(not mar.has("sleep_until"))
	print("BOOK_GENERATIONS_OK CARISMA_OK WAKE_OK")

func routines():
	var l=Life.new()
	l.start()
	l.switch_to(l.s.greenvale_family+1)
	l.s.autonomy=false
	assert(N.request(l,"Sol",true))
	var sol=l.s.people.back()
	grow(l,sol,4)
	l.s.time=20*60
	for need in 8: sol.needs[need]=80.
	sol.needs[1]=27.
	l.plan(l.player())
	assert(not l.player().tasks)
	l.s.autonomy=true
	l.plan(l.player())
	assert(l.player().tasks.front().verb==N.READ)
	for i in 130:
		l.tick()
		if sol.has("book_day"): break
	assert(sol.book_days==1)
	sol.needs[0]=23.
	assert(N.help(l,l.player()) and l.player().tasks.front().verb==N.SNACK)
	print("BEDTIME_AUTONOMY_OK SNACK_PRIORITY_OK")

static func action(g,b):
	g.ui.show_child(b.id)
	var buttons=g.ui.overlay.find_children("*","Button",true,false).filter(func(btn):return btn.text==N.READ)
	assert(buttons.size()==1)
	buttons[0].pressed.emit()
	assert(g.ui.page=="")
	for i in 400:
		g.advance_frame(.10)
		if View.ready(g.sim.player()) and g.sim.player().tasks.front().left==18: return
	assert(false)

func scene():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	var l=g.sim
	l.start()
	l.s.autonomy=false
	l.switch_to(l.s.greenvale_family+1)
	assert(N.request(l,"Sol",true))
	var b=l.s.people.back()
	grow(l,b,2)
	action(g,b)
	var node=g.nursery_views[b.id]
	assert(node.bedtime.book.visible and not node.bedtime.cover.visible and not node.toys.visible)
	assert(node.bedtime.book.opening==0 and node.bedtime.sit>.99)
	var foot=g.people[l.s.active].Posture.joint(g.people[l.s.active],"foot_l")
	assert(foot.y>.02 and foot.y<.16,str(foot))
	g.screen("Acciones")
	g.ui.cancel(0)
	g.screen("")
	g.advance_frame(.1)
	assert(not b.has("book_days") and not node.bedtime.book.visible and node.toys.visible)
	action(g,b)
	node=g.nursery_views[b.id]
	for i in 25:
		g.advance_frame(.1)
		if node.bedtime.book.turn>.8: break
	assert(node.bedtime.book.turn>.8)
	g.ui.set_speed(0)
	var rot=node.bedtime.book.leaves[0].rotation.y
	for i in 5: g.advance_frame(.10)
	assert(is_equal_approx(rot,node.bedtime.book.leaves[0].rotation.y))
	g.ui.set_speed(1)
	for i in 30:
		g.advance_frame(.10)
		if node.bedtime.book.opening==1 and node.bedtime.book.turn<.01: break
	assert(node.bedtime.book.opening==1)
	reload_slot(l)
	g.reload_world()
	g.advance_frame(.1)
	b=l.s.people[b.id]
	node=g.nursery_views[b.id]
	assert(node.bedtime.book.opening==1 and node.bedtime.book.visible)
	var end=false
	for i in 140:
		g.advance_frame(.1)
		end=end or node.bedtime.book.opening==2
		if not l.player().tasks: break
	assert(end and not node.bedtime.book.visible and b.book_days==1)
	assert(node.bedtime.cover.visible and node.bedtime.cushion.visible and not node.toys.visible)
	assert(node.figure.head.global_position.y<node.global_position.y+.36)
	assert(node.figure.expression("Blink")>.93 and node.figure.expression("Speech")==0.)
	reload_slot(l)
	g.reload_world()
	View.focus_child(g,b.id,true)
	g.advance_frame(.1)
	b=l.s.people[b.id]
	node=g.nursery_views[b.id]
	assert(node.bedtime.rest==1. and node.bedtime.cover.visible)
	l.s.time=b.sleep_until-4
	g.advance_frame(.10)
	assert(node.bedtime.rest>0. and node.bedtime.rest<1. and node.bedtime.sit==1.)
	l.s.time=b.sleep_until-1
	g.advance_frame(.10)
	assert(node.bedtime.rest==0. and node.bedtime.sit<1.)
	l.s.time=b.sleep_until
	g.advance_frame(.10)
	assert(node.toys.visible and not node.bedtime.cover.visible and node.figure.rotation.z==0.)
	assert(N.care(l,l.player(),b.id,N.REST))
	for i in 300:
		g.advance_frame(.1)
		if not l.player().tasks: break
	assert(node.bedtime.cover.visible and b.book_days==1)
	print("BOOK_UI_OK TURN_PAUSE_OK NAP_SAVE_OK CANCEL_OK")
	await g.close_game()

func blankets():
	var sim=Life.new()
	sim.start()
	sim.switch_to(sim.s.greenvale_family+1)
	sim.s.autonomy=false
	sim.Nursery.request(sim,"Sol",true)
	var p=sim.s.people.back()
	for age in range(1,6):
		p.age=age
		var view=View.new()
		root.add_child(view)
		view.setup(p)
		var f=view.figure
		assert(f.head.has_node("Crown"))
		f.pose(0.,"",true)
		view.time=2.0
		view.bedtime.animate(view,null,"",100.,0.)
		var cover=view.bedtime.cover
		var top=0.
		var at=Vector3.ZERO
		var count=0
		var verts=cover.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for mesh in f.find_children("*","MeshInstance3D",true,false):
			if f.head.is_ancestor_of(mesh): continue
			var trans=cover.global_transform.affine_inverse()*mesh.global_transform
			for v in mesh.mesh.surface_get_arrays(0)[0]:
				var pos=trans*v
				if pos.z<verts[0].z or pos.z>verts[-1].z: continue
				# The mesh is a regular grid in parameter space. Find the
				# four corners bracketing the actual projected skin vertex.
				var row=0
				while row<59 and verts[(row+1)*65].z<pos.z: row+=1
				var left=row*65
				var r=inverse_lerp(verts[left].z,verts[left+65].z,pos.z)
				var x0=lerpf(verts[left].x,verts[left+65].x,r)
				var col=(pos.x-x0)*64./(verts[left+64].x-verts[left].x)
				if col<0. or col>=64.: continue
				var i=left+floori(col)
				var c=col-floorf(col)
				var h=verts[i].y*(1.-c-r)+verts[i+1].y*c+verts[i+65].y*r
				if c+r>1.:
					h=verts[i+66].y*(c+r-1.)+verts[i+65].y*(1.-c)+verts[i+1].y*(1.-r)
				if count==0 or pos.y-h>top:
					top=pos.y-h
					at=pos
				count+=1
		assert(count>6000 and top<-.003,str([age,count,top,at]))
		view.free()
	print("BLANKET_CLEARANCE_OK 5")

func run():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated" or Save.load_slot(94):
		quit(2)
		return
	family()
	routines()
	blankets()
	await scene()
