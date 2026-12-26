extends RefCounted
const Cloth=preload("textiles.gd")
const TRIM="ede3d2"
const SILL="e2c7a6"
const METAL="272b2c"
static func architecture(d,i,world):
	var tint=["ebe3d5","ffedce","c4cbd0","e4e6d9","d5c7b9","ffefda"][world]
	var window_z=-4.315
	# Separate piers and lintels let direct sunlight pass through the glazing.
	for part in [[-3.63,1.34],[0.,2.],[3.63,1.34]]:
		d.put("plaster",Vector3(part[0],1.54,window_z),Vector3(part[1],2.74,.19),tint)
	for x in [-1.98,1.98]:
		d.put("plaster",Vector3(x,.548,window_z),Vector3(1.96,.736,.19),tint)
		d.put("plaster",Vector3(x,2.753,window_z),Vector3(1.96,.314,.19),tint)
		d.put("pane",Vector3(x,1.753,window_z),Vector3(1.9,1.67,.008),"e0efff")
		for sx in [-.94,0.,.94]:
			d.b(x+sx,1.75,window_z, .061 if sx==0 else .085,1.69,.195,METAL)
		for y in [.938,2.147,2.56]:
			d.b(x,y,window_z,1.96,.056,.205,METAL)
		d.put("oak",Vector3(x,.9,-4.21),Vector3(2.07,.062,.36),SILL)
		d.b(x,2.69,-4.03,2.42,.032,.039,"604c36")
		for a in [-1,1]:
			var anchor=x+a*1.012
			d.o(x+a*1.222,2.69,-4.029,.064,.065,.065,"ad8954")
			d.b(anchor,2.69,-4.145,.04,.04,.24,"75634c")
			Cloth.place(d,"curtain",Vector3(anchor,2.67,-4.032),"fff8e6" if i%2 else "e5dfce")
	d.b(0,.248,-4.183,8.48,.146,.072,TRIM)
	d.b(0,.331,-4.181,8.48,.021,.082,TRIM)
	d.b(0,2.863,-4.184,8.5,.087,.11,TRIM)
	for a in [-1,1]:
		d.b(a*4.144,.248,-1,.063,.137,6.65,TRIM)
		d.b(a*4.144,.32,-1,.068,.018,6.65,TRIM)
	# Slim shelf with hardware, plants and a framed print over the work area.
	d.put("oak",Vector3(.06,1.998,-4.092),Vector3(1.42,.047,.236),"f1d0ad")
	for a in [-1,1]:
		d.b(a*.51,1.90,-4.104,.025,.17,.025,METAL)
		d.b(a*.51,1.96,-4.08,.025,.032,.24,METAL)
	d.prop("potted_plant_04",Vector3(-.44,2.021,-4.078),0,.92)
	d.prop("ceramic_vase_04",Vector3(.47,2.022,-4.097),PI,.97)
	d.prop("standing_picture_frame_01",Vector3(.078,2.022,-4.077),PI/2,.87)
	d.prop("wall_clock",Vector3(.08,2.48,-4.19),0,1.18)

static func bedroom(d,color):
	d.put("oak",Vector3(0,.269,0),Vector3(1.56,.29,2.28),"f2d4b8")
	d.put("oak",Vector3(0,.62,-1.14),Vector3(1.67,1.2,.11),"f4d0ad")
	for j in 17:
		d.put("oak",Vector3((j-8)*.094,.777,-1.072),Vector3(.079,.856,.027),"d2ae86")
	d.put("linen",Vector3(0,.461,0),Vector3(1.52,.243,2.18),"fff8f1")
	var quilt=Cloth.place(d,"quilt",Vector3.ZERO,color)
	var decor=d.prop("throw_pillows_01",Vector3(-.053,.57,-.809),0,1.16)
	var pillows=[]
	for x in [-.343,.343]:
		var pillow=Cloth.place(d,"pillow",Vector3(x,.649,-.76),"fff1db")
		pillow.hide()
		pillows.append(pillow)
	for a in [-1,1]:
		for z in [-.88,.88]: d.pole(a*.655,.076,z,.11,.152,METAL)

	return {"quilt":quilt,"decor":decor,"pillows":pillows,"mask":0}

