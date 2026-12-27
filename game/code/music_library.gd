extends RefCounted

const PERSONAL="user://Musica"
const PACKED="res://brisa_tracks"
const CONTEXTS=["menu","personaje","construir","vida","club"]
const STATIONS={
	"radio_urban_fm":"Urban FM", "radio_electronic_radio":"Electronic Radio",
	"radio_pop_hits":"Pop Hits", "radio_classic_fm":"Classic FM",
	"radio_jazz_lounge":"Jazz Lounge", "radio_rock_fm":"Rock FM",
	"radio_tropical_radio":"Tropical Radio", "radio_chill_music":"Chill Music",
	"radio_christmas_radio":"Christmas Radio", "radio_indie_station":"Indie Station"}
const THEMES={"menu":"ventanas","personaje":"ventanas","construir":"planos","vida":"ventanas","club":"azotea"}
const LIMIT=32*1024*1024
var lists={}
var skipped=0
var fingerprints={}

static func source_dir():
	return ProjectSettings.globalize_path("res://").path_join("../musica").simplify_path()

static func details(filename):
	var title=filename.get_basename().strip_edges()
	var key="vida"
	var parts=title.split("__",true,1)
	if parts.size()==2:
		var prefix=parts[0].to_lower()
		if prefix in CONTEXTS or prefix in STATIONS:
			key=prefix
			title=parts[1].strip_edges()
	return {"key":key,"title":title if title else "Sin título"}

# Only accept a Vorbis identification packet, never Opus in an Ogg container.
static func valid_header(path):
	var f=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()<58 or f.get_length()>LIMIT: return false
	var header=f.get_buffer(27)
	if header.slice(0,4).get_string_from_ascii()!="OggS" or header[4]!=0 or header[26]==0: return false
	f.seek(27+header[26])
	var info=f.get_buffer(30)
	if info.size()!=30 or info[0]!=1 or info.slice(1,7).get_string_from_ascii()!="vorbis": return false
	if info[11] not in [1,2] or info.decode_u32(12)==0: return false
	# A complete Ogg file ends in a page whose last segment reaches EOF.
	var length=mini(65307,f.get_length())
	f.seek_end(-length)
	var tail=f.get_buffer(length)
	for pos in range(length-27,-1,-1):
		if tail[pos]!=79 or not (tail[pos+5]&4) or tail.slice(pos,pos+4).get_string_from_ascii()!="OggS": continue
		var end=pos+27+tail[pos+26]
		if end>length: continue
		for i in tail[pos+26]: end+=tail[pos+27+i]
		if end==length: return true
	return false

func scan(folder,extension):
	if not DirAccess.dir_exists_absolute(folder): return
	var directory=DirAccess.open(folder)
	if not directory: return
	for filename in directory.get_files():
		if filename.get_extension().to_lower()!=extension or directory.is_link(filename): continue
		var path=folder.path_join(filename)
		if not valid_header(path):
			skipped+=1
			continue
		var entry=details(filename)
		entry.path=path
		entry.id=FileAccess.get_sha256(path)
		if not lists.has(entry.key): lists[entry.key]=[]
		if not fingerprints.has(entry.id):
			fingerprints[entry.id]=[]
			lists["personal"].append(entry)
		if entry.key not in fingerprints[entry.id]:
			lists[entry.key].append(entry)
			fingerprints[entry.id].append(entry.key)

func refresh(source=source_dir(),personal=PERSONAL):
	lists={"personal":[],"brisa":[]}
	fingerprints.clear()
	skipped=0
	for name in ["ventanas","planos","azotea"]:
		lists.brisa.append({"id":name,"title":name.capitalize(),"path":"res://audio/"+name+".ogg"})
	if OS.has_feature("editor"): scan(source,"ogg")
	scan(PACKED,"track")
	scan(personal,"ogg")
	for key in THEMES:
		if lists.has(key): continue
		lists[key]=lists.brisa.filter(func(song): return song.id==THEMES[key])

static func stream(entry):
	if entry.path.begins_with("res://audio/"): return load(entry.path)
	if not valid_header(entry.path): return null
	var audio=AudioStreamOggVorbis.load_from_buffer(FileAccess.get_file_as_bytes(entry.path))
	if not audio or audio.get_length()<=0: return null
	audio.loop=false
	return audio
