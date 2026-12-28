extends RefCounted

static func capture(g,label,ui=false):
	g.ui.visible=ui
	g.view()
	g.weather_view(.12)
	await g.get_tree().process_frame
	await g.snap(label)
	print("LEGACY_PHOTO ",label)

static func gather(g,id,visit):
	if not g.sim.Legacy.begin(g.sim,id,visit): return false
	g.screen("")
	for i in 200:
		g.advance_frame(.10)
		if g.memorial and g.sim.player().tasks.front().left<=15: return true
	return false

static func run(g):
	g.frozen=true
	var l=g.sim
	l.start()
	l.s.autonomy=false
	l.switch_to(l.s.greenvale_family)
	var old=l.player()
	var clara=old.id+1
	if not l.Legacy.name_heir(l,clara):
		await g.close_game(5)
		return
	g.screen("Legado")
	await capture(g,"129-Testamento",true)
	g.screen("")
	# Jump to the last birthday, as in the other time-boundary tests.
	old.age=l.Legacy.lifetime(old)-1
	l.s.time=old.birthday*1440-1
	l.tick()
	if old.alive or l.s.active!=clara:
		await g.close_game(6)
		return
	l.s.time+=16*60
	g.update_sky(true)
	if not await gather(g,old.id,false):
		await g.close_game(7)
		return
	await capture(g,"130-Despedida")
	for i in 135: g.advance_frame(.1)
	g.ui.family_tree(old.id)
	await capture(g,"131-Herencia",true)
	g.screen("")
	l.s.time=l.day()*1440+21*60+17
	g.update_sky(true)
	if not await gather(g,old.id,true):
		await g.close_game(8)
		return
	await capture(g,"132-Recuerdo")
	print("LEGACY_OK")
	await g.close_game()
