extends RefCounted

const V=preload("visits.gd")
static func capture(g,label,ui=false):
	g.ui.visible=ui
	g.view()
	g.weather_view(.12)
	await g.get_tree().process_frame
	await g.snap(label)
	print("VISIT_PHOTO ",label)

static func advance(g,stage,minute):
	for i in 900:
		g.advance_frame(.10)
		var e=V.current(g.sim,g.sim.player())
		if e and e.stage==stage and e.elapsed+g.accum>=minute: return true
	return false

static func run(g):
	g.frozen=true
	var l=g.sim
	l.start()
	l.s.autonomy=false
	# Lara's birthday is the first day of a season. Dawn refreshes the world.
	l.s.active=l.s.greenvale_family+1
	var host=l.player()
	var child=l.s.people[host.id+2]
	l.s.time=child.birthday*1440-1
	l.tick()
	l.s.time+=16*60
	g.update_sky(true)
	g.screen("Reunión familiar")
	var panel=g.ui.visit_panel
	for id in [host.id-1,child.id,host.partner]: panel.toggle(id)
	await capture(g,"133-Invitar",true)
	panel.confirm(child.id)
	if not advance(g,V.HELLO,3.35):
		print("VISITS_FAILED ",l.notice)
		await g.close_game(5)
		return
	await capture(g,"134-Bienvenida")
	if not advance(g,V.TEA,5.4) or not g.tea:
		await g.close_game(6)
		return
	await capture(g,"135-Merienda")
	g.focus=g.room.to_global(Vector3(2.295,1.184,.079))
	g.yaw=g.room.rotation.y-.116
	g.distance=1.69
	g.pitch=.14
	if not advance(g,V.TEA,13.43) or not g.tea.light.visible:
		await g.close_game(7)
		return
	await capture(g,"136-Velas")
	g.focus=g.room.to_global(Vector3(2.247,1.263,.08))
	g.yaw=g.room.rotation.y+.037
	g.distance=2.19
	g.pitch=.158
	if not advance(g,V.TEA,16.74) or g.tea.light.visible:
		await g.close_game(8)
		return
	await capture(g,"137-Aplausos")
	print("VISITS_OK")
	await g.close_game()
