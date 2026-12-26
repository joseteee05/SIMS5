extends Node3D
# The LCD is recessed behind the laptop frame. Keep the screen in the laptop's local coordinates.
static var page
var progress
var glow

static func notes():
	if page: return page
	var im=Image.create_empty(448,366,false,Image.FORMAT_RGBA8)
	im.fill(Color("d6e5ec"))
	im.fill_rect(Rect2i(0,0,448,40),Color("16455d"))
	for i in 3: im.fill_rect(Rect2i(13+18*i,15,10,10),Color(["f99475","ffdb80","5ae5bd"][i]))
	im.fill_rect(Rect2i(0,40,78,326),Color("206079"))
	for i in 6:
		im.fill_rect(Rect2i(12,65+i*32,51 if i%2 else 43,8),Color("a7dccf" if i else "ffda84"))
	im.fill_rect(Rect2i(99,55,329,275),Color("fbfff7"))
	im.fill_rect(Rect2i(118,75,169,15),Color("234467"))
	for i in 3: im.fill_rect(Rect2i(118,107+i*15,283-i*i*21,6),Color("7297a9"))
	for i in 7:
		var h=[36,60,45,79,64,96,112][i]
		im.fill_rect(Rect2i(125+40*i,281-h,26,h),Color("1a9e97" if i<6 else "ed995e"))
	im.fill_rect(Rect2i(115,283,294,4),Color("35627e"))
	im.fill_rect(Rect2i(118,302,186,7),Color("7297a9"))
	im.generate_mipmaps()
	page=ImageTexture.create_from_image(im)
	return page

func panel(size,at,tint,texture=null):
	var m=MeshInstance3D.new()
	m.mesh=QuadMesh.new()
	m.mesh.size=size
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color(tint)
	mat.albedo_texture=texture
	m.material_override=mat
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	m.position=at
	return m

func _init():
	panel(Vector2(.448,.366),Vector3(0,.3295,-.202),"ffffff",notes())
	progress=panel(Vector2(.448,.014),Vector3(0,.154,-.201),"17e2bc")
	glow=OmniLight3D.new()
	add_child(glow)
	glow.position=Vector3(0,.324,-.11)
	glow.light_color=Color("c4efff")
	glow.omni_range=1.35
	glow.light_specular=.18
	glow.light_energy=.109
	hide()

func study(fraction):
	visible=fraction>=0.
	if visible:
		progress.scale.x=clampf(fraction,.01,1.)
		progress.position.x=(progress.scale.x-1.)*.224
