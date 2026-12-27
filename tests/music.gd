extends SceneTree
const Library=preload("res://code/music_library.gd")
const Score=preload("res://code/score.gd")

func _initialize(): run.call_deferred()

func write_copy(name,source):
	var file=FileAccess.open(Library.PERSONAL.path_join(name),FileAccess.WRITE)
	file.store_buffer(FileAccess.get_file_as_bytes("res://audio/"+source+".ogg"))
	file.close()

func run():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated" or DirAccess.dir_exists_absolute(Library.PERSONAL):
		push_error("La prueba de audio necesita un perfil vacío")
		quit(2)
		return
	assert(DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Library.PERSONAL))==OK)
	write_copy("Desde casa.ogg","ventanas")
	write_copy("vida__Duplicada.ogg","ventanas")
	write_copy("radio_jazz_lounge__Noche azul.OGG","planos")
	write_copy("radio_jazz_lounge__Último tren.ogg","azotea")
	write_copy("menu__Días.ogg","azotea")
	var file=FileAccess.open(Library.PERSONAL.path_join("fallo.ogg"),FileAccess.WRITE)
	file.store_string("audio incompleto")
	file.close()
	file=FileAccess.open(Library.PERSONAL.path_join("cortada.ogg"),FileAccess.WRITE)
	file.store_buffer(FileAccess.get_file_as_bytes("res://audio/planos.ogg").slice(0,2000))
	file.close()
	var lib=Library.new()
	lib.refresh("")
	assert(lib.lists.personal.size()==3 and lib.lists.vida.size()==1)
	assert(lib.skipped==2 and lib.lists.menu[0].title=="Días")
	assert(lib.lists.radio_jazz_lounge.size()==2)
	for key in Library.STATIONS.keys()+Library.CONTEXTS:
		assert(Library.details(key+"__Mi canción.ogg")=={"key":key,"title":"Mi canción"})
	print("MUSIC_LIBRARY_OK")
	var score=Score.new()
	root.add_child(score)
	score.stop()
	score.library=lib
	score.select_context("menu")
	assert(score.current.title=="Días")
	score.select_context("vida")
	assert(score.current.title=="Desde casa")
	assert(not score.tune("radio_rock_fm") and score.station=="")
	assert(score.tune("radio_jazz_lounge"))
	var initial=score.current.id
	var previous=score.active
	score.advance()
	assert(score.current.id!=initial and score.active!=previous)
	assert(score.decks[previous].playing and score.fade<1.)
	score.volume_db=-20.
	await create_timer(1.5).timeout
	var active=score.decks[score.active]
	assert(active.playing and active.get_playback_position()>0)
	assert(score.fade==1. and not score.decks[previous].playing and score.decks[previous].stream==null)
	assert(is_equal_approx(active.volume_db,-20.))
	active.seek(active.stream.get_length()-.65)
	await create_timer(.3).timeout
	assert(score.current.id==initial)
	score.select_context("construir")
	assert(score.current.id=="planos")
	score.select_context("club")
	assert(score.playlist=="radio_jazz_lounge")
	score.tune("")
	assert(score.current.id=="azotea")
	score.stop()
	await create_timer(.25).timeout
	assert(not score.decks[0].playing and not score.decks[1].playing)
	print("MUSIC_TRANSITION_OK RADIO_OK")
	quit()
