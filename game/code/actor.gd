extends Node3D
const SKINS=["fff5f1","ffe6cf","e1ad96","b17a60","775248","f8ceaf"]
const HAIR=["734635","403036","b5896f","ffe0a6","ac623f","c5bdb4","473338"]
const WEAR=["e9f4f4","ffb2b1","fff4d0","b2d8ff","e6bdf6","fffdfa","838da1","ffc698"]
const MODELS=["male1","female1","male2","female2"]
static var materials={}
static var templates={}
var rig:Skeleton3D
var phase=0.0
var person_id
func dress(who):
	person_id=who.id
	phase=who.id*2.39
	if not templates.has(who.style): templates[who.style]=load("res://art/people/"+MODELS[who.style]+".gltf")
	var model=templates[who.style].instantiate()
	add_child(model)
	rig=model.find_children("*","Skeleton3D",true,false)[0]
	model.scale=Vector3(who.width,who.height,who.width)*(0.72 if who.age<13 else 1.0)
	var colors={"face":SKINS[who.skin],"hair":HAIR[who.hair],"garment":WEAR[who.shirt]}
	for body in model.find_children("*","MeshInstance3D",true,false):
		body.visibility_range_end=38
		for i in body.mesh.get_surface_count():
			var base=body.mesh.surface_get_material(i)
			if not base: continue
			var key=base.resource_name
			if key in colors:
				var id=MODELS[who.style]+"/"+key+"/"+colors[key]
				if not materials.has(id):
					var tint=base.duplicate()
					tint.albedo_color=Color(colors[key])
					materials[id]=tint
				body.set_surface_override_material(i,materials[id])
	animate(0,false,"")
func rotate_joint(bone,x,y,z):
	var j=rig.find_bone(bone)
	if j>=0: rig.set_bone_pose_rotation(j,Quaternion.from_euler(Vector3(x,y,z)))
func animate(dt,walking,activity):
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
		rotate_joint("lowerarm"+suffix,-0.21-(1.14+wave*0.25 if gesture or dance else 0.0),0,signum*0.08)
	rotate_joint("spine_02",0.018*cos(phase),wave*stride*0.29,0.02*wave)
	rotate_joint("head",0.026*wave,sin(phase*0.38)*0.165,0.035*wave)
