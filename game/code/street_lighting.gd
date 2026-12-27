extends RefCounted

var glass=StandardMaterial3D.new()
var halo=QuadMesh.new()
var head=ShaderMaterial.new()
var tail=ShaderMaterial.new()
var beams=[]

func _init():
	glass.emission_enabled=true
	glass.emission=Color("ffbf64")
	glass.albedo_color=Color("b1abab")
	glass.roughness=.24
	glass.metallic=.55
	glass.emission_energy_multiplier=0.
	halo.size=Vector2(2.42,2.42)
	halo.material=ShaderMaterial.new()
	halo.material.shader=preload("res://art/halo.gdshader")
	head.shader=preload("res://art/traffic_lens.gdshader")
	tail.shader=head.shader
	tail.set_shader_parameter("rear",true)

func lamp(parent):
	for part in parent.find_children("*","MeshInstance3D",true,false):
		for n in part.mesh.get_surface_count():
			var base=part.mesh.surface_get_material(n)
			if base and base.resource_name.ends_with("_glass"): part.set_surface_override_material(n,glass)
	var glow=MeshInstance3D.new()
	glow.mesh=halo
	glow.position=Vector3.UP*3.32
	glow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glow.visibility_range_end=46.
	parent.add_child(glow)

func beam(parent):
	var light=SpotLight3D.new()
	light.position=Vector3(2.21,.69,0.)
	light.rotation=Vector3(-.2,-PI*.5,0.)
	light.spot_range=9.8
	light.spot_angle=31
	light.spot_attenuation=1.5
	light.light_color=Color("ffefda")
	light.distance_fade_enabled=true
	light.distance_fade_begin=18.
	light.distance_fade_length=7.
	parent.add_child(light)
	beams.append(light)

func update(strength,fog,quality):
	glass.emission_energy_multiplier=strength*2.9
	halo.material.set_shader_parameter("intensity",strength*(.94+.88*fog))
	var power=maxf(strength,fog*.72)
	head.set_shader_parameter("lamps",power)
	tail.set_shader_parameter("lamps",power)
	for light in beams:
		light.visible=quality>0 and power>.09
		light.light_energy=power*8.6
