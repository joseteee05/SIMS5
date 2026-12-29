extends SceneTree

const Life=preload("res://code/life.gd")
const N=Life.Nursery
const Outing=N.Outing
const View=preload("res://code/nursery_view.gd")
const Save=preload("res://code/archive.gd")

func _initialize(): run.call_deferred()

static func reload_slot(sim):
	assert(Save.save(96,sim.s,"Pasos por Casa Abril"))
	var copy=Save.load_slot(96)
	assert(copy and not copy.recovered)
	sim.s=copy.state
	Save.remove(96)

static func grow(l,b,age):
	b.minutes_old=age*28*N.DAY-1
	l.tick()
	assert(b.age==age)

static func family():
	var l=Life.new()
	l.start()
	l.switch_to(l.s.greenvale_family+1)
	l.s.autonomy=false
	assert(N.request(l,"Sol",true))
	return l

static func finish(l):
	for i in 200:
		l.tick()
		if not l.player().tasks: return
	assert(false)

func development():
	var l=family()
	var b=l.s.people.back()
	var a=l.player()
	assert(not N.care(l,a,b.id,N.HUG))
	grow(l,b,1)
	assert(not N.care(l,a,b.id,N.HUG))
	assert(N.care(l,a,b.id,N.STEP))
	finish(l)
	assert(N.HUG in N.options(b))
	assert(not N.care(l,l.s.people[a.id+1],b.id,N.HUG))
	b.sleep_until=l.s.time+10
	assert(not N.care(l,a,b.id,N.HUG))
	l.s.time+=10
	var old=b.links[a.id]
	for day in [0,0,1,2]:
		if day>l.day(): l.s.time=day*N.DAY+660
		assert(N.care(l,a,b.id,N.HUG))
		assert(not N.care(l,l.s.people[a.id-1],b.id,N.HUG))
		finish(l)
		assert(b.first_hug==a.id and b.hug_days==day+1)
	assert(b.links[a.id]==old+20 and b.links[a.id]==a.links[b.id])
	assert(l.mood(a)=="Felicidad" and l.mood(b)=="Felicidad")
	reload_slot(l)
	b=l.s.people.back()
	a=l.player()
	assert(N.care(l,a,b.id,N.HUG))
	grow(l,b,6)
	assert(not a.tasks and not b.has("homeward") and b.skills[9]==35)
	assert(not N.care(l,a,b.id,N.HUG) and b.diary.front().contains(a.name))
	print("HUG_GROWTH_OK PRACTICE_OK SPORTS_OK")

func routes():
	var l=family()
	var b=l.s.people.back()
	var a=l.player()
	grow(l,b,2)
	var lot=N.lot(l,b)
	var nav=l.Use.navigation(l,a,lot,b.id)
	assert(N.care(l,a,b.id,N.HUG))
	var task=a.tasks.front()
	var route=task.outing
	assert(route.length>2. and route.path[0].is_equal_approx(nav.room*b.nursery_at))
	assert(is_equal_approx(route.path[-1].distance_to(task.walk[-1]),.6))
	var forward=Vector3(sin(task.facing),0.,cos(task.facing))
	assert(forward.dot(route.path[-1].direction_to(task.walk[-1]))<-.999)
	var previous=route.path[0]
	var samples=0
	for i in range(1,route.total*40+1):
		var frame=Outing.sample(route,i/40.)
		assert(nav.clear(nav.cell(frame.point)) and previous.distance_to(frame.point)<.015)
		previous=frame.point
		samples+=1
	assert(previous.is_equal_approx(route.path[0]))
	while not View.ready(a): l.tick()
	var mid=nav.room.inverse()*Outing.at(route,route.length*.5)
	var item={"kind":3,"pos":mid,"turn":0.}
	assert(l.Use.blocks_route(l,lot,item))
	assert(not l.Use.blocks_route(l,lot,{"kind":3,"pos":Vector3(3.1,.18,1.4),"turn":0.}))
	finish(l)
	assert(not l.Use.blocks_route(l,lot,item))
	# Furniture around the play mat blocks an otherwise open adult station.
	var key="%s/%s"%[a.world,lot]
	l.s.furniture[key]=[]
	for side in [-1,1]:
		l.s.furniture[key].append({"kind":12,"pos":b.nursery_at+Vector3(0,0,side*.37),"turn":PI*.5})
		l.s.furniture[key].append({"kind":12,"pos":b.nursery_at+Vector3(side*.63,0,0),"turn":0.})
	assert(not N.care(l,a,b.id,N.HUG) and not a.tasks)
	print("TODDLER_ROUTE_OK BLOCKED_OK RESERVATION_OK ",samples)

func autonomous():
	var l=family()
	var b=l.s.people.back()
	var a=l.player()
	grow(l,b,3)
	l.s.time=11*60
	a.needs.fill(90.)
	b.needs.fill(80.)
	b.needs[5]=56.
	l.plan(a)
	assert(not a.tasks)
	l.s.autonomy=true
	l.plan(a)
	assert(a.tasks.front().verb==N.HUG)
	l.s.autonomy=false
	finish(l)
	assert(b.hug_days==1)
	l.s.time+=N.DAY
	b.needs[0]=23.
	b.needs[5]=52.
	l.s.autonomy=true
	l.plan(a)
	assert(a.tasks.front().verb==N.SNACK)
	print("HUG_AUTONOMY_OK MEAL_FIRST_OK")

