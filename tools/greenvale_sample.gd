extends SceneTree

# Produce a standalone sample in a fresh test profile. The normal load screen
# will find this save in slot 5. Never touch a player's save or its backups.
const Save=preload("res://code/archive.gd")
const N=preload("res://code/nursery.gd")
const Photos=preload("res://code/word_photos.gd")
const SLOT=5
const TITLE="Sol · Mis primeras palabras"

func _initialize(): run.call_deferred()

func run():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated" or DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(Save.ROOT)):
		printerr("Se necesita un perfil de prueba nuevo sin carpeta de partidas.")
		quit(2)
		return
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	var l=g.sim
	l.start()
	l.switch_to(l.s.greenvale_family+1)
	l.s.time=15*60+45
	l.s.autonomy=false
	if not N.request(l,"Sol",true):
		await g.close_game(3)
		return
	var child=l.s.people.back()
	child.minutes_old=56*N.DAY-1
	l.tick()
	l.s.speed=0
	if not Save.save(SLOT,l.s,TITLE):
		await g.close_game(4)
		return
	var sample=Save.load_slot(SLOT)
	assert(sample.title==TITLE and not sample.recovered)
	var clara=l.player().id
	l.start()
	g.ui.open_slot(SLOT)
	child=l.s.people[child.id]
	assert(g.current_slot==SLOT and l.player().id==clara and child.age==2)
	assert(l.s.speed==0 and not l.s.autonomy and not N.Speech.learned(child))
	g.ui.show_child(child.id)
	assert(Photos.press(g,N.TEACH) and Photos.press(g,"Flor"))
	g.ui.set_speed(1)
	assert(Photos.advance(g,3.67))
	assert(g.nursery_views[child.id].lesson.visible)
	for i in 150:
		g.advance_frame(.10)
		if not l.player().tasks: break
	assert(child.vocabulary==["flor"] and child.word_teacher==clara)
	assert(not N.Speech.learned(Save.load_slot(SLOT).state.people[child.id]))
	print("SAMPLE_OK SLOT_5_OK FIRST_WORD_OK ",ProjectSettings.globalize_path(Save.file(SLOT)))
	await g.close_game()
