extends SceneTree

const Taxi=preload("res://code/taxi.gd")
const Atlas=preload("res://code/atlas.gd")
const Life=preload("res://code/life.gd")
const Archive=preload("res://code/archive.gd")

func _initialize(): run.call_deferred()

func routes():
	var checked=0
	for x in range(-36,37,18):
		for z in range(-36,37,18):
			for side in [-1,1]:
				if absi(z)==36 and z*side>0: continue
				var origin=Vector3(x,.14,z+side*3.5)
				var start=Taxi.pickup(origin)
				for lot in 20:
					var trip=Taxi.quote(origin,lot)
					if start==Taxi.stop(lot):
						assert(not trip)
						continue
					assert(trip)
					checked+=1
					assert(trip.points[0].distance_to(trip.pickup)<2.2)
					assert(trip.points[-1].distance_to(trip.drop)<2.2)
					for i in trip.points.size():
						var point=trip.points[i]
						var road=minf(absf(wrapf(point.x,0,18)-9),absf(wrapf(point.z,-9,9)))
						assert(road<2.2,str(point))
						assert(Taxi.sample(trip,trip.lengths[i]).is_equal_approx(point))
						if i>0: assert(trip.lengths[i]>trip.lengths[i-1])
	assert(checked==780)
	print("LANES_OK ",checked)

func booking():
	var sim=Life.new()
	for world in 6:
		sim.start(world)
		sim.s.autonomy=false
		var p=sim.player()
		var home=sim.household()
		var budget=home.money
		assert(not Taxi.reserve(sim,-1) and not Taxi.reserve(sim,20))
		home.money=0
		assert(not Taxi.reserve(sim,4) and p.tasks.is_empty())
		home.money=budget
		assert(Taxi.reserve(sim,4))
		assert(not Taxi.reserve(sim,3))
		var fare=Taxi.current(p).fare
		assert(home.money==budget)
		sim.tick()
		assert(Taxi.current(p).phase==Taxi.RIDING and home.money==budget-fare)
		sim.travel((world+1)%6,1,true)
		assert(not sim.s.holiday and home.money==budget-fare)
		for j in 100:
			if p.tasks.is_empty(): break
			sim.tick()
		assert(p.tasks.is_empty() and p.pos.distance_to(Atlas.doorstep(4))<.2)
		assert(home.money==budget-fare and p.diary.front().contains(Atlas.SITES[world][4]))
		assert(Taxi.reserve(sim,19))
		home.money=0
		for j in 4: sim.tick()
		assert(Taxi.current(p).phase==Taxi.EXIT and home.money==0)
		for j in 100:
			if p.tasks.is_empty(): break
			sim.tick()
		assert(p.tasks.is_empty() and p.pos.distance_to(Atlas.doorstep(19))<.2 and home.money==0)
	print("TAXI_FARES_OK WORLDS_OK")

func run():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated":
		quit(2)
		return
	routes()
	booking()
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	g.sim.start(2)
	g.sim.s.autonomy=false
	g.reload_world()
	g.ui.choose_lot(4)
	var buttons=g.ui.pane.find_children("*","Button",true,false)
	var hire=buttons.filter(func(b):return b.text.begins_with("Pedir taxi"))
	assert(hire.size()==1)
	hire[0].pressed.emit()
	assert(g.ui.page=="" and g.city.service_car)
	assert(g.city.service_car.wheels.size()==4)
	var fare=Taxi.current(g.sim.player()).fare
	var budget=g.sim.household().money
	g.screen("Acciones")
	g.ui.cancel(0)
	assert(not g.city.service_car and g.sim.player().tasks.is_empty())
	assert(g.sim.household().money==budget)
	await process_frame
	assert(g.city.lighting.beams.size()==g.city.cars.size())
	g.ui.choose_lot(4)
	g.ui.call_taxi()
	for i in 12: g.advance_frame(.15)
	var cab=g.city.service_car
	assert(cab and not g.people[0].visible)
	var previous=cab.position
	var wheel=cab.wheels[0].rotation.z
	g.advance_frame(.15)
	assert(cab.position!=previous and cab.wheels[0].rotation.z!=wheel)
	g.ui.set_speed(0)
	previous=cab.position
	g.advance_frame(.15)
	assert(cab.position==previous and g.sim.household().money==budget-fare)
	g.ui.cancel(0)
	assert(Taxi.current(g.sim.player()).phase==Taxi.RIDING)
	assert(Archive.save(82,g.sim.s,"Trayecto"))
	var location=g.sim.player().pos
	g.sim.s=Archive.load_slot(82).state
	g.reload_world()
	assert(g.sim.player().pos==location and not g.people[0].visible)
	assert(g.city.service_car.position.is_equal_approx(previous))
	g.ui.set_speed(12)
	for i in 50:
		g.advance_frame(.15)
		if not g.sim.player().tasks: break
	assert(g.people[0].visible and not g.city.service_car)
	assert(g.sim.player().pos.distance_to(Atlas.doorstep(4))<.2)
	assert(g.sim.household().money==budget-fare)
	print("TAXI_UI_OK TAXI_SAVE_OK WHEELS_OK")
	await g.close_game()
