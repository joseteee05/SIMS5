extends RefCounted

# Exercises the same clock, path, armature and camera as a playable scene.
static func photo(g,focus,yaw,pitch,distance,label):
	g.follow=true
	g.focus=focus
	g.yaw=yaw
	g.pitch=pitch
	g.distance=distance
	g.view()
	g.weather_view(.12)
	await g.get_tree().process_frame
	await g.snap(label)
	print("GENERATION_PHOTO ",label)

static func run(g):
	g.frozen=true
	g.sim.start(0)
	g.sim.s.autonomy=false
	var id=g.sim.s.greenvale_family
	g.sim.switch_to(id)
	var actor=g.people[id]
	var kid=g.people[id+3]
	var start=actor.position
	g.ui.hide()
	if not g.sim.Family.tell_story(g.sim,id+3):
		await g.close_game(5)
		return
	for j in 35: g.advance_frame(.03333)
	var target=(actor.position+kid.position)*.5
	await photo(g,target+Vector3.UP*.94,.24,.093,2.85,"119-Relato")
	for j in 13: g.advance_frame(.03333)
	await photo(g,actor.position+Vector3.UP*1.35,-1.169,-.064,1.36,"120-Ines")
	for j in 95: g.advance_frame(.1)
	g.sim.queue(g.sim.player(),"Caminar",start+Vector3(6.,0.,0.),1)
	for j in 47: g.advance_frame(.03333)
	await photo(g,actor.position+Vector3.UP*.83,.475,.178,3.24,"121-Paseo")
	g.ui.show()
	g.screen("Familia")
	await g.get_tree().process_frame
	await g.snap("122-Familia")
	print("GENERATIONS_OK")
	await g.close_game()
