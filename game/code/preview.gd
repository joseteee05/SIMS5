extends Node3D
const Studio=preload("studio.gd")
const Interior=preload("interior.gd")
var overlay=StandardMaterial3D.new()
var selection=-1
var tint=-1

func show_item(k,color):
	selection=k
	tint=color
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var group=Interior.new()
	add_child(group)
	var d=Studio.new(group)
	group.add_item(d,k,Vector3.ZERO,0.,color,true)
	d.flush()
	overlay.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	overlay.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	for item in group.find_children("*","Light3D",true,false): item.visible=false
	for item in group.find_children("*","GeometryInstance3D",true,false):
		item.material_overlay=overlay
		item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func update_choice(choice,affordable):
	visible=not choice.is_empty()
	if not visible: return
	position=choice.pos
	rotation.y=choice.turn
	overlay.albedo_color=Color(.13,.93,.62,.27) if choice.error.is_empty() and affordable else Color(1.,.04,.09,.63)
