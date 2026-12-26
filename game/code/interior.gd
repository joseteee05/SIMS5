extends Node3D
const Studio=preload("studio.gd")
const Atlas=preload("atlas.gd")
const HEARTH=Vector3(2.87,.18,-3.69)
const WOOD="996749"
const C="e3dac6"
const IRON="393939"
const Catalog=preload("catalog.gd")
const Apt=preload("apartment.gd")
const ITEMS=Catalog.ITEMS
const COLORS=["347a76","bb6335","e1ceac","3f5264","a56e6b"]
static var finishes={}
var places=[]
var canopy
var full_height=false
func camera_changed(eye):
	var local=to_local(eye)
	var indoor=local.y<2.87 and absf(local.x)<4.156 and local.z<2.26 and local.z> -4.196
	canopy.visible=indoor
	full_height=indoor
func build(world,i,entries):
	position=Atlas.center(i)
	rotation.y=PI if Atlas.face(i)<0 else 0
	canopy=Node3D.new()
	add_child(canopy)
	var top=Studio.new(canopy)
	Apt.upper_walls(top,Atlas.kind(world,i)=="home")
	top.flush()
	canopy.hide()
	var d=Studio.new(self)
	d.put("parquet",Vector3(0,0.12,-1),Vector3(8.65,0.12,6.8),"fff2d6")
	Apt.architecture(d,i,world)
	for a in [-1,1]:
		d.put("plaster",Vector3(a*4.24,0.69,-1),Vector3(0.13,1.06,6.67),C)
		d.put("oak",Vector3(a*4.24,1.23,-1),Vector3(.16,.05,6.74),"e3c3a2")
	if Atlas.kind(world,i)=="home":
		d.put("marble",Vector3(-3.04,0.187,1.14),Vector3(2.27,0.02,2.4),"ffffff")
		d.put("plaster",Vector3(-1.78,1.048,-2.61),Vector3(0.121,1.74,3.54),"dedcd3")
		d.put("plaster",Vector3(-3.36,0.93,-0.21),Vector3(1.69,1.5,0.124),"bed3cd")
		d.put("oak",Vector3(-1.78,1.94,-2.61),Vector3(0.15,0.075,3.55),"fff4d8")
		for sx in [-3.6,-1.7,-0.74,1.0,2.29,3.38]:
			d.b(sx,0.24,-4.19,1.35,0.138,0.1,C)
		var fill=OmniLight3D.new()
		add_child(fill)
		fill.position=Vector3(-1.24,2.72,-1.64)
		fill.omni_range=7
		fill.light_color=Color("ffdea3")
		fill.light_energy=1.38
		fill.light_specular=.22
		for center in [Vector3(1.88,1.864,-.79),Vector3(-3.18,1.864,-1.62)]:
			var lamp=add_light(center,1.4,4.35)
			lamp.reparent(canopy,false)
			lamp.light_color=Color("ffe2b7")
			lamp.light_specular=.2
		var window_light=add_light(Vector3(2.16,2.51,-3.04),1.86,3.9)
		window_light.reparent(canopy,false)
		window_light.light_color=Color("e6f4ff")
		window_light.light_specular=.08
		window_light.shadow_enabled=true
		window_light.shadow_blur=1.8
		d.prop("hanging_picture_frame_01",Vector3(-1.708,1.337,-2.76),PI/2,1.11)
		places.append([12,Vector3(-1.78,.18,-3.39),0.,false])
		places.append([12,Vector3(-1.78,.18,-1.84),0.,false])
		places.append([12,Vector3(-3.43,.18,-.21),PI/2,false])
		places.append([32,Vector3(-1.278,.18,-1.318),.41,false])
		places.append([33,Vector3(3.77,.18,-1.74),-.97,false])
		places.append([25,Vector3(1.88,1.71,-.79),0.,false])
		places.append([25,Vector3(-3.18,1.71,-1.62),0.,false])
		d.prop("potted_plant_01",Vector3(-1.278,.18,-1.318),.41,1.08)
		d.prop("potted_plant_02",Vector3(3.77,.18,-1.74),-.97,1.14)
		d.prop("binder_notebook",Vector3(1.997,.618,.838),-.182,.78)
		d.prop("ceramic_vase_04",Vector3(-2.187,.88,-3.888),.92,.93)
		d.prop("throw_pillows_01",Vector3(2.93,.64,-.317),-.2,.91)
		d.prop("brass_vase_03",Vector3(2.486,.618,.88),.34,.9)
		d.prop("desk_lamp_arm_01",Vector3(-2.35,.88,-3.718),.82,.38)
	var base={
		"home":[[1,-3.26,-2.73],[17,-2.18,-3.83],[0,2.3,-0.41],[15,2.18,0.82],[16,2.16,0.83],[6,HEARTH.x,HEARTH.z],[19,-0.93,-3.77],[8,-3.62,1.54],[9,-2.57,1.79],[7,0.31,-3.49],[12,-1.91,1.43],[5,3.88,-0.43],[18,0.43,0.99],[19,3.72,1.74]],
		"music":[[10,2,-3.8],[10,-2,-3.8],[15,0,-0.45],[0,2.63,-1.7],[0,-2.67,-1.7],[5,-3.8,-3.2],[5,3.8,-3.2]],
		"food":[[6,2.67,-3.6],[6,0.66,-3.6],[2,-2.66,-1.7],[2,2.29,0.44],[2,-2.6,1.1],[4,-0.2,-2.8],[11,-2.65,-4]],
		"work":[[7,2.75,-1.22],[7,0,-1.22],[7,-2.75,-1.22],[11,0,-3.85],[4,3.5,-3.7],[4,-3.5,-3.7]],
		"study":[[11,-2.58,-3.87],[11,0,-3.87],[11,2.58,-3.87],[7,-2,-1],[7,2,-1],[0,1,1.5]]}
	for row in base.get(Atlas.kind(world,i),[]):
		add_item(d,row[0],Vector3(row[1],0.18,row[2]),0,i%5)
	for entry in entries: add_item(d,entry.kind,entry.pos,entry.turn,entry.color,true)
	d.flush()