static func kitchen(d):
	d.prop("electric_stove",Vector3.ZERO,0,1.09)
	for a in [-1,1]:
		var x=a*.67
		d.put("oak",Vector3(x,.47,0),Vector3(.76,.87,.65),"e6cbac")
		d.b(x,.071,0,.68,.141,.56,"45382e")
		d.put("marble",Vector3(x,.926,0),Vector3(.805,.061,.705),"fff5e3")
		for j in 3:
			d.put("oak",Vector3(x,.229+j*.265,.346),Vector3(.746,.252,.04),"f0e2d4")
			d.b(x,.312+j*.265,.397,.296,.019,.021,METAL)
			for k in [-1,1]: d.b(x+k*.124,.312+j*.265,.379,.014,.017,.041,METAL)
	d.prop("brass_pot_01",Vector3(.119,.965,-.13),.04,.78)
	d.prop("brass_pan_01",Vector3(-.132,.96,.121),-1.04,.82)
	d.prop("vintage_electric_kettle",Vector3(.713,.958,-.13),-1.39)
	d.prop("wooden_bowl_02",Vector3(.746,.96,.142),0,1.2)
	d.prop("potted_plant_04",Vector3(-.78,.96,-.118),0,1.08)

# Kept independent of the lower walls so that a high camera can see the floor plan.
static func upper_walls(d,home):
	for side in [-1,1]:
		var color="c5d6cd" if side<0 and home else "f3e7d6"
		d.put("plaster",Vector3(side*4.24,2.079,-1.),Vector3(.13,1.66,6.67),color)
		d.b(side*4.147,2.84,-1.,.092,.147,6.7,TRIM)
		d.b(side*4.115,2.788,-1.,.028,.03,6.7,"c7bead")
	d.put("plaster",Vector3(0,2.99,-1.),Vector3(8.67,.17,6.79),"f4f1ed")
	# Opening for the entrance, door leaf and jambs.
	for side in [-1,1]:
		d.put("plaster",Vector3(side*2.39,1.54,2.34),Vector3(3.77,2.74,.116),"f4e3d3")
		d.put("oak",Vector3(side*.5,1.263,2.265),Vector3(.097,2.186,.15),"ffead8")
		d.b(side*2.39,.246,2.243,3.8,.14,.08,TRIM)
	d.put("plaster",Vector3(0,2.63,2.34),Vector3(1.02,.566,.116),"e3d5c1")
	d.put("oak",Vector3(0,2.316,2.266),Vector3(1.089,.112,.166),"ffead8")
	d.put("oak",Vector3(0,1.23,2.324),Vector3(.947,2.089,.06),"edc498")
	d.o(-.364,1.183,2.231,.09,.09,.112,"c79141")
	if not home: return
	d.put("plaster",Vector3(-1.78,2.44,-2.61),Vector3(.121,.935,3.54),"dedcd3")
	d.put("plaster",Vector3(-3.36,2.293,-.21),Vector3(1.69,1.225,.124),"bed3cd")
	d.prop("hanging_picture_frame_01",Vector3(-4.155,1.91,-2.59),PI/2,1.21)
	d.prop("ornate_mirror_01",Vector3(4.151,1.91,.094),-PI/2,1.29)
	d.prop("modern_ceiling_lamp_01",Vector3(1.88,1.717,-.79))
	d.prop("modern_ceiling_lamp_01",Vector3(-3.18,1.717,-1.62))
	for y in [1.71,2.29]:
		d.put("oak",Vector3(4.001,y,-3.04),Vector3(.346,.052,1.83),"f7e1bc")
		for z in [-3.61,-2.47]:
			d.b(4.144,y-.101,z,.054,.21,.03,METAL)
			d.b(4.021,y-.051,z,.304,.031,.03,METAL)
	d.prop("wine_bottles_01",Vector3(4.02,1.739,-3.76),-PI/2,.95)
	d.prop("potted_plant_04",Vector3(3.976,1.739,-2.466),1.6,1.26)
	d.prop("brass_vase_03",Vector3(3.964,2.32,-3.333),.31,1.15)
	d.prop("ceramic_vase_04",Vector3(4.016,2.32,-3.608),-.22,1.)
	d.prop("wooden_bowl_02",Vector3(3.992,2.32,-2.577),PI,1.82)
