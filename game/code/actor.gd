extends Node3D
const SKINS=["fff6ee","f8d2bd","deb59d","ae846c","80594b","efc6ae"]
const HAIR=["543733","83402b","805735","e0b469","bb5832","b8b2a7","332731"]
const KNIT=["25716e","aa4054","e2be6f","4d789f","9676ad","e4e6ed","343647","d98259"]
const WEAR=["e9f4f4","ffb2b1","fff4d0","b2d8ff","e6bdf6","fffdfa","838da1","ffc698"]
const MODELS=["male1","female1","male2","female2"]
static var materials={}
static var templates={}
const Wardrobe=preload("wardrobe.gd")
const Age=preload("age.gd")
var maturity=0.
var youth=0.
var attention=Vector2.ZERO
var story_weight=0.
var story_role=""
var contact_shade
var gait=0
var stride_cycle=preload("stride.gd").new()
const Posture=preload("posture.gd")
var figure
var hand_pose={}
var seated=0.
var pace=0.
var contact={}
var standing_at=Vector3.ZERO
var standing_yaw=0.
var glance=0.
var rig:Skeleton3D
var phase=0.0
var person_id
var face
var face_time=0.
var complexion
func set_freckles(amount):
	if complexion: complexion.set_shader_parameter("freckles",clampf(amount,0.,1.))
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
		var tracking=Vector2(.015*sin(t*1.35),.004*sin(t*.71)-.004)
		face.set_instance_shader_parameter("gaze",tracking)
	var blink_time=fmod(t,period)
	var blink=1.-smoothstep(.012,.103,absf(blink_time-1.54))
	var talking=activity in ["Contar una historia","Conversar","Coquetear","Discutir","Llamar"]
	var happy=activity in ["Bailar","Coquetear","Conversar"] or feeling in ["Felicidad","Inspiración","Confianza"]
	var low=activity=="Discutir" or feeling in ["Estrés","Tristeza","Cansancio","Soledad"]
	var smile=.76 if happy else .38
	shape("Smile",-.19 if low else smile+.065*sin(t*1.65))
	shape("Blink",.96 if activity=="Dormir" else maxf(blink*.96,.083 if happy else .042))
	shape("Brow",-.32 if low else (.055+(.35 if talking else .045)*sin(t*3.1)))
	shape("Speech",(.14+.37*absf(sin(t*11.3)))*smoothstep(-.4,.15,sin(t*2.4)) if talking else 0)

static func surface_finish(base,key,id,colors,allow_scatter,who):
	if not materials.has(id):
		var tint=base.duplicate()
		tint.albedo_color=Color(colors[key])
		match key:
			"face","limbs":
				tint=ShaderMaterial.new()
				tint.shader=preload("res://art/complexion.gdshader") if allow_scatter else preload("res://art/portrait_skin.gdshader")
				tint.set_shader_parameter("tone",Color(colors[key]))
				tint.set_shader_parameter("skin_map",base.albedo_texture)
				tint.set_shader_parameter("blush",.62 if who.style%2 else .26)
			"eyes":
				tint=ShaderMaterial.new()
				tint.shader=preload("res://art/eyes.gdshader")
				tint.set_shader_parameter("iris",base.albedo_texture)
				tint.set_shader_parameter("pigment",Color(colors[key]))
			"cornea":
				tint.albedo_color=Color(1.,1.,1.,.017)
				tint.metallic_specular=.125
				tint.roughness=.24
			"brows","lashes":
				tint=ShaderMaterial.new()
				tint.shader=preload("res://art/brows.gdshader")
				tint.set_shader_parameter("hairs",base.albedo_texture)
				tint.set_shader_parameter("tint",Color(colors[key]).darkened(.48))
			"hair","locks":
				tint=ShaderMaterial.new()
				tint.shader=preload("res://art/fibers.gdshader")
				tint.set_shader_parameter("strands",base.albedo_texture)
				tint.set_shader_parameter("tint",Color(colors[key]))
				tint.set_shader_parameter("sculpted",key=="locks")
			"garment":
				tint.roughness=.91
				tint.metallic_specular=.18
				if who.style%2 and Wardrobe.suit(who)==0:
					tint=ShaderMaterial.new()
					tint.shader=preload("res://art/knit.gdshader")
					tint.set_shader_parameter("fabric",base.albedo_texture)
					tint.set_shader_parameter("dye",Color(KNIT[who.shirt]))
		materials[id]=tint
	return materials[id]

