extends SceneTree
const Actor=preload("res://code/actor.gd")
const Life=preload("res://code/life.gd")
func _init():
	call_deferred("test")
func test():
	var l=Life.new()
	l.start()
	for i in 4:
		var character=Actor.new()
		root.add_child(character)
		var data=l.player().duplicate(true)
		data.style=i
		character.dress(data)
		assert(character.rig and character.face)
		assert(character.face.mesh.get_blend_shape_count()==9)
		var materials={}
		for j in character.face.mesh.get_surface_count():
			var mat=character.face.get_active_material(j)
			materials[character.face.mesh.surface_get_material(j).resource_name]=mat
		assert(materials.face is ShaderMaterial)
		assert(materials.face.shader == preload("res://art/complexion.gdshader"))
		assert(materials.face.get_shader_parameter("skin_map") != null)
		var portrait=Actor.new()
		root.add_child(portrait)
		portrait.dress(data,false)
		for surface in portrait.face.mesh.get_surface_count():
			if portrait.face.mesh.surface_get_material(surface).resource_name=="face":
				assert(portrait.face.get_active_material(surface).shader==preload("res://art/portrait_skin.gdshader"))
		portrait.free()
		var clothing={}
		for part in character.find_children("*","MeshInstance3D",true,false):
			for surface in part.mesh.get_surface_count():
				clothing[part.mesh.surface_get_material(surface).resource_name]=part.get_active_material(surface)
		assert(clothing["hair"+str(i)].get_shader_parameter("strands")!=null)
		if i==1:
			assert(clothing.locks.get_shader_parameter("sculpted"))
			assert(clothing.cloth0.shader==preload("res://art/knit.gdshader"))
		assert(materials.has("cornea") and materials.has("eyes"))
		assert(materials.cornea.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED and materials.cornea.albedo_color.a<.1)
		assert(materials.eyes is ShaderMaterial and materials.eyes.get_shader_parameter("iris")!=null)
		for key in Actor.FEATURES+["Smile","Blink","Speech","Brow"]:
			var n=character.face.find_blend_shape_by_name(key)
			assert(n>=0)
			character.shape(key,.54)
			assert(is_equal_approx(character.face.get_blend_shape_value(n),.54))
		character.animate(.12,false,"Dormir")
		var blink=character.face.find_blend_shape_by_name("Blink")
		assert(character.face.get_blend_shape_value(blink)>.9)
		character.animate(.3,false,"Conversar")
		assert(character.face.get_blend_shape_value(blink)<.1)
		character.animate(.12,false,"Cocinar")
		assert(character.utensils.visible and character.utensils.handle.transform.is_finite())
		var hand=character.hand_point("_l")
		var spoon=character.utensils.handle.transform
		assert((spoon.origin+spoon.basis.y*.5).distance_to(hand)<.087)
		character.animate(.15,true,"Cocinar")
		assert(not character.utensils.visible)
		character.free()
		print("FACE_OK ",i)
	Actor.materials.clear()
	Actor.templates.clear()
	print("EXPRESSION_OK")
	quit()
