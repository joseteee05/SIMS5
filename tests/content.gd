extends SceneTree
# Inventory of the shipped definitions. A count is not certification of feature depth.
const Life=preload("res://code/life.gd")
const D=preload("res://code/data.gd")
const Atlas=preload("res://code/atlas.gd")
const Catalog=preload("res://code/catalog.gd")
const Actor=preload("res://code/actor.gd")
func distinct(entries):
	var result={}
	for entry in entries:
		var label=entry[0] if entry is Array else entry
		var token=Catalog.normalize(label)
		assert(not token.is_empty() and not result.has(token),str(label))
		result[token]=true
	return result.size()
func _init():
	var l=Life.new()
	l.start()
	var plots=0
	var districts=0
	for i in Atlas.WORLDS.size():
		plots+=distinct(Atlas.SITES[i])
		districts+=distinct(Atlas.DISTRICTS[i])
	var housing={}
	for h in l.s.homes:
		var key=Vector2i(h.world,h.lot)
		housing[key]=housing.get(key,0)+1
	var others=0
	for p in l.s.people:
		if p.alive and p.id!=l.s.active: others+=1
	print("WORLDS ",distinct(Atlas.WORLDS)," DISTRICTS ",districts," PLOTS ",plots)
	print("GENERATED_HOUSEHOLDS ",l.s.homes.size()," UNIQUE_ADDRESSES ",housing.size()," NON_ACTIVE ",others)
	var outfits={}
	for fits in Actor.Wardrobe.SUITS:
		distinct(fits)
		for name in fits: outfits[name]=true
	assert(outfits.size()==12)
	print("CATALOG_ENTRIES ",distinct(Catalog.ITEMS)," BASE_MODELS ",distinct(Actor.MODELS)," OUTFITS ",outfits.size()," CUTS ",distinct(Actor.Wardrobe.CUTS))
	print("JOB_DEFINITIONS ",distinct(D.JOBS)," BUSINESS_DEFINITIONS ",distinct(D.FIRMS)," SKILLS ",distinct(D.SKILLS)," SPECIES ",distinct(D.PETS))
	for song in ["ventanas","planos","azotea"]:
		var music=load("res://audio/"+song+".ogg")
		print("MUSIC ",song," ",snappedf(music.get_length(),.01)," s")
	print("INVENTORY_OK")
	quit()
