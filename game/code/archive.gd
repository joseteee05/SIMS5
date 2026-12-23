extends RefCounted
const ROOT="user://partidas/"
static func file(i):
	return ROOT+str(i)+".save"
static func read(path):
	if not FileAccess.file_exists(path): return {}
	var f=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()<40: return {}
	if f.get_32()!=0x42525332: return {}
	var digest=f.get_buffer(32)
	var data=f.get_buffer(f.get_length()-36)
	var ctx=HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(data)
	if ctx.finish()!=digest: return {}
	var slot=bytes_to_var(data)
	if typeof(slot)!=TYPE_DICTIONARY or not slot.has("state"): return {}
	var state=slot.state
	if state.get("version",0)==1:
		state.history=[]
		state.holiday={}
		state.version=2
	if state.version!=2 or state.people.is_empty(): return {}
	return slot
static func load_slot(i):
	for ext in ["",".tmp",".bak"]:
		var slot=read(file(i)+ext)
		if slot:
			slot.recovered=ext!=""
			return slot
	return {}
static func save(i,state,title):
	var base=ProjectSettings.globalize_path(file(i))
	DirAccess.make_dir_recursive_absolute(base.get_base_dir())
	var f=FileAccess.open(base+".tmp",FileAccess.WRITE)
	if not f: return false
	var data=var_to_bytes({"state":state,"title":title,"date":Time.get_datetime_string_from_system(false,true)})
	var ctx=HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(data)
	f.store_32(0x42525332)
	f.store_buffer(ctx.finish())
	f.store_buffer(data)
	f.close()
	if not read(base+".tmp"): return false
	if read(base):
		if DirAccess.rename_absolute(base,base+".bak")!=OK: return false
	return DirAccess.rename_absolute(base+".tmp",base)==OK
static func remove(i):
	for ext in ["",".bak",".tmp"]:
		var path=ProjectSettings.globalize_path(file(i)+ext)
		if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