func add_item(d,k,v,turn,color,user_piece=false):
	var c=COLORS[color]
	d.origin=Transform3D(Basis(Vector3.UP,turn),v)
	places.append([k,v,turn,user_piece])
	if k>=24:
		var obj=d.prop(ITEMS[k][8],Vector3.ZERO)
		if user_piece: tint_model(obj,c)
		if k in [25,36]:
			add_light(v+Vector3.UP*(.16 if k==25 else -1.32),2.2,3.8)
		return
	var previous=get_child_count()
	match k:
		0:
			d.prop("sofa_03",Vector3.ZERO,0,0.98)
		1: Apt.bedroom(d,c if user_piece else "93babc")
		2: d.prop("outdoor_table_chair_set_01",Vector3.ZERO,PI/2,1.2)
		3: d.prop("painted_wooden_chair_01",Vector3.ZERO)
		4:
			d.prop("planter_box_03",Vector3.ZERO)
			d.flowers(0,0.9,0,1.0,c)
		5:
			d.pole(0,0.82,0,0.049,1.64,IRON)
			d.pole(0,1.53,0,0.57,0.42,C,"taper")
			var light=OmniLight3D.new()
			add_child(light)
			light.position=v+Vector3.UP*1.3
			light.light_color=Color("ffce93")
			light.omni_range=3
		6: Apt.kitchen(d)
		7:
			d.prop("painted_wooden_table",Vector3.ZERO,0,0.77)
			d.prop("modern_arm_chair_01",Vector3(0,0,0.82),PI,0.87)
			d.prop("classic_laptop",Vector3(0,0.75,0),0,0.75)
			d.prop("desk_lamp_arm_01",Vector3(-0.67,0.78,-0.23),0.7,0.64)
		8:
			d.b(0,0.08,0,0.95,0.16,0.95,C)
			d.put("pane",Vector3(-0.45,1.05,0),Vector3(0.04,2,0.93),C)
			d.pole(0,1.09,-0.41,0.058,2.18,IRON)
			d.pole(0,2.12,-0.25,0.36,0.1,IRON)
		9:
			d.b(0,0.52,-0.28,0.51,0.82,0.29,C)
			d.o(0,0.32,0.045,0.58,0.5,0.73,C)
			d.o(0,0.54,0.1,0.46,0.06,0.51,IRON)
		10:
			d.b(0,0.61,0,0.41,1.22,0.46,IRON)
			for y in [0.33,0.91]: d.o(0,y,0.231,0.32,0.32,0.073,c)
		11:
			d.put("oak",Vector3(0,1.17,0),Vector3(1.75,2.34,0.41),"fef7df")
			for shelf in 5:
				for book in 16: d.b(book*0.098-0.73,shelf*0.431+0.29,0.21,0.087,d.rnd(0.24,0.38),0.21,d.choose(COLORS))
		12:d.put("plaster",Vector3(0,1.44,0),Vector3(0.14,2.88,1.98),c)
		13:d.put("pane",Vector3(0,1.41,0),Vector3(0.18,1.3,1.6),c)
		14:d.pole(0,1.42,0,0.36,2.84,c)
		15:d.put("rug",Vector3(0,0.018,0),Vector3(2.65,0.035,1.79),"f4eadc")
		16:
			d.prop("modern_coffee_table_01",Vector3(0,0.047,0),PI/2)
			d.prop("potted_plant_04",Vector3(-.315,.438,-.04),0,.76)
		17:d.prop("ClassicNightstand_01",Vector3.ZERO)
		18:d.prop("modern_arm_chair_01",Vector3.ZERO,2.13)
		19:d.prop("potted_plant_04",Vector3.ZERO,0,1.69)
		20:d.prop("vintage_day_bed",Vector3.ZERO)
		21:d.prop("electric_stove",Vector3.ZERO)
		22:d.prop("classic_laptop",Vector3.ZERO)
		23:d.prop("desk_lamp_arm_01",Vector3.ZERO)
	if user_piece:
		for j in range(previous,get_child_count()):
			var child=get_child(j)
			if not child is Light3D: tint_model(child,c)
	if k==23: add_light(v+Vector3.UP*.43,1.1,1.8)

func add_light(at,energy,reach):
	var lamp=OmniLight3D.new()
	add_child(lamp)
	lamp.position=at
	lamp.light_color=Color("ffcc8d")
	lamp.omni_range=reach
	lamp.light_energy=energy
	return lamp
func tint_model(item,color):
	for part in item.find_children("*","MeshInstance3D",true,false):
		for n in part.mesh.get_surface_count():
			var base=part.mesh.surface_get_material(n)
			if not base is StandardMaterial3D: continue
			var key=str(base.get_instance_id())+"/"+color
			if not finishes.has(key):
				var mat=base.duplicate()
				mat.albedo_color=mat.albedo_color.lerp(Color(color),.41)
				finishes[key]=mat
			part.set_surface_override_material(n,finishes[key])
