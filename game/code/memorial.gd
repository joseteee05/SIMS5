extends Node3D
const Studio=preload("studio.gd")
const Ground=preload("grounding.gd")
const Actor=preload("actor.gd")
const Avatar=preload("avatar.gd")
const Legacy=preload("legacy.gd")
const Atlas=preload("atlas.gd")
var departed
var spirit
var glow
var embers=[]
var materials=[]
var clock=0.

func flowers(d,x,y,z):
	for j in 17:
		var t=j*2.39996
		var r=.134*sqrt(j/16.)
		var at=Vector3(x+r*sin(t),y+.14-r*.68,z+r*cos(t))
		var stem=Vector3(x,y-.15,z)
		var rot=Vector3(atan2(at.z-z,at.y-stem.y),0.,atan2(x-at.x,at.y-stem.y))
		d.put("pipe",stem.lerp(at,.5),Vector3(.007,stem.distance_to(at),.007),"447255",rot)
		d.put("orb",at.lerp(stem,.28)+Vector3(.024,0,0),Vector3(.063,.138,.027),"477b62",rot+Vector3(.36,0,-.52))
		var dye=["e8c1ac","fff3d4","d78e81","fdf5ec","cbabcf"][j%5]
		d.o(at.x,at.y,at.z,.04,.05,.04,"d4a160")
		for i in 7:
			var a=TAU*i/7.
			d.put("orb",at+.026*Vector3(sin(a),.24,cos(a)),Vector3(.037,.054,.03),dye,Vector3(.78,a,0))
	d.pole(x,y-.155,z,.109,.21,"9bb3a1","pot")
	d.pole(x,y-.059,z,.125,.019,"d7b172")

func altar(lost):
	var d=Studio.new(self)
	for x in [-.46,.46]:
		for z in [-.16,.16]: d.put("oak",Vector3(x,.313,z),Vector3(.062,.625,.065),"985639")
	d.put("oak",Vector3(0,.622,0),Vector3(1.11,.07,.45),"b6764c")
	d.b(0,.663,0,1.07,.014,.47,"e5d7c6")
	d.b(0,.50,.222,1.075,.33,.021,"ece0cd")
	d.b(0,.377,.235,1.08,.015,.006,"c29256")
	d.b(0,.926,-.064,.436,.498,.054,"49362a")
	d.b(0,.946,-.033,.404,.403,.016,"c4a056")
	d.b(0,.946,-.021,.383,.383,.01,"245162")
	flowers(d,-.38,.927,0.)
	flowers(d,.38,.927,0.)
	for i in 5:
		var x=(i-2)*.109
		var height=.062+.047*absf(i-2.)
		d.pole(x,.674+.5*height,.149,.081,height,"f8eaca")
		d.pole(x,.674,.149,.099,.012,"b8804e")
		var flame=MeshInstance3D.new()
		var wax=StandardMaterial3D.new()
		wax.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		wax.albedo_color=Color("ffde87")
		wax.emission_enabled=true
		wax.emission=Color("ffaf49")
		wax.emission_energy_multiplier=3.
		flame.mesh=Studio.shape("orb")
		flame.material_override=wax
		flame.position=Vector3(x,.696+height,.149)
		flame.scale=Vector3(.017,.041,.016)
		add_child(flame)
		embers.append(flame)
	d.flush()
	var plaque=Label3D.new()
	plaque.text=lost.name
	plaque.font_size=64
	plaque.pixel_size=minf(.00119,.018/maxi(1,lost.name.length()))
	plaque.modulate=Color("503c35")
	plaque.outline_size=0
	plaque.position=Vector3(0,.503,.242)
	add_child(plaque)
	if DisplayServer.get_name()!="headless":
		var photo=Avatar.new()
		add_child(photo)
		var face=Sprite3D.new()
		face.texture=photo.headshot(lost)
		face.pixel_size=.375/320.
		face.position=Vector3(0,.946,-.012)
		add_child(face)
	glow=OmniLight3D.new()
	glow.position=Vector3(0,.93,.35)
	glow.light_color=Color("ffbc7b")
	glow.omni_range=2.05
	add_child(glow)