# Check the ankle against the floor and compare positions during the phase
# when the same foot is bearing weight. Straight stretch, no corner pivot.
func stride():
	var l=family()
	var b=l.s.people.back()
	var samples=0
	var worst=0.
	var lowest=INF
	for age in range(1,6):
		b.age=age
		var view=View.new()
		root.add_child(view)
		view.setup(b)
		var f=view.figure
		var origin=view.global_position+Vector3.BACK
		var route={"path":PackedVector3Array([origin,origin+Vector3.BACK*3.]),"length":3.,"span":11,"total":29}
		var steps=maxi(4,roundi(route.length/(.117*f.tall)))
		var previous=[null,null]
		for i in range(1,401):
			var dist=.42+float(i)/200.
			var state={"distance":dist,"moving":1.,"turn":0.,"hug":0.,"leg":3.,"point":origin+Vector3.BACK*dist,"yaw":0.}
			View.Hug.child(view,route,state)
			for j in 2:
				var ankle=f.legs[j][2].global_position
				var phase=fposmod(dist*steps/6.+j*.5,1.)
				var ground=ankle.y-.0295*f.tall-view.global_position.y
				lowest=minf(lowest,ground)
				if phase>.5:
					previous[j]=null
					continue
				if previous[j]==null: previous[j]=ankle
				worst=maxf(worst,ankle.distance_to(previous[j]))
				samples+=1
		view.free()
	print("ANKLE_SAMPLES ",samples," DRIFT ",worst," FLOOR ",lowest)
	assert(samples>=2000 and worst<.002 and lowest>-.001)
	print("TODDLER_STRIDE_OK 5")

static func action(g,b):
	g.ui.show_child(b.id)
	var buttons=g.ui.overlay.find_children("*","Button",true,false).filter(func(btn):return btn.text==N.HUG)
	assert(buttons.size()==1)
	buttons[0].pressed.emit()
	assert(g.ui.page=="")
	for i in 550:
		g.advance_frame(.10)
		var a=g.sim.player()
		if View.ready(a) and a.tasks.front().left==a.tasks.front().outing.total-4: return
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
	var f=g.nursery_views[b.id].figure
	var point=f.global_position
	assert(point.distance_to(g.nursery_views[b.id].global_position)>1.)
	g.ui.set_speed(0)
	for i in 8: g.advance_frame(.1)
	assert(f.global_position.is_equal_approx(point))
	g.click(g.cam.unproject_position(point))
	assert(g.ui.page=="Cuidados" and g.ui.child_id==b.id)
	g.screen("")
	g.ui.set_speed(1)
	g.ui.cancel(0)
	g.advance_frame(.01)
	assert(not l.player().tasks and b.has("homeward") and not b.has("hug_days"))
	assert(f.global_position.distance_to(point)<.002)
	assert(not N.care(l,l.player(),b.id,N.STEP))
	reload_slot(l)
	b=l.s.people.back()
	g.reload_world()
	View.focus_child(g,b.id,true)
	g.advance_frame(.01)
	f=g.nursery_views[b.id].figure
	assert(f.global_position.distance_to(point)<.03)
	for i in 60:
		g.advance_frame(.1)
		if not b.has("homeward"): break
	assert(not b.has("homeward") and not b.has("hug_days") and absf(f.position.z)<.001)
	action(g,b)
	reload_slot(l)
	g.reload_world()
	b=l.s.people.back()
	var t=l.player().tasks.front()
	f=g.nursery_views[b.id].figure
	g.advance_frame(.01)
	assert(f.global_position.distance_to(Outing.sample(t.outing,t.outing.total-t.left+g.accum).point+Vector3.UP*.51)<.13)
	for i in 200:
		g.advance_frame(.10)
		if t.left<=t.outing.span+4: break
	assert(f.expression("Blink")>.9 and f.expression("Smile")>.39)
	var a=g.people[l.s.active]
	for side in ["_r","_l"]:
		var wrist=a.to_global(a.Posture.joint(a,"hand"+side))
		assert(wrist.distance_to(f.chest.global_position)<.27)
	for i in 200:
		g.advance_frame(.1)
		if not l.player().tasks: break
	assert(not l.player().tasks and b.hug_days==1 and f.chest.position.is_zero_approx())
	assert(absf(f.position.x)<.001 and absf(f.position.z)<.001)
	print("HUG_UI_OK HUG_PAUSE_OK HUG_CANCEL_OK HUG_SAVE_OK EMBRACE_OK")
	await g.close_game()

func siblings():
	var l=family()
	var a=l.player()
	var big=l.s.people.back()
	grow(l,big,2)
	assert(N.request(l,"Mar",true))
	var little=l.s.people.back()
	l.s.time=11*60
	a.needs.fill(90.)
	big.needs.fill(95.)
	little.needs[0]=23.
	l.s.autonomy=true
	l.plan(a)
	assert(a.tasks.front().verb==N.FEED and a.tasks.front().care_child==little.id)
	l.s.autonomy=false
	finish(l)
	grow(l,little,2)
	assert(N.care(l,a,big.id,N.HUG))
	var grandma=l.s.people[a.id-1]
	assert(not N.care(l,grandma,little.id,N.HUG))
	finish(l)
	assert(N.care(l,grandma,little.id,N.HUG))
	for i in 200:
		l.tick()
		if not grandma.tasks: break
	assert(little.first_hug==grandma.id)
	assert(N.care(l,a,big.id,N.HUG))
	while not View.ready(a): l.tick()
	for i in 4: l.tick()
	Outing.recall(l,a,.5)
	a.tasks.clear()
	assert(big.has("homeward"))
	l.travel(1,1,true)
	assert(big.world==1 and not big.has("homeward") and not N.active_walk(l,a.family))
	l.return_trip()
	assert(big.world==0 and big.hug_days==1)
	print("SIBLING_FOOD_OK SHARED_PATH_OK RETURN_TRIP_OK")

func run():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated" or Save.load_slot(96):
		quit(2)
		return
	development()
	routes()
	autonomous()
	siblings()
	stride()
	await scene()
