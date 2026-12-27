extends SceneTree
const Life=preload("res://code/life.gd")
const Use=preload("res://code/domestic.gd")
const Save=preload("res://code/archive.gd")
const Actor=preload("res://code/actor.gd")
const Cloth=preload("res://code/textiles.gd")

func _init(): run.call_deferred()

func run():
	var sim=Life.new()
	for w in 6:
		sim.start(w)
		sim.s.autonomy=false
		var p=sim.player()
		var q=sim.s.people[1]
		var lot=sim.household().lot
		assert(sim.action("Dormir") and Use.home(sim,q,"Dormir",false))
		var left=p.tasks[0].furn
		var right=q.tasks[0].furn
		assert(left.slot!=right.slot and is_equal_approx(left.position.distance_to(right.position),.686))
		assert(Use.reserved(sim,p,lot,left.origin,1))
		assert(not Use.order(sim,q,left))
		var nav=Use.navigation(sim,p,lot)
		if w==0:
			var route=p.tasks.front()
			assert(route.walk.size()>=3)
			var obstruction={"kind":14,"pos":nav.room.inverse()*route.walk[1],"turn":0.}
			assert(Use.blocks_route(sim,lot,obstruction))
			obstruction.kind=15
			assert(not Use.blocks_route(sim,lot,obstruction))
			for i in range(1,route.walk.size()):
				for j in 50:
					var v=route.walk[i-1].lerp(route.walk[i],j*.02)
					assert(nav.clear(nav.cell(v)))
			while not route.path.is_empty(): sim.tick()
			assert(route.approach>0)
			assert(Save.save(94,sim.s,"En camino"))
			var walking=Save.load_slot(94).state.people[0].tasks[0]
			assert(walking.walk==route.walk and walking.approach==route.approach)
			assert(Use.Walk.sample(walking,.5).is_equal_approx(Use.Walk.sample(route,.5)))
			Save.remove(94)
		for step in 100:
			if Use.ready(p) and Use.ready(q): break
			sim.tick()
		assert(Use.ready(p) and Use.ready(q))
		assert(left.position.distance_to(Use.Atlas.center(lot))<5.)
		if w==0:
			assert(Save.save(94,sim.s,"Casa"))
			var saved=Save.load_slot(94).state
			assert(saved.people[0].tasks[0].furn.slot==left.slot)
			assert(saved.people[1].tasks[0].furn.position.is_equal_approx(right.position))
			Save.remove(94)
		p.tasks.clear()
		q.tasks.clear()
		assert(not Use.reserved(sim,p,lot,left.origin,1))
		assert(Use.home(sim,p,"Estudiar") and not Use.home(sim,q,"Estudiar"))
		sim.finish(p,p.tasks.pop_front())
		assert(sim.level(p,12)>=1 and p.skills[12]==26)
		assert(Use.home(sim,q,"Estudiar"))
		q.tasks.clear()
		assert(sim.action("Descansar") and Use.home(sim,q,"Descansar"))
		assert(p.tasks.front().furn.slot!=q.tasks.front().furn.slot)
		p.needs[6]=10.
		sim.finish(p,p.tasks.pop_front())
		assert(p.needs[6]>=90)
		q.tasks.clear()
		for k in Use.PROFILES.keys():
			var entry=[k,Vector3(1,.18,-1),PI/2,true]
			var hit=Use.hit([entry],Vector3(1,2,-1),Vector3.DOWN)
			assert(hit and hit.entry[0]==k)
			var spot=Use.locate(sim,p,lot,entry,0.)
			assert(spot and spot.position.is_finite())
			assert(Use.order(sim,p,spot))
			assert(p.tasks.front().furn.lot==lot and not Use.ready(p))
			p.tasks.clear()
	var blocked=Use.Walk.new(4,[[12,Vector3(0,.18,0),0.,false]])
	var detour=blocked.route(Vector2i(-10,0),Vector2i(10,0))
	assert(detour.size()>2 and blocked.route(Vector2i(-10,0),Vector2i.ZERO).is_empty())
	blocked.block(Rect2(-.5,-4.,1.,7.))
	assert(blocked.route(Vector2i(-10,0),Vector2i(10,0)).is_empty())
	print("INDOOR_ROUTE_OK")
	print("FURNITURE_USE_OK ",Use.PROFILES.size()," OCCUPANCY_OK")
	assert(Cloth.surface("left",.34,.38).y>Cloth.surface("quilt",.34,.38).y+.15)
	assert(Cloth.surface("both",.65,.38).y>Cloth.surface("quilt",.65,.38).y+.15)
	for i in 4:
		for age in [10,36]:
			var p=sim.player().duplicate(true)
			p.age=age
			p.style=i
			var a=Actor.new()
			root.add_child(a)
			a.dress(p)
			for k in Use.PROFILES.keys():
				var entry=[k,Vector3(0,.18,0),0.,false]
				var spot=Use.locate(sim,p,sim.household().lot,entry)
				var verb=Use.Catalog.ITEMS[k][2]
				for n in 6: a.animate(.15,false,verb,spot,12)
				var hip=a.Posture.joint(a,"pelvis")
				assert(hip.is_finite() and hip.y>spot.height and hip.y<spot.height+.14)
				if spot.pose in ["sleep","nap"]:
					assert(a.Posture.joint(a,"head").z<-.39)
				else:
					assert(a.Posture.joint(a,"calf_l").z>.21 and a.hand_point("_l").is_finite())
				a.animate(.1,true,"Caminar")
				assert(a.figure.position.length()<.04 and a.figure.rotation.is_zero_approx() and a.seated==0.)
				a.animate(.25,false,"")
				assert(a.figure.position.is_zero_approx() and a.pace==0.)
			var sofa=Use.locate(sim,p,sim.household().lot,[0,Vector3.ZERO,0.,false])
			var standing=sofa.position+Vector3(0,0,.49)
			a.position=standing
			var before=standing
			for leaving in [false,true]:
				for n in 25:
					var alpha=a.settling(sofa,standing,.03,leaving)
					a.animate(.03,false,"Descansar",sofa,8,alpha)
					assert(a.position.distance_to(before)<.05)
					before=a.position
				assert(a.position.is_equal_approx(standing if leaving else sofa.position))
				assert(a.seated==(0. if leaving else 1.))
			a.animate(.03,false,"")
			assert(a.contact.is_empty() and a.figure.position.is_zero_approx())
			a.free()
	Actor.materials.clear()
	Actor.templates.clear()
	print("POSTURES_OK TRANSITIONS_OK")
	quit()
