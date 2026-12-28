extends Node3D
# Positive X is the front. Wheel pivots are in model space, not on the road.
const SALOON=preload("res://art/props/berlina.glb")
const TAXI=preload("res://art/props/taxi.glb")
const RADIUS=.361
var wheels=[]
var cab=false

func build(lighting,color,is_taxi):
	cab=is_taxi
	var body=(TAXI if cab else SALOON).instantiate()
	add_child(body)
	for part in body.find_children("*","MeshInstance3D",true,false):
		if part.name.begins_with("Wheel"):
			wheels.append(part)
		for i in part.mesh.get_surface_count():
			var base=part.mesh.surface_get_material(i)
			if not base: continue
			var mat=null
			match base.resource_name:
				"paint": mat=lighting.finish(color)
				"glass": mat=lighting.finish("glass")
				"lamp": mat=lighting.head
				"tail": mat=lighting.tail
				"dispatch": mat=lighting.sign_lamp
			if mat: part.set_surface_override_material(i,mat)
	var shade=MeshInstance3D.new()
	shade.mesh=lighting.contacts[int(cab)]
	shade.position.y=.019
	shade.layers=2
	shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shade.visibility_range_end=43.
	add_child(shade)
	lighting.beam(self,2.44 if cab else 2.21)

func roll(metres):
	for wheel in wheels:
		wheel.rotation.z=wrapf(wheel.rotation.z-metres/RADIUS,-PI,PI)