func appear(p):
	spirit=Actor.new()
	add_child(spirit)
	spirit.dress(p,false)
	spirit.position=Vector3(-.14,.085,-.52)
	spirit.rotation.y=.99
	for piece in spirit.figure.find_children("*","MeshInstance3D",true,false):
		piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in piece.mesh.get_surface_count():
			var source=piece.mesh.surface_get_material(i)
			if not source: continue
			var key=source.resource_name
			if key=="cornea":
				var clear=StandardMaterial3D.new()
				clear.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
				clear.albedo_color=Color.TRANSPARENT
				piece.set_surface_override_material(i,clear)
				continue
			var tone="92acba"
			if key in ["limbs","face"]: tone=Actor.SKINS[p.skin]
			elif key in ["hair","locks","brows","lashes","eyes"]: tone="63566e"
			elif key.begins_with("cloth"): tone=Actor.WEAR[p.shirt]
			var mat=ShaderMaterial.new()
			mat.shader=preload("res://art/echo.gdshader")
			mat.set_shader_parameter("pattern",source.albedo_texture)
			mat.set_shader_parameter("shade",Color(tone))
			mat.set_shader_parameter("fringe",key.begins_with("hair"))
			piece.set_surface_override_material(i,mat)
			materials.append(mat)

func setup(g,rite):
	departed=rite.id
	var p=g.sim.s.people[departed]
	var h=g.sim.household()
	var side=Atlas.face(h.lot)
	rotation.y=PI if side<0 else 0.
	position=Atlas.center(h.lot)+Vector3(-1.22,0.,4.85*side)
	position.y=Ground.surface(position,g.city.sea)
	altar(p)
	if rite.visit: appear(p)

func perform(g,rite,dt):
	clock+=dt
	var side=Atlas.face(g.sim.household().lot)
	if rite.focus:
		rite.focus=false
		g.pet_camera=-1
		g.follow=false
		g.focus=position+Vector3(.74 if spirit else 1.15,.84,.16*side)
		g.yaw=rotation.y-.48*side
		g.distance=2.86 if spirit else 3.84
		g.pitch=.105
	var fraction=clampf((g.sim.s.time+g.accum-rite.start)/Legacy.DURATION,0.,1.)
	var blend=smoothstep(.0,.13,fraction)*(1.-smoothstep(.85,1.,fraction))
	glow.light_energy=.45+.036*sin(clock*9.7)+.032*sin(clock*15.3)
	for j in embers.size():
		embers[j].rotation.z=.21*sin(clock*7.7+j)+.08*cos(clock*12.+j)
	if spirit:
		for mat in materials: mat.set_shader_parameter("presence",blend)
		spirit.position.y=.12+.062*sin(clock*1.6)
		spirit.rotation.y=.98*side
		spirit.animate(dt,false,"")
		spirit.rotate_joint("upperarm_l",-.83*blend,0.,-.19)
		spirit.rotate_joint("lowerarm_l",-1.13*blend,.12*sin(clock*4.),.16)
		spirit.rotate_joint("hand_l",0.,.21*sin(clock*3.),0.)
	for id in rite.guests:
		if not g.people.has(id): continue
		var a=g.people[id]
		var offset=position-a.position
		a.rotation.y=lerp_angle(a.rotation.y,atan2(offset.x,offset.z),minf(1,dt*6.))
		var bow=blend*(.5+.5*sin(clock*1.2+id*.43))
		a.rotate_joint("spine_02",.116*bow,0.,.01)
		a.rotate_joint("neck_01",.135*blend,0.,0.)
		a.rotate_joint("head",.21*bow-.13*blend if spirit else .22*blend+.133*bow,0.,.034)
		# Each relative moves at a different point in the farewell.
		# Targets are relative to the shoulder so a child keeps a shorter reach.
		var role=rite.guests.find(id)
		var pulse=smoothstep(.03,.24,fraction-.11*role)*(1.-smoothstep(.59,.87,fraction-.05*role))
		var joint=a.Posture.joint(a,"upperarm_r")
		var hand=preload("nursery_view.gd")
		if role==0:
			var wrist=joint+Vector3(.126,-.142,.177)*a.figure.scale
			hand.hand_to(a,-1,wrist,pulse)
			var finger=joint+Vector3(.216,-.062,.172)*a.figure.scale
			a.reach_for("hand_r","middle_01_r",a.hand_point("_r").lerp(finger,pulse))
		elif role%2:
			for side_sign in [-1,1]:
				var aim=joint+Vector3(.164+.046*side_sign,-.487,.165)*a.figure.scale
				hand.hand_to(a,side_sign,aim,blend)
		elif not spirit:
			a.rotate_joint("head",.157*blend+.12*bow,.16*bow,.053)
			a.shape("Brow",-.49*blend)
