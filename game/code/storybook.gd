extends Node3D
# A board book. Each leaf has a printed recto and verso, with its hinge
# at the spine so both illustrations travel with the page as it turns.
const Studio=preload("studio.gd")
const FONT=preload("res://art/OutfitSemi.ttf")
const LINES=[
	"La luna y el faro","Se hizo de noche.",
	"Una barca se perdió.","La luna pintó un camino.",
	"El faro guiñó un ojo.","Y la barca volvió a casa."]
const CREAM="fff2cd"
const INK="142e51"
const GOLD="ffcc64"
var leaves=[]
var opening=0
var turn=0.

func setup():
	var d=Studio.new(self)
	d.b(0,0,-.013,.519,.306,.02,"1c6367")
	d.b(0,0,-.022,.028,.308,.011,"e7ac54")
	for side in [-1,1]:
		d.o(side*.127,.033,-.026,.117,.117,.003,GOLD)
		d.o(side*.11,.048,-.029,.11,.11,.003,"1c6367")
		for i in 5:
			d.b(side*.127,.12-.224*float(i)/4.,-.026,.019 if i==0 else .008,.008,.003,CREAM)
	for s in [-1,1]:
		d.b(s*.129,0,-.001,.247,.291,.018,CREAM)
		d.b(s*.129,0,-.011,.252,.296,.006,"f69e56")
	d.flush()
	page(self,0,-1,.009)
	page(self,5,1,.009)
	for i in 2:
		var leaf=Node3D.new()
		add_child(leaf)
		leaves.append(leaf)
		var paper=Studio.new(leaf)
		paper.b(.128,0.,0.,.242,.288,.0025,CREAM)
		paper.flush()
		page(leaf,1+2*i,1,.0013)
		var back=Node3D.new()
		leaf.add_child(back)
		back.rotation.y=PI
		page(back,2+2*i,-1,.0013)
	flip(0.)

func page(parent,index,side,depth):
	var panel=Node3D.new()
	parent.add_child(panel)
	panel.position=Vector3(side*.128,0.,depth)
	var d=Studio.new(panel)
	var sky=["214a6e","4c517c","1e4261","283864","3c5980","ad6962"][index]
	d.b(0,.026,.00035,.218,.204,.0006,sky)
	# Moon, pinpricks of light and a continuous band of folded waves.
	var moon_x=-.051 if index%2==0 else .058
	d.o(moon_x,.073,.0014,.062,.062,.0012,"ffe4a0")
	if index in [0,1,2]: d.o(moon_x+.012,.082,.002,.056,.056,.001,sky)
	for j in 17:
		var star=Vector2(.095*sin(j*91.+index),.039+.077*absf(sin(72.*j)))
		if star.distance_to(Vector2(moon_x,.073))<.035: continue
		d.b(star.x,star.y,.0013,.003,.006,.0007,CREAM)
		d.b(star.x,star.y,.0013,.006,.002,.0007,CREAM)
	d.b(0.,-.044,.0018,.218,.063,.001,"206677")
	for row in 4:
		for j in 6:
			var x=.036*(j-2.5)
			var shade=["66c1b6","378397","245168","1f3a5a"][row]
			d.o(x,-.022-row*.015+.005*sin(2.*j+index+row),.0025+.0004*row,.038,.019,.0009,shade)
	if index==3:
		for j in 6:
			d.b(.05-j*.007,-.009-j*.011,.0046,.014+j*.007,.003,.0008,GOLD)
	if index in [0,4,5]:
		var x=.054 if index==0 else -.054
		d.o(x,-.015,.0045,.109,.037,.0012,INK)
		d.b(x,.025,.0047,.03,.072,.0009,CREAM)
		for j in 2: d.b(x,.004+j*.029,.0054,.031,.013,.0007,"dc5943")
		d.b(x,.065,.005,.043,.01,.001,INK)
		d.b(x,.08,.005,.027,.02,.001,GOLD)
		d.b(x,.092,.005,.038,.006,.001,"e8674f")
		if index==4:
			for j in 24:
				d.b(x+.016+j*.006,.08,.005,.0064,.004+.0017*j,.0008,"ffe092")
	if index in [1,2,5]:
		var x=.047 if index==5 else -.01
		d.o(x,-.021,.005,.087,.028,.001,"df6c48")
		d.b(x,-.012,.0058,.087,.006,.0005,INK)
		d.b(x,.023,.0058,.003,.072,.0005,CREAM)
		for j in 15:
			d.b(x+.005+.001*j,.05-.004*j,.0058,.003+j*.002,.0045,.0006,CREAM)
	d.flush()
	# Flat ink shares the page's lighting. The cover casts the shadow.
	var ink=StandardMaterial3D.new()
	ink.vertex_color_use_as_albedo=true
	ink.roughness=1.
	ink.metallic_specular=0.
	ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	for item in panel.get_children():
		item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		item.material_override=ink
	var caption=Label3D.new()
	panel.add_child(caption)
	caption.text=LINES[index]
	caption.font=FONT
	caption.font_size=42
	caption.outline_size=0
	caption.modulate=Color(INK)
	# Keep the outside margin clear for the reader's fingers.
	caption.pixel_size=minf(.0005,.191/FONT.get_string_size(caption.text,HORIZONTAL_ALIGNMENT_LEFT,-1,42).x)
	caption.position=Vector3(-.015*side,-.107,.0018)
	caption.double_sided=false
	caption.alpha_cut=Label3D.ALPHA_CUT_DISCARD
	caption.shaded=false

func flip(progress):
	opening=0
	turn=0.
	for i in 2:
		var start=.304+.199*i
		var amount=smoothstep(start,start+.062,progress)
		if amount>.5: opening+=1
		turn+=sin(amount*PI)
		leaves[i].rotation.y=-PI*amount
		leaves[i].position.z=.018+.009*lerpf(1.-i,float(i),amount)
