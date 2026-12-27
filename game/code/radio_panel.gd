extends RefCounted
const Library=preload("music_library.gd")
var ui
var score
var channel
var title
var time
var progress
var station_list
var tracks
var displaying=""
var next_button
var power
var keys=["brisa","personal"]
var names=["Brisa","Mis temas"]

func build(view):
	ui=view
	score=ui.g.music
	keys.append_array(Library.STATIONS.keys())
	names.append_array(Library.STATIONS.values())
	var panel=ui.card(ui.pane,"153e54",18,16)
	var layout=ui.container(panel,false,6)
	var top=ui.container(layout,true,8)
	ui.symbol(top,"Música",21,ui.MINT)
	channel=ui.text_in(top,"",15,ui.MINT,209)
	time=ui.text_in(top,"",14,ui.MID)
	title=ui.text_in(layout,"",25,ui.INK,320)
	title.clip_text=true
	title.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	progress=ui.meter(layout,322,7)
	var options=["Música de la escena"]
	for i in keys.size():
		var count=score.library.lists.get(keys[i],[]).size()
		options.append(names[i]+("    ·    "+str(count) if count else "    ·    Sin temas"))
	station_list=ui.select(ui.pane,options,keys.find(score.station)+1)
	station_list.custom_minimum_size.y=38
	for i in keys.size(): station_list.set_item_disabled(i+1,score.library.lists.get(keys[i],[]).is_empty())
	station_list.item_selected.connect(switch_channel)
	tracks=ui.select(ui.pane,[],-1)
	tracks.fit_to_longest_item=false
	tracks.custom_minimum_size.y=36
	tracks.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	tracks.item_selected.connect(pick_song)
	var row=ui.container(ui.pane,true,9)
	power=ui.icon_button(row,"Encender radio",toggle,"Encender",true,183)
	next_button=ui.icon_button(row,"Siguiente",skip,"Siguiente",false,166)
	var line=ui.container(ui.pane,true,14)
	ui.text_in(line,"Volumen",16,ui.MID,86)
	var volume=ui.slider(0,1,ui.g.preferences.music,.01,line)
	volume.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	volume.value_changed.connect(ui.g.preferences.change_volume.bind("music",ui.g))
	var actions=ui.container(ui.pane,true,9)
	ui.icon_button(actions,"Escuchar",listen.bind("Escuchar música"),"Música",false,183)
	ui.icon_button(actions,"Bailar",listen.bind("Bailar"),"Diversión",false,166)
	ui.separator(ui.pane)
	ui.text_in(ui.pane,"Tu música",20)
	ui.hint("Guarda tus archivos OGG Vorbis en la carpeta personal y pulsa Actualizar. Se quedan en este equipo.")
	var folder=ui.container(ui.pane,true,9)
	ui.icon_button(folder,"Abrir carpeta",open_folder,"Carpeta",false,183)
	ui.icon_button(folder,"Actualizar",rescan,"Actualizar",false,166)
	if score.library.skipped: ui.hint("Archivos omitidos por formato o tamaño · "+str(score.library.skipped))
	refresh()

func clock(seconds):
	return "%d:%02d"%[int(seconds)/60,int(seconds)%60]

func refresh():
	if score.current.is_empty(): return
	var index=keys.find(score.station)
	channel.text=names[index] if index>=0 else "Música de la escena"
	power.text="Apagar radio" if index>=0 else "Encender radio"
	next_button.disabled=score.library.lists.get(score.playlist,[]).size()<2
	if station_list.selected!=index+1: station_list.select(index+1)
	if displaying!=score.playlist:
		displaying=score.playlist
		tracks.clear()
		for song in score.library.lists[displaying]: tracks.add_item(song.title)
		tracks.disabled=tracks.item_count<2
	var number=score.position_by_key.get(displaying,-1)
	if number!=tracks.selected: tracks.select(number)
	title.text=score.current.get("title","Sin reproducción")
	title.tooltip_text=title.text
	var player=score.decks[score.active]
	var elapsed=player.get_playback_position() if player.playing else 0.
	var length=player.stream.get_length() if player.stream else 0.
	time.text=clock(elapsed)+" / "+clock(length)
	progress.value=100*elapsed/length if length>0 else 0.

func switch_channel(i):
	score.tune(keys[i-1] if i>0 else "")
	refresh()

func pick_song(index):
	if not score.play_at(index):
		ui.l.tell("No se pudo leer el tema. Comprueba el archivo y pulsa Actualizar.")
	refresh()

func toggle():
	switch_channel(1 if score.station=="" else 0)

func skip():
	score.advance()
	refresh()

func listen(verb):
	if not score.station: switch_channel(1)
	if ui.speaker:
		if not ui.g.use_object(ui.speaker,verb): return
	elif not ui.l.action(verb):
		ui.l.tell("La cola de acciones está llena")
		return
	ui.g.screen("")

func open_folder():
	var path=ProjectSettings.globalize_path(Library.PERSONAL)
	if DirAccess.make_dir_recursive_absolute(path)!=OK or OS.shell_open(path)!=OK:
		ui.l.tell("Abre la carpeta "+path)

func rescan():
	score.reload()
	ui.g.screen("Radio")
	ui.l.tell("Temas en tu biblioteca · "+str(score.library.lists.personal.size()))
