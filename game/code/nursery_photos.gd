extends RefCounted

const Nursery=preload("nursery.gd")
const View=preload("nursery_view.gd")

static func shot(g,title,show_ui=false):
	g.ui.visible=show_ui
	g.view()
	g.weather_view(.03)
	await g.get_tree().process_frame
	await g.snap(title)
	print("NURSERY_PHOTO ",title)

static func run(g):
	g.frozen=true
	var l=g.sim
	l.start()
	l.s.autonomy=false
	l.switch_to(l.s.greenvale_family+1)
	var p=l.player()
	if not Nursery.request(l,"Sol",false):
		await g.close_game(5)
		return
	# Jump over the waiting periods only. The simulation handles birth,
	# changes of stage, the walk to the cot and the care actions.
	l.s.time=l.s.expected[p.family].due-Nursery.DAY-1
	l.tick()
	g.follow=true
	g.focus=g.people[p.id].position+Vector3.UP*.94
	g.yaw=-1.05
	g.pitch=.035
	g.distance=2.58
	g.people[p.id].rotation.y=.11
	await shot(g,"122b-Embarazo")
	l.s.time=l.s.expected[p.family].due-1
	l.tick()
	var b=l.s.people.back()
	View.focus_child(g,b.id,true)
	for j in 9: g.advance_frame(.03333)
	await shot(g,"123-Cuna")
	if not Nursery.care(l,p,b.id,Nursery.SOOTHE):
		await g.close_game(5)
		return
	for j in 210:
		g.advance_frame(.06666)
		if View.ready(p) and p.tasks.front().left<=12: break
	await shot(g,"124-Brazos")
	g.focus=g.room.to_global(b.nursery_at+Vector3(0,1.36,-.31))
	g.pitch=.22
	g.yaw=.21
	g.distance=1.39
	await shot(g,"125-Acunar")
	for j in 100: g.advance_frame(.1)
	View.focus_child(g,b.id,true)
	g.focus+=Vector3(-.26,0.,.11)
	g.ui.show_child(b.id)
	await shot(g,"126-Cuidados",true)
	g.screen("")
	b.minutes_old=28*1440-1
	l.tick()
	if not Nursery.care(l,p,b.id,Nursery.STEP):
		await g.close_game(5)
		return
	for j in 140:
		g.advance_frame(.05)
		if View.ready(p) and p.tasks.front().left<=9: break
	await shot(g,"127-Pasos")
	g.ui.family_tree(b.id)
	await shot(g,"128-Rama",true)
	print("NURSERY_OK")
	await g.close_game()