func dress(who,allow_scatter=true):
	person_id=who.id
	allow_scatter=allow_scatter and RenderingServer.get_current_rendering_method()!="gl_compatibility"
	feeling=who.get("mood","")
	phase=who.id*2.39
	if not templates.has(who.style): templates[who.style]=load("res://art/people/"+MODELS[who.style]+".gltf")
	var model=templates[who.style].instantiate()
	add_child(model)
	figure=model
	rig=model.find_children("*","Skeleton3D",true,false)[0]
	Wardrobe.mount(rig,who,templates)
	if who.get("trimester",0)>0:
		var suit=rig.get_node("Suit"+str(Wardrobe.suit(who)))
		suit.mesh=preload("maternity.gd").fit(suit.mesh,who.style,who.trimester)
	gait=clampi(who.get("gait",0),0,2)
	Age.adapt_rig(self,who)
	stride_cycle.prepare(self,Wardrobe.shoe(who))
	var colors={"limbs":SKINS[who.skin],"locks":HAIR[who.hair],"face":SKINS[who.skin],"hair":HAIR[who.hair],"garment":WEAR[who.shirt],"eyes":Wardrobe.IRIS[Wardrobe.iris(who)],"brows":HAIR[who.hair],"lashes":"26151a","cornea":"ffffff"}
	for body in model.find_children("*","MeshInstance3D",true,false):
		body.visibility_range_end=38
		if body.mesh.get_blend_shape_count():
			face=body
			var values=traits(who)
			values[0]=clampf(values[0]+youth*.27-maturity*.17,-1.,1.)
			values[3]=clampf(values[3]-.24*youth+.12*maturity,-1.,1.)
			values[4]=clampf(values[4]+.18*youth,-1.,1.)
			for k in FEATURES.size(): shape(FEATURES[k],values[k])
		for i in body.mesh.get_surface_count():
			var base=body.mesh.surface_get_material(i)
			if not base: continue
			var part=base.resource_name
			var key="garment" if part.begins_with("cloth") else ("hair" if part.begins_with("hair") else part)
			if key in colors:
				var id=MODELS[who.style]+"/"+part+"/"+colors[key]
				if key in ["face","limbs"] and not allow_scatter: id+="/portrait"
				var finish=surface_finish(base,key,id,colors,allow_scatter,who)
				if key=="face":
					complexion=finish.duplicate()
					complexion.set_shader_parameter("maturity",maturity)
					complexion.set_shader_parameter("youth",youth)
					set_freckles(who.get("freckles",0.))
					body.set_surface_override_material(i,complexion)
				elif key in ["hair","locks"] and who.age>41:
					var hairs=finish.duplicate()
					hairs.set_shader_parameter("silver",Age.greying(who.age))
					body.set_surface_override_material(i,hairs)
				else: body.set_surface_override_material(i,finish)
	if who.get("occasion",0)==7: preload("scarf.gd").put_on(rig,who,templates)
	animate(0,false,"")
func rotate_joint(bone,x,y,z):
	var j=rig.find_bone(bone)
	if j>=0: rig.set_bone_pose_rotation(j,Quaternion.from_euler(Vector3(x,y,z)))
# The final step stays in world space while the skeleton lowers into the seat.
# Keep the approach point outside the save data so cancellation can reverse a partial pose.
func settling(seat,approach,dt,leaving=false,resume=false):
	if not is_same(contact,seat):
		contact=seat
		standing_at=approach
		standing_yaw=rotation.y
		seated=1. if resume else 0.
	var lying=seat.pose in ["sleep","nap"]
	var next=move_toward(seated,0. if leaving else 1.,dt/(.87 if lying else .63))
	var sit=smoothstep(.18,1.,next)
	position=standing_at.lerp(seat.position,sit)
	rotation.y=lerp_angle(standing_yaw,seat.facing,smoothstep(0.,.39,next))

	return next

