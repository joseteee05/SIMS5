extends Node3D
const SKINS=["ffe9df","edbea8","d99e83","ac7355","754737","eec4ac"]
const HAIR=["a76750","d78c59","d4a681","ffe0a6","c96537","cdc6bd","433337"]
const WEAR=["e9f4f4","ffb2b1","fff4d0","b2d8ff","e6bdf6","fffdfa","838da1","ffc698"]
const MODELS=["male1","female1","male2","female2"]
static var materials={}
static var templates={}
var rig:Skeleton3D
var phase=0.0
var person_id
var face
var face_time=0.
var feeling=""
const FEATURES=["Cheek","Nose","Mouth","Chin","Eyes"]
func traits(who):
	var values=[]
	for index in FEATURES.size():
		var base=.40*sin(who.id*2.351+index*4.29) if who.id>0 else [.19,-.21,.20,-.26,.27][index]
		values.append(who.get(FEATURES[index],base))
	return values
func shape(key,value):
	if not face: return
	var index=face.find_blend_shape_by_name(key)
	if index>=0: face.set_blend_shape_value(index,value)
func express(dt,activity):
	face_time+=dt
	var t=face_time+person_id*1.387
	var period=3.63+.55*sin(person_id*2.128)
	if face:
		var tracking=Vector2(.016*sin(t*1.35),.006*sin(t*.71)-.012)
		face.set_instance_shader_parameter("gaze",tracking)
	var blink_time=fmod(t,period)
	var blink=1.-smoothstep(.012,.103,absf(blink_time-1.54))
	var talking=activity in ["Conversar","Coquetear","Discutir","Llamar"]
	var happy=activity in ["Bailar","Coquetear","Conversar"] or feeling in ["Felicidad","Inspiración","Confianza"]
	var low=activity=="Discutir" or feeling in ["Estrés","Tristeza","Cansancio","Soledad"]
	var smile=.49 if happy else .21
	shape("Smile",-.19 if low else smile+.065*sin(t*1.65))
	shape("Blink",.96 if activity=="Dormir" else blink*.96)
	shape("Brow",-.32 if low else (.12+(.35 if talking else .05)*sin(t*3.1)))
	shape("Speech",(.14+.37*absf(sin(t*11.3)))*smoothstep(-.4,.15,sin(t*2.4)) if talking else 0)

func dress(who,allow_scatter=true):
	person_id=who.id
	feeling=who.get("mood","")
	phase=who.id*2.39
	if not templates.has(who.style): templates[who.style]=load("res://art/people/"+MODELS[who.style]+".gltf")
	var model=templates[who.style].instantiate()
	add_child(model)
	rig=model.find_children("*","Skeleton3D",true,false)[0]
	model.scale=Vector3(who.width,who.height,who.width)*(0.72 if who.age<13 else 1.0)
	var colors={"face":SKINS[who.skin],"hair":HAIR[who.hair],"garment":WEAR[who.shirt],"eyes":"ffffff","brows":HAIR[who.hair],"lashes":"26151a","cornea":"ffffff"}
	for body in model.find_children("*","MeshInstance3D",true,false):
		body.visibility_range_end=38
		if body.mesh.get_blend_shape_count():
			face=body
			var values=traits(who)
			for k in FEATURES.size(): shape(FEATURES[k],values[k])
		for i in body.mesh.get_surface_count():
			var base=body.mesh.surface_get_material(i)
			if not base: continue
			var key=base.resource_name
			if key in colors:
				var id=MODELS[who.style]+"/"+key+"/"+colors[key]
				if key=="face" and not allow_scatter: id+="/portrait"
				if not materials.has(id):
					var tint=base.duplicate()
					tint.albedo_color=Color(colors[key])
					match key:
						"face":
							tint.roughness=.61
							tint.metallic_specular=.28
							tint.subsurf_scatter_enabled=allow_scatter
							tint.subsurf_scatter_skin_mode=true
							tint.subsurf_scatter_strength=.065
						"eyes":
							tint=ShaderMaterial.new()
							tint.shader=preload("res://art/eyes.gdshader")
							tint.set_shader_parameter("iris",base.albedo_texture)
						"cornea":
							tint.albedo_color=Color(1.,1.,1.,.017)
							tint.metallic_specular=.125
							tint.roughness=.24
						"brows","lashes":
							tint=ShaderMaterial.new()
							tint.shader=preload("res://art/brows.gdshader")
							tint.set_shader_parameter("hairs",base.albedo_texture)
							tint.set_shader_parameter("tint",Color(colors[key]).darkened(.48))
						"hair":
							tint.alpha_scissor_threshold=.25
							tint.alpha_antialiasing_mode=BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE
							tint.alpha_antialiasing_edge=.14
							tint.roughness=.46
							tint.metallic_specular=.28
						"garment":
							tint.roughness=.91
							tint.metallic_specular=.18
					materials[id]=tint
				body.set_surface_override_material(i,materials[id])
	animate(0,false,"")
func rotate_joint(bone,x,y,z):
	var j=rig.find_bone(bone)
	if j>=0: rig.set_bone_pose_rotation(j,Quaternion.from_euler(Vector3(x,y,z)))
func animate(dt,walking,activity):
	express(dt,activity)
	phase+=dt*(8.1 if walking else 2.4)
	var wave=sin(phase)
	var dance=activity=="Bailar"
	var talk=activity in ["Conversar","Coquetear","Discutir"]
	var stride=0.43 if walking else (0.25 if dance else 0.012)
	for signum in [-1,1]:
		var suffix="_l" if signum==1 else "_r"
		var step=wave*signum
		rotate_joint("thigh"+suffix,step*stride-0.037,0,-0.047*signum)
		rotate_joint("calf"+suffix,maxf(0,cos(phase)*signum)*stride*1.35,0,0)
		rotate_joint("foot"+suffix,-step*stride*0.49,0,0)
		var gesture=signum==1 and talk
		rotate_joint("upperarm"+suffix,-step*stride+0.015,0,signum*(-0.65+(0.85+step*0.46 if dance else 0.0)))
		var elbow=.51-(.96+wave*.18 if gesture or dance else (.18 if walking else 0.))
		rotate_joint("lowerarm"+suffix,elbow,signum*.04,signum*.064)
		rotate_joint("hand"+suffix,.14,signum*.065,signum*.02)
		if dt==0:
			for digit in ["index","middle","ring","pinky"]:
				rotate_joint(digit+"_02"+suffix,.11,0,signum*-.14)
				rotate_joint(digit+"_03"+suffix,.12,0,signum*-.08)
	rotate_joint("spine_02",0.018*cos(phase),wave*stride*0.29,0.02*wave)
	rotate_joint("head",0.026*wave,sin(phase*0.38)*0.165,0.035*wave)
