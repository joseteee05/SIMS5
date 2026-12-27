extends Node

const Library=preload("music_library.gd")
const FADE=1.2
var library=Library.new()
var decks=[AudioStreamPlayer.new(),AudioStreamPlayer.new()]
var active=0
var enabled=true
var context="menu"
var station=""
var playlist=""
var current={}
var position_by_key={}
var fade=1.
var duration=FADE
var volume_db=-12.:
	set(value):
		volume_db=value
		mix()

func _ready():
	for deck in decks: add_child(deck)
	reload()

func reload():
	library.refresh()
	if library.lists.get(station,[]).is_empty(): station=""
	position_by_key.clear()
	playlist=""
	select_context(context)

func select_context(key):
	context=key
	var wanted=station if station!="" and context in ["vida","club"] else context
	if wanted==playlist: return
	playlist=wanted
	var songs=library.lists[wanted]
	if not current.is_empty():
		for i in songs.size():
			if songs[i].id==current.id:
				current=songs[i]
				position_by_key[playlist]=i
				return
	advance()

func tune(key):
	if key!="" and library.lists.get(key,[]).is_empty(): return false
	station=key
	select_context(context)
	return true

func play_at(index):
	var songs=library.lists.get(playlist,[])
	if index<0 or index>=songs.size(): return false
	var stream=Library.stream(songs[index])
	if not stream: return false
	position_by_key[playlist]=index
	start(songs[index],stream)
	return true

func advance():
	var songs=library.lists.get(playlist,[])
	var index=position_by_key.get(playlist,-1)
	for offset in songs.size():
		if play_at((index+1+offset)%songs.size()): return
	# A personal file can be deleted or replaced between scanning and playback.
	station=""
	if playlist=="brisa":
		stop()
	else:
		playlist="brisa"
		advance()

func start(entry,stream):
	current=entry
	if not enabled: return
	var old=decks[active]
	active=1-active
	var next=decks[active]
	next.stop()
	next.stream=stream
	duration=minf(FADE,stream.get_length()*.25)
	if old.playing:
		duration=minf(duration,maxf(.01,old.stream.get_length()-old.get_playback_position()))
	fade=0. if old.playing else 1.
	mix()
	next.play()

func mix():
	decks[active].volume_db=volume_db+linear_to_db(maxf(.00001,sin(fade*PI*.5)))
	decks[1-active].volume_db=volume_db+linear_to_db(maxf(.00001,cos(fade*PI*.5)))

func _process(dt):
	if not enabled or current.is_empty(): return
	if fade<1.:
		fade=minf(1.,fade+dt/maxf(.01,duration))
		mix()
		if fade>=1.:
			decks[1-active].stop()
			decks[1-active].stream=null
	var player=decks[active]
	var length=player.stream.get_length()
	if not player.playing or (fade>=1. and length-player.get_playback_position()<=minf(FADE,length*.25)):
		advance()

func stop():
	current={}
	playlist=""
	for deck in decks:
		deck.stop()
		deck.stream=null