# Restore the underlying pose before applying a temporary grasp. This also
# releases individual fingers when a care action is interrupted mid-frame.
func remember_joint(bone):
	var index=rig.find_bone(bone)
	if index>=0 and not hand_pose.has(index): hand_pose[index]=rig.get_bone_pose_rotation(index)

func animate(dt,walking,activity,seat={},remaining=0,progress=-1.,metres=-1.):
	if hand_pose:
		for index in hand_pose: rig.set_bone_pose_rotation(index,hand_pose[index])
		hand_pose.clear()
	figure.position=Vector3.ZERO
	figure.rotation=Vector3.ZERO
	if seat.is_empty():
		contact={}
		if seated>0:
			for signum in [-1,1]:
				var side="_l" if signum==1 else "_r"
				for digit in ["index","middle","ring","pinky"]:
					rotate_joint(digit+"_02"+side,.11,0,signum*-.14)
		seated=0.
	express(dt,activity)
	pace=move_toward(pace,1. if walking else 0.,dt*5.45)
	if seat or (activity in ["Cocinar","Bailar"] and not walking): pace=0.
	var cadence=[8.1,7.35,9.12][gait]
	phase+=dt*lerpf(2.4,cadence,pace)
	var grounded=metres>=0. and pace>0.
	if grounded: stride_cycle.advance(metres)
	var wave=-cos(stride_cycle.steps*PI) if grounded else sin(phase)
	var dance=activity=="Bailar" and not walking
	var talk=activity in ["Conversar","Coquetear","Discutir"]
	var stride=.25 if dance else lerpf(.012,[.413,.333,.462][gait]*(1.-.25*maturity+.11*youth),pace)
	var roll=(sin(stride_cycle.steps*PI) if grounded else cos(phase))*pace
	var bounce=(.008+.017*absf(wave))*pace
	figure.position=Vector3(.019*roll,bounce,0.)
	for signum in [-1,1]:
		var suffix="_l" if signum==1 else "_r"
		var step=wave*signum
		rotate_joint("thigh"+suffix,step*stride-0.037,0,-0.047*signum)
		rotate_joint("calf"+suffix,maxf(0,cos(phase)*signum)*stride*1.35,0,0)
		rotate_joint("foot"+suffix,-step*stride*0.49,0,0)
		var cooking=activity=="Cocinar" and not walking
		var eating=activity in ["Comer","Comer de casa"] and signum<0 and not walking
		var gesture=signum==1 and talk
		rotate_joint("upperarm"+suffix,-step*stride+0.015,0,signum*(-0.525+(0.85+step*0.46 if dance else 0.0)))
		var elbow=.51-(.96+wave*.18 if gesture or dance else (.18 if walking else 0.))
		rotate_joint("lowerarm"+suffix,elbow,signum*.04,signum*.064)
		rotate_joint("hand"+suffix,.14,signum*.065,signum*.02)
		if cooking or eating:
			var reach=.5+.5*cos(phase*1.6)
			var stir=.21*signum*sin(phase*2.)
			rotate_joint("upperarm"+suffix,-.43+stir*.32,.13*signum,signum*-.59)
			rotate_joint("lowerarm"+suffix,-.68-reach*(.98 if eating else .31),signum*.31+stir,signum*.11)
			rotate_joint("hand"+suffix,-reach*.23,stir,signum*-.18)
		if dt==0:
			for digit in ["index","middle","ring","pinky"]:
				rotate_joint(digit+"_02"+suffix,.11,0,signum*-.14)
				rotate_joint(digit+"_03"+suffix,.12,0,signum*-.08)
	if grounded: stride_cycle.solve(self)
	rotate_joint("spine_02",0.018*cos(phase)+pace*[.045,.017,.106][gait],wave*stride*.265,.017*wave+.029*roll)
	rotate_joint("head",0.026*wave+attention.x*.69-.064*maturity,sin(phase*0.38)*.09+attention.y*.48,.035*wave)
	if not seat: Age.walk(self)
	else:
		for bone in ["spine_01","spine_03","neck_01"]: rotate_joint(bone,0.,0.,0.)

	var telling=activity in ["Contar una historia","Escuchar un relato"] and not walking and not seat
	if telling: story_role="Escuchar" if activity=="Escuchar un relato" else activity
	story_weight=move_toward(story_weight,1. if telling else 0.,dt*3.1)
	if story_weight>0. and not seat and not walking:
		preload("story_pose.gd").perform(self,story_role,story_weight)
	if not walking and activity=="Cocinar":
		tend_stove()
	elif utensils and utensils.visible:
		utensils.hide()
		for signum in [-1,1]:
			var suffix="_l" if signum==1 else "_r"
			for digit in ["index","middle","ring","pinky"]:
				rotate_joint(digit+"_02"+suffix,.11,0,signum*-.14)
				rotate_joint(digit+"_03"+suffix,.12,0,signum*-.08)
	if seat and not walking:
		seated=progress if progress>=0. else move_toward(seated,0. if remaining==1 else 1.,dt*2.35)
		var amount=smoothstep(.14 if progress>=0. else 0.,1.,seated)
		if seat.pose in ["sleep","nap"]: Posture.sleep(self,seat,amount)
		else: Posture.sit(self,seat,amount)

