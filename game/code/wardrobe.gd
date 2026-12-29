extends RefCounted

# Indices are serialized. A saved look points to geometry, a shoe finish and a dye.
const CUTS=["Corto con flequillo","Largo con ondas","Corto clásico","Melena recta","Bob con raya","Trenza","Coleta","Afro","Corto texturizado","Corte al ras"]
const SUITS=[
	["Camisa azul y vaqueros","Sudadera deportiva","Camisa de rayas","Camiseta azul","Chaqueta y vaqueros","Camiseta blanca","Traje y corbata","Peto de trabajo"],
	["Camiseta y vaqueros","Conjunto de verano","Blusa y falda","Camiseta deportiva","Chaqueta y vaqueros"]]
const SHOES=["Marrón · calcetín claro","Senderismo · gris","Bota negra","Negro · calcetín gris","Senderismo · blanco","Senderismo · azul"]
const IRIS=["809558","3c796c","99603c","5682a3","493628","6c797e","493e31","96774e"]
const OCCASIONS=["Diario","Formal","Deporte","Pijama","Fiesta","Playa","Trabajo","Invierno","Verano","Ceremonia","Universidad"]
const WALK=["Natural","Tranquilo","Enérgico"]
const DEFAULT_SHOE=[2,0,4,3]
const KEYS=["cut","suit","shoe","iris","freckles","gait","occasion","looks"]

static func suit(p):
	return clampi(p.get("suit",p.style>>1),0,SUITS[p.style%2].size()-1)

static func cut(p):
	return clampi(p.get("cut",p.style),0,CUTS.size()-1)

static func shoe(p):
	return clampi(p.get("shoe",DEFAULT_SHOE[p.style]),0,SHOES.size()-1)

static func iris(p):
	return clampi(p.get("iris",p.style),0,IRIS.size()-1)

static func prepare(p):
	p.suit=suit(p)
	p.cut=cut(p)
	p.shoe=shoe(p)
	p.iris=iris(p)
	p.freckles=clampf(p.get("freckles",0.),0.,1.)
	p.gait=clampi(p.get("gait",0),0,WALK.size()-1)
	p.occasion=clampi(p.get("occasion",0),0,OCCASIONS.size()-1)
	if not p.has("looks"): p.looks={}

static func save_look(p):
	p.looks[p.occasion]=[p.suit,p.shoe,p.shirt,p.style%2]

static func wear(p,occasion):
	save_look(p)
	p.occasion=occasion
	if p.looks.has(occasion):
		var look=p.looks[occasion]
		p.suit=look[0] if look[3]==p.style%2 else p.style>>1
		p.shoe=look[1]
		p.shirt=look[2]
	elif occasion==7:
		p.suit=4
		p.shoe=2
	elif occasion==8:
		p.suit=1 if p.style%2 else 5
		p.shoe=0
	elif occasion in [1,9]:
		p.suit=2 if p.style%2 else 6
		p.shoe=3
		p.shirt=5
	elif occasion==2:
		p.suit=3 if p.style%2 else 4
		p.shoe=4
		p.shirt=0

# The two body fits share a jacket design. The activity doesn't overwrite a saved look.
static func auto_coat(p,active,season):
	return season==3 and p.world not in [1,5] and p.id!=active and p.get("looks",{}).is_empty()

static func for_season(p,active,season):
	if not auto_coat(p,active,season): return p
	var dressed=p.duplicate()
	dressed.occasion=7
	dressed.suit=4
	dressed.shoe=2
	return dressed

# Long tips used to rotate rigidly with the skull. Transfer the lower
# strands progressively onto the upper back, once per cached haircut.
static func drape(piece,rig):
	var spine=-1
	for i in piece.skin.get_bind_count():
		if piece.skin.get_bind_name(i)=="spine_03": spine=i
	if spine<0: return piece.mesh
	var base=rig.get_bone_global_rest(rig.find_bone("head")).origin.y
	var fitted=ArrayMesh.new()
	for i in piece.mesh.get_surface_count():
		var a=piece.mesh.surface_get_arrays(i)
		var points=a[Mesh.ARRAY_VERTEX]
		var weights=a[Mesh.ARRAY_WEIGHTS]
		var bones=a[Mesh.ARRAY_BONES]
		for k in points.size():
			var blend=.89*smoothstep(.04,.31,base-points[k].y)
			if blend==0. or weights[k*4]<.999: continue
			bones[k*4+1]=spine
			weights[k*4]=1.-blend
			weights[k*4+1]=blend
		a[Mesh.ARRAY_WEIGHTS]=weights
		a[Mesh.ARRAY_BONES]=bones
		fitted.add_surface_from_arrays(piece.mesh.surface_get_primitive_type(i),a)
		fitted.surface_set_material(i,piece.mesh.surface_get_material(i))
	return fitted

# Only the three selected meshes enter the scene. Bind them to the same skeleton as the face.
static func mount(rig,p,cache):
	var key="closet_"+("female" if p.style%2 else "male")
	if not cache.has(key):
		var source=load("res://art/people/"+key+".gltf").instantiate()
		var items={}
		for part in source.find_children("*","MeshInstance3D",true,false):
			var mesh=part.mesh
			if part.name in ["Cut1","Cut5","Cut6"]: mesh=drape(part,rig)
			if key=="closet_female" and part.name=="Suit2": mesh=preload("skirt.gd").fit(part)
			items[String(part.name)]=mesh
		cache[key]=items
		source.free()
	var head=rig.find_children("*","MeshInstance3D",true,false)[0]
	for id in ["Suit"+str(suit(p)),"Cut"+str(cut(p)),"Foot"+str(shoe(p))]:
		var piece=MeshInstance3D.new()
		piece.name=id
		piece.mesh=cache[key][id]
		piece.skin=head.skin
		piece.skeleton=NodePath("..")
		rig.add_child(piece)
