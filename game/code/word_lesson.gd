extends Node3D
const Bedtime=preload("bedtime.gd")
const Speech=preload("first_words.gd")
const PICTURES={
	"agua":preload("res://art/words/agua.svg"),
	"luna":preload("res://art/words/luna.svg"),
	"casa":preload("res://art/words/casa.svg"),
	"flor":preload("res://art/words/flor.svg"),
	"cuento":preload("res://art/words/cuento.svg")}
var word=""
var adult_turn=0.
var child_turn=0.
var picture
var title
var hold=0.

static func focus(g,p):
	var child=g.sim.s.people[p.tasks.front().care_child]
	g.focus=g.room.to_global(child.nursery_at+Vector3(0,.70+.028*child.age,-.262))
	g.yaw=g.room.rotation.y+1.15
	g.pitch=.25
	g.distance=1.89
	g.view()

func setup():
	var d=preload("studio.gd").new(self)
	d.b(0,0,0,.228,.288,.007,"fcecc8")
	d.b(0,0,-.004,.225,.285,.003,"19746f")
	d.b(0,-.057,-.006,.189,.002,.001,"d0e6bd")
	for i in 3:
		d.o((i-1)*.025,-.091,-.006,.012,.012,.002,"ffe797")
	d.flush()
	var material=StandardMaterial3D.new()
	material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	material.roughness=.91
	material.metallic_specular=.14
	picture=material
	for side in [-1,1]:
		var tile=MeshInstance3D.new()
		tile.mesh=QuadMesh.new()
		tile.mesh.size=Vector2.ONE*(.202 if side==1 else .126)
		tile.position=Vector3(0,.026,.008*side)
		tile.rotation.y=PI if side==-1 else 0.
		tile.material_override=picture
		add_child(tile)
	title=Label3D.new()
	title.font=preload("res://art/OutfitSemi.ttf")
	title.font_size=64
	title.pixel_size=.00069
	title.position=Vector3(0,-.104,.006)
	title.modulate=Color("113450")
	title.outline_size=0
	title.double_sided=false
	title.alpha_cut=Label3D.ALPHA_CUT_DISCARD
	add_child(title)

# Use the existing action clock for both recitations so that
# the speaker, lip pose and position of the card survive pause and reload.
func syllables(t):
	if t<=0. or t>=1.: return 0.
	if word=="flor": return sin(PI*t)
	return sin(PI*t)*(.12+.88*absf(sin(t*TAU)))

func act(view,adult,task,day,child,progress):
	var current=Speech.selection(child,task,day)
	if current!=word:
		word=current
		picture.albedo_texture=PICTURES[word]
		title.text=word
	var f=view.figure
	var weight=smoothstep(.0,.148,progress)*(1.-smoothstep(.85,1.,progress))
	var cycle=clampf((progress-.149)/.345,0.,2.)
	var beat=fmod(cycle,1.)
	adult_turn=syllables(beat/.418)
	child_turn=syllables((beat-.5)/.43)
	var nod=sin(beat*PI)*sin(beat*TAU)
	hold=smoothstep(.077,.175,progress)*(1.-smoothstep(.826,.927,progress))
	visible=hold>.01
	scale=Vector3.ONE*maxf(hold,.001)
	position=Vector3(.034+.018*nod,.647+.022*(f.age-2)-.154*(1.-hold)+.012*nod,-.284)
	rotation=Vector3(-.065+.044*nod,.21+.12*nod,-.043+.067*nod)
	Bedtime.crouch(adult,weight,.184)
	adult.rotate_joint("head",(.047+.038*nod)*weight,.086*weight,0.)
	adult.shape("Speech",.69*adult_turn)
	adult.shape("Smile",.46+.33*child_turn)
	f.head.rotation=Vector3(-.14-.125*child_turn+.035*(f.age-2),-.106+.042*nod,.053*nod)
	f.face.set_instance_shader_parameter("gaze",Vector2(-.008,-.012*child_turn))
	f.shape("Speech",.75*child_turn)
	f.shape("Smile",.21+.34*child_turn)
	f.shape("Brow",.24*child_turn)
	for side in [-1,1]:
		var arm=f.arms[0 if side==-1 else 1]
		var point=child_turn if side==-1 else 0.
		arm[0].rotation=Vector3(-.48-1.11*point,0.,side*(.29+.12*point))
		arm[1].rotation=Vector3(-.37-.27*point,0.,-side*.29)
		var grip=Vector3(.134*side,-.042,0)
		var wrist=adult.to_local(to_global(grip))+Vector3(.048*side,-.022,-.042)
		view.hand_to(adult,side,wrist,weight)
		var suffix="_l" if side==1 else "_r"
		var knuckle=adult.Posture.joint(adult,"middle_01"+suffix)
		adult.reach_for("hand"+suffix,"middle_01"+suffix,knuckle.lerp(adult.to_local(to_global(grip)),hold))
		for digit in ["index","middle","ring","pinky"]:
			adult.rotate_joint(digit+"_02"+suffix,.39*hold,0.,-.054*side)