var utensils
var course=0
# Aim a bone in skeleton space. Using the current child pivot keeps the original bone length.
func reach_for(joint,child,goal):
	var id=rig.find_bone(joint)
	var tip=rig.find_bone(child)
	if id<0 or tip<0: return
	var from=rig.get_bone_global_pose(id)
	var axis=rig.get_bone_global_pose(tip).origin-from.origin
	var target=rig.to_local(to_global(goal))-from.origin
	if axis.length_squared()<.000001 or target.length_squared()<.000001: return
	var spin=Quaternion(axis.normalized(),target.normalized())
	var parent=rig.get_bone_global_pose(rig.get_bone_parent(id)).basis.orthonormalized()
	rig.set_bone_pose_rotation(id,(parent.inverse()*Basis(spin)*from.basis.orthonormalized()).get_rotation_quaternion())
func hand_point(side):
	var bone=rig.find_bone("middle_01"+side)
	if bone<0: bone=rig.find_bone("hand"+side)
	return to_local(rig.to_global(rig.get_bone_global_pose(bone).origin))
func tend_stove():
	if not utensils:
		utensils=preload("cookware.gd").new()
		add_child(utensils)
		utensils.setup()
	utensils.show()
	rotate_joint("spine_02",.135,.045*sin(phase),.01)
	rotate_joint("head",.31+.041*sin(phase*1.5),-.11,-.04)
	var cycle=phase*1.8
	for side in ["_l","_r"]:
		var left=side=="_l"
		var signum=1 if left else -1
		var sway=Vector3(.051*sin(cycle),.016*sin(cycle+.4),.037*cos(cycle)) if left else Vector3(.012*cos(phase),.015*sin(phase),0)
		var elbow=Vector3(.226,1.073,.161) if left else Vector3(-.25,1.067,.14)
		var wrist=Vector3(.143,1.171,.317) if left else Vector3(-.222,1.045,.305)
		reach_for("upperarm"+side,"lowerarm"+side,elbow+sway*.61)
		reach_for("lowerarm"+side,"hand"+side,wrist+sway)
		reach_for("hand"+side,"middle_01"+side,wrist+sway+Vector3(-.035*signum,-.021,.096))
		for digit in ["index","middle","ring","pinky"]:
			rotate_joint(digit+"_02"+side,.12,0,signum*(-.85 if left else -.34))
			rotate_joint(digit+"_03"+side,.1,0,signum*(-.63 if left else -.25))
	utensils.stir(hand_point("_l"),phase,course)
