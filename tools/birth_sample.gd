extends SceneTree

# Only create or load the demonstration in an empty, isolated profile.
const Save=preload("res://code/archive.gd")
const N=preload("res://code/nursery.gd")
const Photos=preload("res://code/birth_photos.gd")
const SLOT=4
const TITLE="Sol · La llegada a Casa Abril"
const REMAINING=12

func _initialize(): run.call_deferred()

func prepare(l):
	l.start()
	l.switch_to(l.s.greenvale_family+1)
	l.s.autonomy=false
	l.s.time=15*60+38
	if not N.request(l,"Sol",false): return false
	var plan=l.s.expected[l.household().id]
	for offset in [2880,1440,121]:
		l.s.time=plan.due-offset-1
		l.tick()
	if not N.Birth.toggle(l): return false
	while l.s.time<plan.due-REMAINING: l.tick()
	l.s.speed=0
	return N.Birth.ready(l.player()) and Save.save(SLOT,l.s,TITLE)

func run():
	var path=ProjectSettings.globalize_path(Save.ROOT)
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated" or DirAccess.dir_exists_absolute(path):
		printerr("Se necesita un perfil de prueba nuevo sin carpeta de partidas.")
		quit(2)
		return
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	var l=g.sim
	if "--verify-sample" in OS.get_cmdline_user_args():
		var source=ProjectSettings.globalize_path("res://").path_join("../Instalador/Nacimiento/4.save").simplify_path()
		if DirAccess.make_dir_recursive_absolute(path)!=OK or DirAccess.copy_absolute(source,path.path_join("4.save"))!=OK:
			await g.close_game(3)
			return
	elif not prepare(l):
		await g.close_game(4)
		return
	l.start()
	g.ui.open_slot(SLOT)
	var clara=l.player()
	assert(g.current_slot==SLOT and clara.id==l.s.greenvale_family+1 and N.Birth.ready(clara))
	var due=l.s.expected[clara.family].due
	assert(l.s.speed==0 and not l.s.autonomy and due-l.s.time==REMAINING)
	g.ui.set_speed(1)
	assert(Photos.step(g,due-1.) and g.waiting_cot and g.room and not g.follow)
	assert(Photos.step(g,due+7.) and not g.waiting_cot)
	var sol=l.s.people.back()
	assert(sol.name=="Sol García" and clara.tasks.front().at_birth)
	var cot=g.nursery_views[sol.id]
	assert(cot.blanket.visible and cot.lift>.99 and absf(g.distance-1.95)<.01)
	assert(Photos.step(g,due+26.) and sol.first_arms==clara.id and sol.sleep_until>l.s.time)
	var original=Save.load_slot(SLOT)
	assert(original.title==TITLE and original.state.time==due-REMAINING and not original.recovered)
	print("BIRTH_SAMPLE_OK SLOT_4_OK WELCOME_OK ",ProjectSettings.globalize_path(Save.file(SLOT)))
	await g.close_game()
