extends Node3D
const Studio=preload("studio.gd")
const Atlas=preload("atlas.gd")
const WOOD="996749"
const C="e3dac6"
const IRON="393939"
const ITEMS=[
	["Sofá",420,"Descansar"],["Cama",580,"Dormir"],["Mesa",175,"Comer"],["Silla",58,"Descansar"],
	["Jardinera",83,"Meditar"],["Lámpara",90,"Descansar"],["Cocina",625,"Cocinar"],
	["Escritorio",345,"Estudiar"],["Ducha",480,"Ducharse"],["Inodoro",210,"Usar el baño"],["Altavoz",170,"Bailar"],
	["Estantería",190,"Estudiar"],["Pared",37,""],["Ventana",95,""],["Columna",46,""],["Alfombra",64,"Meditar"],
	["Mesa de centro",147,"Descansar"],["Mesilla",90,"Descansar"],["Butaca",172,"Descansar"],["Maceta",55,"Meditar"],
	["Diván",315,"Dormir"],["Horno",515,"Cocinar"],["Ordenador portátil",610,"Estudiar"],["Lámpara de mesa",110,"Estudiar"]]
const COLORS=["347a76","bb6335","e1ceac","3f5264","a56e6b"]
var places=[]
var saved=[]
func build(world,i,entries):
	position=Atlas.center(i)
	rotation.y=PI if Atlas.face(i)<0 else 0
	var d=Studio.new(self)
	d.put("parquet",Vector3(0,0.12,-1),Vector3(8.65,0.12,6.8),"fff2d6")
	d.put("plaster",Vector3(0,1.52,-4.34),Vector3(8.6,2.77,0.16),"e3d6c6")
	for a in [-1,1]:
		d.put("plaster",Vector3(a*4.24,0.69,-1),Vector3(0.13,1.06,6.67),C)
		d.b(a*4.24,1.23,-1,0.16,0.05,6.74,WOOD)
		d.b(a*1.98,1.77,-4.24,1.86,1.69,0.1,WOOD)
		d.put("glass",Vector3(a*1.98,1.77,-4.15),Vector3(1.7,1.58,0.1),C)
		d.b(a*1.98,1.77,-4.06,0.05,1.62,0.06,C)
		d.b(a*1.98,1.77,-4.06,1.71,0.056,0.06,C)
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
		fill.light_energy=2.15
	var base={
		"home":[[1,-3.26,-2.83],[17,-2.18,-3.83],[0,2.3,-0.41],[15,2.18,0.82],[16,2.16,0.83],[6,2.87,-3.69],[19,-0.93,-3.77],[8,-3.62,1.54],[9,-2.57,1.79],[7,0.38,-3.49],[12,-1.91,1.43],[5,3.88,-0.43],[18,0.43,0.99],[19,3.89,-1.53]],
		"music":[[10,2,-3.8],[10,-2,-3.8],[15,0,-0.45],[0,2.63,-1.7],[0,-2.67,-1.7],[5,-3.8,-3.2],[5,3.8,-3.2]],
		"food":[[6,2.67,-3.6],[6,0.66,-3.6],[2,-2.66,-1.7],[2,2.29,0.44],[2,-2.6,1.1],[4,-0.2,-2.8],[11,-2.65,-4]],
		"work":[[7,2.75,-1.22],[7,0,-1.22],[7,-2.75,-1.22],[11,0,-3.85],[4,3.5,-3.7],[4,-3.5,-3.7]],
		"study":[[11,-2.58,-3.87],[11,0,-3.87],[11,2.58,-3.87],[7,-2,-1],[7,2,-1],[0,1,1.5]]}
	for row in base.get(Atlas.kind(world,i),[]):
		add_item(d,row[0],Vector3(row[1],0.18,row[2]),0,i%5)
	for entry in entries: add_item(d,entry.kind,entry.pos,entry.turn,entry.color)
	d.flush()
func add_item(d,k,v,turn,color):
	var c=COLORS[color]
	d.origin=Transform3D(Basis(Vector3.UP,turn),v)
	places.append([k,v])
	match k:
		0:
			d.prop("sofa_03",Vector3.ZERO,0,0.98)
		1:
			d.put("oak",Vector3(0,0.26,0),Vector3(1.56,0.29,2.28),"ffffff")
			d.put("oak",Vector3(0,0.6,-1.14),Vector3(1.67,1.18,0.11),"fffdf7")
			d.put("linen",Vector3(0,0.45,0),Vector3(1.54,0.21,2.18),"fff8e4")
			d.put("linen",Vector3(0,0.61,0.33),Vector3(1.64,0.16,1.61),"86aca4")
			d.put("linen",Vector3(0,0.69,0.86),Vector3(1.65,0.067,0.52),"f2dcbc")
			for a in [-1,1]:
				d.o(a*0.36,0.68,-0.79,0.687,0.19,0.54,"eee8db")
				d.o(a*0.31,0.75,-0.49,0.51,0.16,0.361,"caa882")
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
		6:
			d.prop("electric_stove",Vector3(0,0,0),0,1.09)
			for a in [-1,1]:
				d.put("oak",Vector3(a*0.667,0.45,0),Vector3(0.76,0.89,0.63),"ffddc6")
				d.put("marble",Vector3(a*0.667,0.92,0),Vector3(0.8,0.065,0.66),"f2efeb")
				for j in 3:
					d.b(a*0.667,0.27+j*0.26,0.33,0.23,0.023,0.06,IRON)
					d.b(a*0.667,0.13+j*0.26,0.319,0.73,0.008,0.01,IRON)
			d.prop("potted_plant_04",Vector3(0.72,0.95,0),0,0.64)
		7:
			d.prop("painted_wooden_table",Vector3.ZERO,0,0.77)
			d.prop("modern_arm_chair_01",Vector3(0,0,0.82),PI,0.87)
			d.prop("classic_laptop",Vector3(0,0.75,0),0,0.75)
			d.prop("desk_lamp_arm_01",Vector3(-0.67,0.78,-0.23),0.7,0.64)
		8:
			d.b(0,0.08,0,0.95,0.16,0.95,C)
			d.put("glass",Vector3(-0.45,1.05,0),Vector3(0.04,2,0.93),C)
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
		13:d.put("glass",Vector3(0,1.41,0),Vector3(0.18,1.3,1.6),c)
		14:d.pole(0,1.42,0,0.36,2.84,c)
		15:d.put("rug",Vector3(0,0.018,0),Vector3(2.65,0.035,1.79),"f4eadc")
		16:
			d.prop("modern_coffee_table_01",Vector3(0,0.047,0),PI/2)
			d.prop("potted_plant_04",Vector3(0,0.455,0),0,0.63)
		17:d.prop("ClassicNightstand_01",Vector3.ZERO)
		18:d.prop("modern_arm_chair_01",Vector3.ZERO,2.13)
		19:d.prop("potted_plant_04",Vector3.ZERO,0,1.69)
		20:d.prop("vintage_day_bed",Vector3.ZERO)
		21:d.prop("electric_stove",Vector3.ZERO)
		22:d.prop("classic_laptop",Vector3.ZERO)
		23:d.prop("desk_lamp_arm_01",Vector3.ZERO)
