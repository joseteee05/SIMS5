extends Node3D
const NurseryView=preload("nursery_view.gd")
var nursery_views={}
var waiting_cot
var memorial
const Ground=preload("grounding.gd")
const City=preload("city.gd")
const Atlas=preload("atlas.gd")
var city
var cam=Camera3D.new()
var sun=DirectionalLight3D.new()
var env=Environment.new()
var focus=Vector3(0,2.73,-5.7)
var yaw=-0.412
var pitch=-0.074
var distance=10.05

var preferences=preload("preferences.gd").new()
var quitting=false
var audio_enabled=false
func _ready():
	get_tree().set_auto_accept_quit(false)
	audio_enabled=AudioServer.get_driver_name()!="Dummy" or "--audio-check" in OS.get_cmdline_user_args()
	var stage=WorldEnvironment.new()
	stage.environment=env
	add_child(stage)
	env.background_mode=Environment.BG_SKY
	atmosphere.build(self)
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=.91 if RenderingServer.get_current_rendering_method()=="forward_plus" else .79
	env.tonemap_white=4
	env.fog_enabled=true
	env.fog_light_color=Color("c1e1f2")
	env.fog_density=0.0007
	env.fog_sky_affect=0.08
	var high=RenderingServer.get_current_rendering_method()=="forward_plus"
	env.ssao_enabled=high
	env.ssr_enabled=high
	env.ssr_max_steps=52
	env.ssao_radius=.62
	env.ssao_intensity=2.28
	add_child(sun)
	sun.rotation_degrees=Vector3(-42,31,0)
	sun.light_energy=2.85
	sun.light_color=Color("fff1d2")
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=96
	sun.shadow_blur=2.0
	sun.light_angular_distance=2.0
	if high: get_viewport().screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA
	env.adjustment_enabled=true
	env.adjustment_contrast=1.055
	env.adjustment_saturation=1.045
	add_child(cam)
	cam.fov=41
	music.enabled=audio_enabled
	add_child(music)
	add_child(chime)
	chime.stream=preload("res://audio/click.ogg")
	preferences.load_file()
	preferences.apply_image(self)
	preferences.apply_audio(self)
	if preferences.fullscreen and DisplayServer.get_name()!="headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	sim.relocated.connect(reload_world)
	sim.clothes_changed.connect(redress)
	sim.new_day.connect(dawn)
	sim.nursery_changed.connect(update_child)
	sim.resident_lost.connect(remove_resident)
	sim.start()
	add_child(ui)
	ui.init(self)
	reload_world()
	screen("Portada")
	if "--audio-check" in OS.get_cmdline_user_args():
		await audio_check()
	elif "--qa" in OS.get_cmdline_user_args(): run_qa()
	if "--birth" in OS.get_cmdline_user_args() and OS.get_environment("BRISA_CAPTURE")!="" and DisplayServer.get_name()!="headless":
		await preload("birth_photos.gd").run(self)
	if "--words" in OS.get_cmdline_user_args() and OS.get_environment("BRISA_CAPTURE")!="" and DisplayServer.get_name()!="headless":
		await preload("word_photos.gd").run(self)
	if "--hug" in OS.get_cmdline_user_args() and OS.get_environment("BRISA_CAPTURE")!="" and DisplayServer.get_name()!="headless":
		await preload("hug_photos.gd").run(self)
	if "--bedtime" in OS.get_cmdline_user_args() and OS.get_environment("BRISA_CAPTURE")!="" and DisplayServer.get_name()!="headless":
		await preload("bedtime_photos.gd").run(self)
	if "--visits" in OS.get_cmdline_user_args() and OS.get_environment("BRISA_CAPTURE")!="" and DisplayServer.get_name()!="headless":
		await preload("visit_photos.gd").run(self)
	if "--legacy" in OS.get_cmdline_user_args() and OS.get_environment("BRISA_CAPTURE")!="" and DisplayServer.get_name()!="headless":
		await preload("legacy_photos.gd").run(self)
	if "--nursery" in OS.get_cmdline_user_args() and OS.get_environment("BRISA_CAPTURE")!="" and DisplayServer.get_name()!="headless":
		await preload("nursery_photos.gd").run(self)
	if "--generations" in OS.get_cmdline_user_args() and OS.get_environment("BRISA_CAPTURE")!="" and DisplayServer.get_name()!="headless":
		await preload("generation_photos.gd").run(self)
	if "--living" in OS.get_cmdline_user_args() and OS.get_environment("BRISA_CAPTURE")!="":
		await living_photos()
	if "--daily" in OS.get_cmdline_user_args() and OS.get_environment("BRISA_CAPTURE")!="":
		await daily_photos()
	if "--shot" in OS.get_cmdline_user_args(): screenshots()
	if "--faces" in OS.get_cmdline_user_args():
		frozen=true
		await faces_photos()
	if "--ui" in OS.get_cmdline_user_args():
		frozen=true
		await ui_photos()
	if "--home" in OS.get_cmdline_user_args():
		frozen=true
		await home_photos()
	if "--tour" in OS.get_cmdline_user_args():
		frozen=true
		await city_photos()

const Use=preload("domestic.gd")
const Interior=preload("interior.gd")
const D=preload("data.gd")
const Save=preload("archive.gd")
var sim=preload("life.gd").new()
var ui=preload("interface.gd").new()
var music=preload("score.gd").new()
var chime=AudioStreamPlayer.new()
var people={}
var companions=[]
var pet_camera=-1
const VisitView=preload("visit_view.gd")
var tea
var room
var follow=false
var rotation_drag=false
var accum=0.0
var atmosphere=preload("atmosphere.gd").new()
var streetlights=[]
const Placement=preload("placement.gd")
const Preview=preload("preview.gd")
var ghost
var build_item=-1
var build_angle=0.0
var build_color=0
var redo_stack=[]
var frozen=false
var cover=preload("cover.gd").new()
var current_slot=1
var storms
var portrait
func pose():
	city.visible=false
	sun.visible=false
	portrait=preload("portrait.gd").new()
	add_child(portrait)
	portrait.setup(sim.player(),cam)
func unpose():
	city.visible=true
	sun.visible=true
	cam.fov=portrait.previous
	portrait.queue_free()
	portrait=null
	view()
func precipitation():
	var effect=GPUParticles3D.new()
	effect.emitting=false
	effect.amount=3100
	effect.visibility_aabb=AABB(Vector3(-28,-26,-28),Vector3(56,44,56))
	effect.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	effect.layers=2
	var mat=ParticleProcessMaterial.new()
	mat.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mat.emission_box_extents=Vector3(12,1,12)
	effect.process_material=mat
	var drop=QuadMesh.new()
	drop.material=ShaderMaterial.new()
	drop.material.shader=preload("res://art/rain.gdshader")
	effect.draw_pass_1=drop
	city.add_child(effect)
	storms=effect
func save_preferences():
	if preferences.dirty and not preferences.save():
		sim.tell("No se pudieron guardar los ajustes del equipo")
func screen(id):
	if ui.page in ["Ajustes","Radio"]: save_preferences()
	cover.restore(self)
	if ui.page=="Foto": stop_photo()
	if id=="Foto": start_photo()
	if id!="":
		if is_instance_valid(ghost): ghost.hide()
		build_item=-1
	ui.show_screen(id)
	if quitting: return
	var context="club" if room and Atlas.kind(sim.world(),city.open_lot)=="music" else "vida"
	match id:
		"Portada","Mundos": context="menu"
		"Personaje": context="personaje"
		"Construir": context="construir"
	music.select_context(context)
func start_world(w,initial=0):
	sim.start(w,initial)
	reload_world()
	screen("Personaje")
func dawn():
	if sim.day()%sim.s.length==0: reload_world()
	Save.save(0,sim.s,"Guardado automático")
func reload_world():
	tea=null
	memorial=null
	cover.restore(self)
	if portrait: unpose()
	if city:
		remove_child(city)
		city.queue_free()
	room=null
	nursery_views.clear()
	waiting_cot=null
	companions.clear()
	people.clear()
	build_item=-1
	redo_stack.clear()
	city=City.new()
	add_child(city)
	city.paint(sim.world(),sim.season())
	precipitation()
	streetlights.clear()
	for pos in city.lamps:
		var light=OmniLight3D.new()
		light.position=pos
		light.light_color=Color("ffb563")
		light.light_energy=4.5
		light.omni_range=7
		light.distance_fade_enabled=true
		light.distance_fade_begin=22
		city.add_child(light)
		streetlights.append(light)
	for p in sim.s.people:
		if p.world==sim.world() and p.alive and not sim.Nursery.young(p): spawn(p)
	refresh_pets()
	sync_taxi()
	var tasks=sim.player().tasks
	if tasks and tasks.front().has("cook_lot"): tasks.front().resume=true
	if tasks and (tasks.front().has("furn") or tasks.front().has("care_child") or tasks.front().has("birth_due")): tasks.front().reveal=true
	go_to_person()
	update_sky(true)
	screen("")
func remove_resident(id,first_new):
	if people.has(id):
		people[id].queue_free()
		people.erase(id)
	for index in range(first_new,sim.s.people.size()):
		var p=sim.s.people[index]
		if p.world==sim.world(): spawn(p)

func update_child(id):
	var p=sim.s.people[id]
	if nursery_views.has(id):
		nursery_views[id].queue_free()
		nursery_views.erase(id)
	if p.world!=sim.world(): return
	if not sim.Nursery.young(p):
		if not people.has(id): spawn(p)
		return
	if not room or p.family!=sim.player().family or city.open_lot!=sim.Nursery.lot(sim,p): return
	var model=NurseryView.new()
	room.add_child(model)
	model.setup(p)
	nursery_views[id]=model
func redress(id):
	if not people.has(id): return
	var old=people[id]
	var at=old.transform
	spawn(sim.s.people[id])
	people[id].transform=at
	people[id].phase=old.phase
	people[id].stride_cycle.steps=old.stride_cycle.steps
	people[id].visible=old.visible
	people[id].face_time=old.face_time

func spawn(p):
	if p.id in people:
		people[p.id].queue_free()
	var actor=preload("actor.gd").new()
	city.add_child(actor)
	people[p.id]=actor
	actor.dress(sim.Wardrobe.for_season(p,sim.s.active,city.season))
	actor.position=p.pos
	actor.rotation.y=1.07 if p.id==0 else (-1.22 if p.id==1 else p.id*2.7)
	Ground.attach(actor)
	Ground.settle(actor,city.sea)
func refresh_pets():
	pet_camera=-1
	for model in companions:
		if is_instance_valid(model): model.queue_free()
	companions.clear()
	var h=sim.household()
	sim.Pets.ensure(h)
	for pet in h.pets:
		var actor=preload("companion.gd").new()
		city.add_child(actor)
		actor.setup(pet,sim.s.time)
		actor.position=people[sim.s.active].position+Vector3(.58,0.,.39)
		companions.append(actor)
	update_pets(0.,true)
func update_pets(dt,snap_to_owner=false):
	var h=sim.household()
	if h.pets.size()!=companions.size():
		refresh_pets()
		return
	var p=sim.player()
	var owner=people[sim.s.active]
	var tanks=0
	var walkers=0
	for i in companions.size():
		var model=companions[i]
		var pet=h.pets[i]
		var playing=not p.tasks.is_empty() and p.tasks[0].get("pet_tag",-1)==pet.tag
		model.visible=not model.home_only or (room!=null and city.open_lot==h.lot and h.world==sim.world())
		if not model.visible: continue
		model.grow(pet,sim.s.time)
		var place=Vector3((.76+.23*(walkers/2))*(1 if walkers%2==0 else -1),0,.46-(walkers/2)*.86)
		var goal=owner.position+place.rotated(Vector3.UP,owner.rotation.y-.7)
		if model.home_only:
			goal=room.to_global(Vector3(1.34+.91*(tanks%3),.207,1.98-.56*(tanks/3)))
			tanks+=1
			model.rotation.y=room.rotation.y+PI
		else:
			walkers+=1
		if snap_to_owner or model.position.distance_to(goal)>7.:
			model.position=goal
			if not model.home_only:
				var aim=owner.position-goal
				model.rotation.y=atan2(aim.x,aim.z)
		model.move_pet(dt,pet,goal,owner.position,playing)
		if i==pet_camera: focus=pet_focus(model)
func pet_focus(model):
	var center=.41 if model.kind=="Pez" else (.27 if model.kind=="Ave" else .318)
	return model.position+Vector3.UP*(center*model.scale.y)
func pet_yaw(model):
	# Keep the owner and other pets out of the foreground, even in a paused game.
	if model.home_only: return room.rotation.y+PI-.15
	var preferred=model.rotation.y
	var result=preferred
	var best=INF
	for offset in [.43,-.43,.79,-.79,1.14,-1.14,1.61,-1.61]:
		var angle=preferred+offset
		var forward=Vector3(sin(angle),0.,cos(angle))
		var cost=absf(offset)*.12
		for other in companions+people.values():
			if other==model or not other.visible: continue
			var delta=other.position-model.position
			var depth=delta.dot(forward)
			if depth<=.01 or depth>distance+.21: continue
			var clearance=absf(forward.cross(delta).y)
			cost+=maxf(0.,.61-clearance)*2.1
		if cost<best:
			result=angle
			best=cost
	return result
func see_pet(index):
	var h=sim.household()
	if index<0 or index>=h.pets.size(): return
	if h.pets.size()!=companions.size(): refresh_pets()
	if companions[index].home_only:
		if sim.world()!=h.world:
			sim.tell("La mascota está en casa")
			return
		if room==null or city.open_lot!=h.lot: inside(h.lot)
		update_pets(0.,true)
	screen("")
	follow=false
	pet_camera=index
	var model=companions[index]
	focus=pet_focus(model)
	pitch=.285 if not model.home_only else .17
	distance=maxf(1.26,model.scale.y*1.83)
	yaw=pet_yaw(model)
	view()
func go_to_person():
	pet_camera=-1
	var person=sim.player()
	if VisitView.focus(self,true): return
	if NurseryView.ready(person) or sim.Nursery.Birth.ready(person):
		person.tasks[0].reveal=true
		NurseryView.reveal(self,person)
		return
	if Use.ready(person):
		person.tasks[0].reveal=true
		Use.frame(self,person)
		return
	if room:
		outside()
		screen("")
	focus=sim.player().pos+Vector3.UP*1.22
	yaw=-0.16
	pitch=0.135
	distance=6.9
	follow=true
	view()
func view():
	pitch=clampf(pitch,-0.16,1.565)
	distance=clampf(distance,1.25,93)
	var axis=Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))
	var tracking=city and not room and (follow or pet_camera>=0) and cover.world<0
	var radius=city.follow_distance(focus,axis,distance) if tracking else distance
	cam.position=focus+axis*radius
	if city: city.place_camera(cam.position,focus,tracking)
	cam.position.y=maxf(cam.position.y,0.43)
	cam.look_at(focus)
	if room: room.camera_changed(cam.position)
func map_view():
	pet_camera=-1
	if room: outside()
	focus=Vector3.ZERO
	follow=false
	pitch=1.56
	yaw=0
	distance=92
	view()
func visit(i):
	pet_camera=-1
	if room: outside()
	follow=false
	focus=Atlas.center(i)+Vector3.UP*1.18
	distance=13
	pitch=0.78
	yaw=0.18 if Atlas.face(i)==1 else PI+0.18
	view()
	screen("")
func room_key(): return "%s/%s"%[sim.world(),city.open_lot]
func inside(i):
	if Atlas.kind(sim.world(),i)=="garden":
		visit(i)
		return
	if room: outside()
	visit(i)
	city.open_lot=i
	city.shells[i].hide()
	city.trim_trees(i)
	distance=11.2
	pitch=1.03
	redo_stack.clear()
	remodel()
	view()
	screen("")
func remodel():
	tea=null
	if room: room.queue_free()
	room=Interior.new()
	city.add_child(room)
	if not sim.s.furniture.has(room_key()): sim.s.furniture[room_key()]=[]
	room.build(sim.world(),city.open_lot,sim.s.furniture[room_key()])
	nursery_views.clear()
	waiting_cot=null
	for id in sim.s.get("little_ones",[]): update_child(id)
	room.camera_changed(cam.position)
func outside():
	tea=null
	nursery_views.clear()
	waiting_cot=null
	pet_camera=-1
	room.queue_free()
	room=null
	city.shells[city.open_lot].show()
	city.trim_trees(-1)
	city.open_lot=-1
	build_item=-1
func undo(redone=false):
	var list=sim.s.furniture[room_key()]
	if redone:
		if redo_stack.is_empty(): return
		var e=redo_stack.back()
		if Use.blocks_route(sim,city.open_lot,e):
			sim.tell("La colocación bloquearía un recorrido en curso")
			return
		if not sim.spend(Interior.ITEMS[e.kind][1]): return
		list.append(redo_stack.pop_back())
	elif not list.is_empty():
		var last=list.back()
		if Use.reserved(sim,sim.player(),city.open_lot,last.pos,last.kind):
			sim.tell("Termina o cancela la acción antes de retirar este mueble")
			return
		var e=list.pop_back()
		redo_stack.append(e)
		sim.household().money+=Interior.ITEMS[e.kind][1]
	remodel()
	ui.refresh()
	if ui.page=="Construir": ui.list_items()
func plan_placement(pos):
	if not room or build_item<0: return {}
	var local_origin=room.to_local(cam.project_ray_origin(pos))
	var local_ray=room.global_basis.inverse()*cam.project_ray_normal(pos)
	var result=Placement.project(build_item,build_angle,local_origin,local_ray,room.places,Input.is_key_pressed(KEY_SHIFT))
	if result and result.error=="" and Use.blocks_route(sim,city.open_lot,result): result.error="Deja libre el paso del personaje"
	return result
func preview_item(pos):
	if not room or build_item<0 or ui.page!="":
		if is_instance_valid(ghost): ghost.hide()
		return
	if not is_instance_valid(ghost) or ghost.get_parent()!=room:
		ghost=Preview.new()
		room.add_child(ghost)
	if ghost.selection!=build_item or ghost.tint!=build_color: ghost.show_item(build_item,build_color)
	var choice=plan_placement(pos)
	ghost.update_choice(choice,sim.household().money>=Interior.ITEMS[build_item][1])
func purchase_item(pos):
	var entry=plan_placement(pos)
	if entry.is_empty(): return false
	if entry.error!="":
		sim.tell(entry.error)
		return false
	if not sim.spend(Interior.ITEMS[build_item][1]): return false
	entry.erase("error")
	entry.color=build_color
	sim.s.furniture[room_key()].append(entry)
	redo_stack.clear()
	remodel()
	ui.refresh()
	return true
func kitchen_station(lot,local_spot,turn):
	var angle=PI if Atlas.face(lot)<0 else 0.
	var at=local_spot+Vector3(0,0,.62).rotated(Vector3.UP,turn)
	at.y=.19
	return {"door":Atlas.doorstep(lot),"spot":Atlas.center(lot)+at.rotated(Vector3.UP,angle),"facing":angle+turn+PI,"lot":lot}
func default_station():
	if room:
		for entry in room.places:
			if entry[0] in [6,21]:
				return kitchen_station(city.open_lot,entry[1],entry[2])
	var h=sim.household()
	if sim.world()!=h.world: return {}
	return kitchen_station(h.lot,Interior.HEARTH,0.)
func reveal_kitchen(p):
	if p.tasks.is_empty(): return
	var t=p.tasks[0]
	if not t.has("cook_lot") or not t.path.is_empty() or t.get("approach",0)>0: return
	if t.get("shown",false) and room and city.open_lot==t.cook_lot: return
	if t.get("shown",false) and not t.get("resume",false): return
	t.resume=false
	t.shown=true
	if room==null or city.open_lot!=t.cook_lot: inside(t.cook_lot)
	pet_camera=-1
	follow=false
	var chef=people[p.id]
	chef.position=t.indoors
	chef.rotation.y=t.facing
	focus=t.indoors+Vector3.UP*1.04
	yaw=t.facing-PI-.91
	pitch=.29
	distance=2.86
	view()
func ground(pos):
	var ray=cam.project_ray_normal(pos)
	return Plane(Vector3.UP,0.14).intersects_ray(cam.project_ray_origin(pos),ray)
func use_object(entry,verb):
	if not sim.queue(sim.player(),verb,Atlas.doorstep(city.open_lot),25,-1,18 if verb=="Bailar" else -1):
		sim.tell("La cola de acciones está llena")
		return false
	var t=sim.player().tasks.back()
	t.indoors=room.to_global(entry[1]+Vector3(0,.01,.49).rotated(Vector3.UP,entry[2]))
	t.facing=room.rotation.y+entry[2]+PI
	t.item_lot=city.open_lot
	sim.tell(Interior.ITEMS[entry[0]][0]+" · "+verb)
	return true
func click(pos):
	if room and build_item>=0:
		purchase_item(pos)
		return
	for index in companions.size():
		var animal=companions[index]
		if animal.visible and not cam.is_position_behind(animal.position) and cam.unproject_position(pet_focus(animal)).distance_to(pos)<32:
			ui.pet_id=index
			screen("Mascotas")
			return
	if room:
		var ray=room.global_basis.inverse()*cam.project_ray_normal(pos)
		var origin=room.to_local(cam.project_ray_origin(pos))
		for id in nursery_views:
			var at=nursery_views[id].position
			var child=nursery_views[id].figure
			if child.age and (child.position*Vector3(1.,0.,1.)).length()>.22:
				var center=at+child.position*Vector3(1.,0.,1.)
				if AABB(center-Vector3(.22,0.,.22),Vector3(.44,.62*child.tall,.44)).intersects_ray(origin,ray)!=null:
					ui.show_child(id)
					return
			if AABB(at-Vector3(.485,0,.25),Vector3(.97,1.02,.5)).intersects_ray(origin,ray)!=null:
				ui.show_child(id)
				return
		var selection=Use.hit(room.places,origin,ray)
		if selection:
			var entry=selection.entry
			var verb=Interior.ITEMS[entry[0]][2]
			if verb=="Armario": screen("Armario")
			elif entry[0]==10:
				ui.speaker=entry
				screen("Radio")
			elif verb=="Cocinar":
				ui.recipes(kitchen_station(city.open_lot,entry[1],entry[2]))
			elif entry[0] in Use.PROFILES:
				var station=Use.locate(sim,sim.player(),city.open_lot,entry,selection.x)
				Use.order(sim,sim.player(),station)
			else: use_object(entry,verb)
		else:
			var hit=Placement.plane_hit(origin,ray,Placement.FLOOR)
			if hit!=null:
				if not Placement.AREA.has_point(Vector2(hit.x,hit.z)): ui.exit_room()
				else: Use.go(sim,sim.player(),city.open_lot,room.to_global(hit))
		return
	var point=ground(pos)
	if point==null: return

	for id in people:
		var body=people[id]
		if not body.visible or cam.is_position_behind(body.position): continue
		var feet=cam.unproject_position(body.position)
		var top=cam.unproject_position(body.position+Vector3.UP*1.8)
		if Geometry2D.get_closest_point_to_segment(pos,feet,top).distance_to(pos)<clampf(feet.distance_to(top)*0.14,9,38):
			if id==sim.s.active: screen("Acciones")
			else:
				ui.other=id
				screen("Contacto")
			return
	var origin=cam.project_ray_origin(pos)
	var ray=cam.project_ray_normal(pos)
	var best=INF
	var picked=-1
	for i in 20:
		var c=Atlas.center(i)
		var hit=AABB(c+Vector3(-4.3,0,-3.45-Atlas.face(i)),Vector3(8.6,4.7,6.9)).intersects_ray(origin,ray)
		if hit!=null and hit.distance_to(origin)<best and Atlas.kind(sim.world(),i)!="garden":
			picked=i
			best=hit.distance_to(origin)
	if picked>=0:
		ui.lot=picked
		screen("Solar")
	elif absf(point.x)<46 and point.z> -38 and point.z<(48 if city.sea else 38):
		sim.queue(sim.player(),"Caminar",point,1)
func update_sky(force=false):
	atmosphere.apply(self,force)
func weather_view(dt):
	if storms.emitting:
		storms.global_position=Vector3(focus.x+atmosphere.state.wind*.065,11.,focus.z)
		storms.draw_pass_1.material.set_shader_parameter("room",room.global_position if room else Vector3(999,0,999))
	atmosphere.puddles(self,dt)
func _unhandled_input(event):
	if quitting: return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE:
			if build_item>=0:
				build_item=-1
				screen("Construir")
			elif ui.page=="Portada": return
			elif ui.page!="": screen("")
			elif room: ui.exit_room()
			else: screen("Menú")
			return
		if ui.page=="Foto":
			match event.keycode:
				KEY_H: ui.overlay.visible=not ui.overlay.visible
				KEY_F12: photograph()
				KEY_P: screen("")
			return
		if ui.page!="": return
		match event.keycode:
			KEY_P: screen("Foto")
			KEY_T: screen("Teléfono")
			KEY_R:
				if build_item>=0: build_angle+=PI/2
				else: ui.recipes()
			KEY_SPACE: sim.s.speed=1 if not sim.s.speed else 0
			KEY_1: sim.s.speed=1
			KEY_2: sim.s.speed=4
			KEY_3: sim.s.speed=12
			KEY_F: go_to_person()
			KEY_TAB: screen("Hogar")
			KEY_B: screen("Construir")
			KEY_C: map_view()
			KEY_M: screen("Mapa")
			KEY_Z:
				if event.ctrl_pressed and room: undo()
			KEY_Y:
				if event.ctrl_pressed and room: undo(true)
			KEY_F5: ui.save_slot(current_slot)
			KEY_F11: fullscreen()
			KEY_F12: photograph()
		ui.refresh()
	if portrait and ui.dresser: ui.dresser.gesture(event)
	if ui.page not in ["","Foto"]: return
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP: distance*=0.89
			MOUSE_BUTTON_WHEEL_DOWN: distance*=1.125
			MOUSE_BUTTON_LEFT:
				if ui.page=="": click(event.position)
		view()
	if event is InputEventMouseMotion and event.button_mask&MOUSE_BUTTON_MASK_RIGHT:
		yaw-=event.relative.x*0.005
		pitch+=event.relative.y*0.005
		view()
func fullscreen():
	var full=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
	preferences.fullscreen=not full
	preferences.dirty=true
	save_preferences()
var previous_view={}
var exposing=false
var lens_distance=4.
var bokeh=.03
func start_photo():
	previous_view={"pet":pet_camera,"focus":focus,"yaw":yaw,"pitch":pitch,"distance":distance,"follow":follow,
		"attributes":cam.attributes,"fov":cam.fov,"precipitation":storms.speed_scale}
	pet_camera=-1
	follow=false
	storms.speed_scale=0
	cam.attributes=CameraAttributesPractical.new()
	lens_distance=distance
	bokeh=.03
	focus_lens()
func focus_lens():
	var attr=cam.attributes
	if attr==null or RenderingServer.get_current_rendering_method()=="gl_compatibility": return
	var depth=maxf(.3,lens_distance*.20)
	attr.dof_blur_far_enabled=bokeh>0
	attr.dof_blur_far_distance=lens_distance+depth
	attr.dof_blur_far_transition=maxf(.25,lens_distance*.31)
	attr.dof_blur_near_enabled=bokeh>0
	attr.dof_blur_near_distance=maxf(.05,lens_distance-depth-lens_distance*.3)
	attr.dof_blur_near_transition=lens_distance*.3
	attr.dof_blur_amount=bokeh
func stop_photo():
	if previous_view.is_empty(): return
	focus=previous_view.focus
	pitch=previous_view.pitch
	yaw=previous_view.yaw
	distance=previous_view.distance
	follow=previous_view.follow
	pet_camera=previous_view.pet
	cam.attributes=previous_view.attributes
	cam.fov=previous_view.fov
	storms.speed_scale=previous_view.precipitation
	previous_view.clear()
	view()
func photograph():
	if exposing: return ""
	exposing=true
	ui.hide()
	await RenderingServer.frame_post_draw
	var filename="user://foto-"+Time.get_datetime_string_from_system().replace(":","-")
	var path=filename+".png"
	var i=1
	while FileAccess.file_exists(path):
		path=filename+"-"+str(i)+".png"
		i+=1
	var err=get_viewport().get_texture().get_image().save_png(path)
	ui.show()
	exposing=false
	if err==OK:
		sim.tell("Foto guardada · "+ProjectSettings.globalize_path(path))
		return path
	sim.tell("Error al guardar la foto. Comprueba el espacio disponible.")
	return ""
func _process(dt):
	if not city: return
	if not frozen: advance_frame(dt)
	# Align precipitation and puddles to the camera pose that will be drawn.
	weather_view(dt)

func sync_taxi():
	var service={}
	for id in people:
		var p=sim.s.people[id]
		var trip=sim.Taxi.current(p)
		if trip and trip.phase!=sim.Taxi.EXIT:
			service=trip
		var node=people[id]
		var riding=trip and trip.phase==sim.Taxi.RIDING
		if riding:
			node.position=sim.Taxi.sample(trip,lerpf(trip.previous,trip.distance,accum))
			node.hide()
		elif not node.visible:
			node.position=p.pos
			node.show()
	city.service(service,accum)

func display_memorial(dt):
	var rite=sim.s.get("vigils",{}).get(sim.household().id,{})
	if room or sim.household().world!=sim.world() or rite.get("start",-1)<0:
		if memorial:
			memorial.queue_free()
			memorial=null
		return
	if not memorial or memorial.departed!=rite.id:
		if memorial: memorial.queue_free()
		memorial=preload("memorial.gd").new()
		city.add_child(memorial)
		memorial.setup(self,rite)
	memorial.perform(self,rite,dt)

func advance_frame(dt):
	dt=minf(dt,0.15)
	if ui.page in ["Portada","Mundos"]:
		if cover.scene==city:
			for id in people: people[id].animate(dt,false,"")
		cover.animate(self,dt)
		return
	if ui.page not in ["","Foto"]: return
	var dir=Vector3(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_E))-float(Input.is_key_pressed(KEY_Q)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
	if dir.length_squared()>0:
		pet_camera=-1
		follow=false
		focus+=dir.rotated(Vector3.UP,yaw)*dt*maxf(3,distance*0.71)
		focus=focus.clamp(Vector3(-48,0.23,-39),Vector3(48,48,48 if city.sea else 39))
	if ui.page=="Foto":
		view()
		return
	var time=dt*sim.s.speed
	storms.speed_scale=minf(sim.s.speed,2.0)
	if time>0:
		accum+=time*1.5
		while accum>=1:
			accum-=1
			sim.tick()
			update_sky()
			ui.refresh()
		sync_taxi()
		city.motion(time)
		reveal_kitchen(sim.player())
		if not sim.Visits.current(sim,sim.player()): Use.frame(self,sim.player())
		VisitView.focus(self)
		NurseryView.reveal(self,sim.player())
	var beds={}
	var studying={}
	for id in people:
		var p=sim.s.people[id]
		var node=people[id]
		if not node.visible: continue
		var previous=node.position
		var target=p.pos
		var seat={}
		var progress=-1.
		var visual_time=minf(time,dt*2.)
		var stepping=false
		var task=p.tasks.front() if p.tasks else {}
		var event=sim.Visits.current(sim,p) if task.has("visit_home") else {}
		var at_home=room and (p.family==sim.player().family or (event and event.lot==city.open_lot))
		if at_home and task.get("walk_lot",-1)==city.open_lot and (NurseryView.ready(p) or sim.Nursery.Birth.ready(p)):
			node.position=task.walk[-1]
			node.rotation.y=task.facing
			target=node.position
		elif at_home and Use.ready(p) and p.tasks.front().furn.lot==city.open_lot:
			seat=p.tasks.front().furn
			var restore=task.left<Use.SPANS[seat.pose]-4 or sim.s.speed==0 or (event and event.stage==sim.Visits.TEA and event.elapsed>=2)
			var approach=task.walk[-1] if task.has("walk") else seat.position
			progress=node.settling(seat,approach,visual_time,task.left==1,restore)
			target=node.position
			if seat.kind==7: studying[seat.origin]=1.-float(p.tasks.front().left)/Use.SPANS.study
			if seat.kind==1: beds[seat.origin]=beds.get(seat.origin,0)|(1<<seat.slot)
		elif at_home and node.contact and node.contact.lot==city.open_lot and node.seated>0. and not (task.has("cook_lot") and task.approach==0):
			seat=node.contact
			progress=node.settling(seat,node.standing_at,visual_time,true)
			target=node.position
		elif at_home and task.get("walk_lot",-1)==city.open_lot and task.path.is_empty() and (task.approach>0 or task.verb=="Caminar" or event):
			target=Use.Walk.sample(task,accum)
			var direction=target-node.position
			stepping=task.approach>0 and direction.length_squared()>.000001
			if stepping: node.rotation.y=lerp_angle(node.rotation.y,atan2(direction.x,direction.z),minf(1,dt*13))
			node.position=target
		elif at_home and p.get("rest_lot",-1)==city.open_lot and p.pos.distance_to(Atlas.doorstep(city.open_lot))<1.6 and not task.has("indoors"):
			target=p.rest_point
		elif room and not event and id==sim.s.active and p.pos.distance_to(Atlas.doorstep(city.open_lot))<1.6:
			target=room.to_global(Vector3(0,0.19,1.65))
			if p.tasks and p.tasks[0].has("indoors"):
				var destination=p.tasks[0]
				var lot=destination.get("cook_lot",destination.get("item_lot",destination.get("furn",{}).get("lot",-1)))
				if lot==city.open_lot: target=destination.indoors
		var street=not room and not seat
		var on_route=street and task and not task.path.is_empty()
		if on_route: target=sim.walk_preview(p,task,accum)
		var delta=target-node.position
		var walking=delta.length_squared()>(.0000001 if street else .0025)
		if walking and time>0:
			node.position=node.position.move_toward(target,time*(2.15 if on_route else 3.35))
			node.rotation.y=lerp_angle(node.rotation.y,atan2(delta.x,delta.z),minf(1,dt*11))
		elif not seat and not stepping and room and p.tasks and p.tasks[0].has("facing") and time>0:
			node.rotation.y=lerp_angle(node.rotation.y,p.tasks[0].facing,minf(1,dt*7))
		elif p.tasks and p.tasks[0].other in people and time>0:
			var partner=people[p.tasks[0].other]
			var offset=partner.position-node.position
			if offset.length_squared()>0.02 and offset.length_squared()<9:
				node.rotation.y=lerp_angle(node.rotation.y,atan2(offset.x,offset.z),minf(1,dt*7))
		if seat or node.seated>0 or node.position.distance_squared_to(cam.position)<1100:
			node.glance=move_toward(node.glance,Use.companion(sim,p,seat) if seat else 0.,visual_time*1.6)
			node.feeling=sim.mood(p)
			if p.tasks and p.tasks[0].has("recipe"): node.course=sim.Kitchen.recipes()[p.tasks[0].recipe].category
			var verb=p.tasks[0].verb if p.tasks else ""
			var look=Vector2.ZERO
			if not walking and task and task.other in people:
				var peer=people[task.other]
				var eyes=peer.position-node.position
				if peer.visible and eyes.length_squared()<9.:
					var height_diff=sim.Age.height(p)-sim.Age.height(sim.s.people[task.other])
					look.x=clampf(atan2(.86*height_diff,maxf(.4,eyes.length())),float(-.54),.54)
					look.y=clampf(wrapf(atan2(eyes.x,eyes.z)-node.rotation.y,-PI,PI),-.62,.62)
			node.attention=node.attention.lerp(look,1.-exp(-9.*visual_time))
			if task.get("listening",false) and task.other in people and node.position.distance_to(people[task.other].position)<1.9: verb="Escuchar un relato"
			if walking or on_route: verb=""
			if verb=="Cocinar" and (room==null or p.id!=sim.s.active or p.tasks[0].get("cook_lot",-1)!=city.open_lot or not p.tasks[0].path.is_empty()): verb=""
			if verb=="Dormir" and not seat: verb=""
			if seat and not Use.ready(p): verb=Interior.ITEMS[seat.kind][2]
			var metres=previous.distance_to(node.position) if street or stepping else -1.
			node.animate(visual_time,walking or stepping,verb,seat,task.get("left",0),progress,metres)
			if event and event.stage==sim.Visits.HELLO: VisitView.wave(node,p,event,self,visual_time)
			if street: Ground.settle(node,city.sea)
			else: node.contact_shade.hide()
	if room:
		room.activity(beds,studying)
		NurseryView.update_waiting(self,minf(time,dt*2.))
		for model in nursery_views.values(): model.animate(self,minf(time,dt*2.))
	VisitView.update(self)
	display_memorial(minf(time,dt*2))
	update_pets(minf(time,dt*2))
	if follow: focus=people[sim.s.active].position+Vector3.UP*1.19
	view()
	preview_item(get_viewport().get_mouse_position())
func check_home_interactions():
	var lot=city.open_lot
	var person=sim.player()
	var peer=sim.s.people[sim.household().members[1]]
	var auto=sim.s.autonomy
	var rate=sim.s.speed
	sim.s.autonomy=false
	sim.s.speed=4
	person.tasks.clear()
	peer.tasks.clear()
	var local_floor=Vector3(-.84,.18,.39)
	click(cam.unproject_position(room.to_global(local_floor)))
	if not person.tasks or person.tasks.front().verb!="Caminar": return false
	for k in [1,7]:
		if k==1:
			for j in 100:
				if not person.tasks: break
				sim.tick()
			if person.get("rest_lot",-1)!=lot or person.rest_point.distance_to(room.to_global(local_floor))>.09: return false
		var entry=room.places.filter(func(item):return item[0]==k)[0]
		var point=room.to_global(entry[1]+Vector3(0,.61,0))
		click(cam.unproject_position(point))
		if person.tasks.is_empty() or person.tasks[0].get("furn",{}).get("kind",-1)!=k: return false
		if k==1 and not Use.home(sim,peer,"Dormir",false): return false
		frozen=false
		for j in 160:
			_process(.10)
			if Use.ready(person) and people[person.id].seated>=.99 and (k==7 or Use.ready(peer)): break
		frozen=true
		if not Use.ready(person) or people[person.id].seated<.99: return false
		if k==1:
			if room.linen[entry[1]].mask!=3 or people[person.id].position.distance_to(people[peer.id].position)<.65: return false
			peer.tasks.clear()
		elif not room.screens[entry[1]].visible: return false
		person.tasks.clear()
		frozen=false
		_process(.1)
		frozen=true
		if k==1 and room.linen[entry[1]].mask!=0: return false
		if k==7 and room.screens[entry[1]].visible: return false
		inside(lot)
	sim.s.speed=rate
	sim.s.autonomy=auto
	return true

func run_qa():
	frozen=true
	for i in 6:
		sim.start(i)
		reload_world()
		for lot in 20:
			visit(lot)
			inside(lot)
			if room: outside()
		for tab in ui.sections: screen(tab)
		if i==0:
			screen("")
			ui.recipes()
			ui.kitchen_panel.show_recipe(149)
			ui.kitchen_panel.storage()
			ui.kitchen_panel.order(0)
			var chef=sim.player()
			if not chef.tasks or not chef.tasks.front().has("cook_lot"):
				get_tree().quit(13)
				return
			for step in 120:
				if not chef.tasks.front().path and chef.tasks.front().get("approach",0)==0: break
				sim.tick()
			reveal_kitchen(chef)
			if not room or city.open_lot!=sim.household().lot or not chef.tasks.front().get("shown",false):
				get_tree().quit(14)
				return
			chef.tasks.clear()
			inside(sim.household().lot)
			if not check_home_interactions():
				push_error("Error al compartir cama o estudiar en el escritorio")
				get_tree().quit(16)
				return
			sim.player().erase("rest_lot")
			sim.s.people[sim.household().members[1]].erase("rest_lot")
			print("FURNITURE_INTERACTION_OK")
			outside()
			screen("")
			if not sim.adopt(0,"Sol"):
				get_tree().quit(11)
				return
			refresh_pets()
			screen("Mascotas")
			screen("")
			if companions.size()!=1 or not companions[0].visible:
				get_tree().quit(12)
				return
			print("KITCHEN_UI_OK PET_UI_OK")
			var pos=cam.position
			var fov=cam.fov
			var moment=sim.s.time
			screen("Foto")
			distance=3.0
			cam.fov=64
			view()
			screen("")
			if cam.fov!=fov or not cam.position.is_equal_approx(pos) or cam.attributes!=null or moment!=sim.s.time:
				push_error("No se restauró la cámara")
				get_tree().quit(7)
				return
			screen("Personaje")
			ui.dresser.pick("hair",3)
			ui.dresser.controls["Nose"].value=.46
			screen("")
			if sim.player().hair==3 or sim.player().has("Nose"):
				push_error("Editar y cancelar modificó la partida")
				get_tree().quit(8)
				return
			screen("Personaje")
			for tab in ui.dresser.PAGES.size(): ui.dresser.choose(tab)
			ui.dresser.pick("hair",2)
			ui.dresser.controls["Nose"].value=.35
			ui.dresser.accept()
			if sim.player().hair!=2 or not is_equal_approx(sim.player().Nose,.35):
				push_error("No se guardó la edición de rostro")
				get_tree().quit(9)
				return
			print("CAMERA_OK EDITOR_OK")
			screen("Armario")
			ui.open_clothes()
			ui.dresser.selected(1,"occasion")
			ui.dresser.selected(7,"cut")
			ui.dresser.accept()
			if sim.player().occasion!=1 or sim.player().cut!=7 or not sim.player().looks.has(0):
				push_error("No se guardó el conjunto")
				get_tree().quit(20)
				return
			screen("Radio")
			ui.radio_panel.switch_channel(1)
			ui.radio_panel.pick_song(2)
			if music.current.id!="azotea" or music.station!="brisa":
				push_error("Error al elegir una pista")
				get_tree().quit(21)
				return
			ui.radio_panel.skip()
			if music.current.id!="ventanas":
				get_tree().quit(22)
				return
			ui.radio_panel.toggle()
			screen("")
			print("WARDROBE_UI_OK RADIO_UI_OK")
			var before_time=sim.s.time
			sim.s.time=21*1440+13*60+17
			update_sky()
			screen("El tiempo")
			var panel=ui.forecast_panel
			panel.show_world(4)
			if panel.days.size()!=5 or panel.hours.size()!=5 or sim.world()!=0 or panel.outfit_button!=null:
				push_error("La previsión no conserva la ciudad activa")
				get_tree().quit(23)
				return
			panel.show_world(sim.world())
			if not panel.outfit_button or panel.summary.kind!=sim.Climate.SNOW or storms.name!="snow":
				push_error("Falta la opción de invierno en la previsión")
				get_tree().quit(24)
				return
			panel.outfit_button.pressed.emit()
			ui.dresser.accept()
			var owner=sim.player()
			if owner.occasion!=7 or not owner.looks.has(7) or not owner.looks.has(1) or ui.page!="":
				push_error("El cambio de ropa perdió un conjunto")
				get_tree().quit(25)
				return
			if owner.suit!=4 or owner.shoe!=2 or not people[owner.id].rig.has_node("Scarf"):
				push_error("Falta una prenda de invierno en el personaje")
				get_tree().quit(26)
				return
			print("WINTER_MESH_OK")
			sim.s.time=before_time
			update_sky()
			print("CLIMATE_OK WINTER_OK")
		if sim.household().lot<0 or people.size()<2:
			get_tree().quit(1)
			return
		inside(sim.household().lot)
		var prev=sim.household().money
		if ui.browse_text.is_empty() and ui.browse_group==0 and not ui.budget_only and Interior.Catalog.search("",0,false,0).size()!=Interior.ITEMS.size():
			get_tree().quit(5)
			return
		build_item=4
		var point=cam.unproject_position(room.to_global(Vector3(0,0.14,0)))
		preview_item(point)
		click(point)
		if purchase_item(point):
			get_tree().quit(6)
			return
		if sim.s.furniture[room_key()].size()!=1 or sim.household().money!=prev-83:
			push_error("No se pudo comprar la jardinera")
			get_tree().quit(2)
			return
		undo()
		if sim.household().money!=prev:
			get_tree().quit(3)
			return
		undo(true)
		if sim.s.furniture[room_key()].size()!=1 or sim.household().money!=prev-83:
			get_tree().quit(4)
			return
		undo()
		outside()
		print("CITY_OK ",i)
		await get_tree().process_frame
	screen("Mundos")
	cover.buttons[4].pressed.emit()
	cover.seasons[3].pressed.emit()
	var forecast=atmosphere.state
	cover.play.pressed.emit()
	ui.dresser.accept()
	if sim.day()!=0 or sim.world()!=4 or sim.season()!=3 or sim.s.weather!=sim.Climate.SNOW or forecast!=sim.forecast():
		push_error("La primera jornada no coincide con la estación elegida")
		get_tree().quit(27)
		return
	screen("El tiempo")
	if ui.forecast_panel.summary!=forecast or atmosphere.snow_mm<1. or not people[sim.s.active].rig.has_node("Scarf"):
		push_error("Falta el abrigo o el espesor de nieve al comenzar en invierno")
		get_tree().quit(28)
		return
	print("FIRST_DAY_WIN_OK")
	print("QA_OK")
	get_tree().quit()
func screenshots():
	frozen=true
	screen("")
	focus=Vector3(0,1.54,-3.77)
	pitch=0.075
	distance=6.94
	yaw=-0.18
	people[1].animate(0.2,false,"Conversar")
	view()
	await snap("09-Barrio")

	inside(sim.household().lot)
	await snap("13-Estudio")
	screen("Construir")
	await snap("14-Decoracion")
	ui.exit_room()
	screen("Personaje")
	await snap("15-Personaje")
	await city_photos()
func city_photos():
	screen("")
	sim.start(1)
	sim.s.time=17*60+38
	reload_world()
	focus=Vector3(-18,1.4,48.25)
	yaw=1.745
	pitch=0.133
	distance=12
	view()
	await snap("27-Orilla")
	focus=Vector3(22.4,1.03,54.32)
	yaw=2.64
	pitch=0.225
	distance=8.45
	view()
	await snap("28-Muelle")
	sim.start(2)
	reload_world()
	focus=Vector3(-2,3.48,0.07)
	yaw=1.48
	pitch=-0.119
	distance=8.7
	view()
	await snap("29-Centro")
	sim.s.time=20*60+38
	update_sky()
	ui.refresh()
	view()
	await snap("30-Noche")
	await close_game()
func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST: close_game()
func close_game(status=0):
	if quitting: return
	quitting=true
	save_preferences()
	frozen=true
	if ui.page=="Foto": stop_photo()
	if OS.get_environment("BRISA_CAPTURE")!="": print("CLOSE_REQUEST")
	music.stop()
	chime.stop()
	chime.stream=null
	# Allow the audio server to finish mixing queued streams before freeing them.
	if audio_enabled:
		# Two render frames can finish well before a single audio block on headless builds.
		await get_tree().create_timer(.25,true,false,true).timeout
	else:
		await get_tree().process_frame
	if DisplayServer.get_name()!="headless":
		# Release viewport textures and skinned instances before the rendering server stops.
		ui.hide()
		if ui.avatar:
			ui.avatar.queue_free()
			ui.avatar=null
		if portrait: unpose()
		cover.restore(self)
		if city:
			city.queue_free()
			city=null
		people.clear()
		await get_tree().process_frame
		await get_tree().process_frame
		# A final draw can queue background shader jobs even after freeing the city.
		# Stop submitting frames and wait behind queued low-priority work before
		# Godot asks every worker to detach from the scripting languages.
		RenderingServer.set_render_loop_enabled(false)
		RenderingServer.force_sync()
		var fence=WorkerThreadPool.add_task(func(): pass,false,"Finish rendering")
		while not WorkerThreadPool.is_task_completed(fence):
			await get_tree().process_frame
		WorkerThreadPool.wait_for_task_completion(fence)
	if OS.get_environment("BRISA_CAPTURE")!="": print("CLOSE_READY")
	get_tree().quit(status)
func audio_check():
	frozen=true
	music.tune("brisa")
	music.select_context("vida")
	for i in 3:
		if i: music.advance()
		var song=music.current.id
		await get_tree().create_timer(.2).timeout
		var deck=music.decks[music.active]
		if not deck.playing or deck.get_playback_position()<=0:
			push_error("No hay reproducción de "+song)
			await close_game(1)
			return
		print("AUDIO_OK ",song)
	if "--check-local-song" in OS.get_cmdline_user_args():
		screen("Radio")
		ui.radio_panel.rescan()
		var index=ui.radio_panel.keys.find("radio_jazz_lounge")
		ui.radio_panel.switch_channel(index+1)
		await get_tree().create_timer(.25).timeout
		var active=music.decks[music.active]
		if music.current.title!="Noche azul" or not music.current.path.begins_with("user://Musica/") or not active.playing or active.get_playback_position()<=0:
			push_error("Falló la prueba de radio del perfil local")
			await close_game(1)
			return
		print("PERSONAL_MUSIC_OK")
	chime.play()
	await get_tree().create_timer(.04).timeout
	if not chime.playing:
		push_error("No hay reproducción del clic")
		await close_game(1)
		return
	print("CLICK_OK")
	await close_game()
func _exit_tree():
	atmosphere.release()
	var model=preload("actor.gd")
	model.materials.clear()
	model.templates.clear()
	City.Studio.shapes.clear()
	City.Hills.surfaces.clear()
	City.Studio.prefabs.clear()
	City.Studio.foliage.clear()
	Interior.finishes.clear()
	Interior.Apt.Cloth.surfaces.clear()
	Interior.Apt.Cloth.materials.clear()
	preload("icons.gd").cache.clear()
	RenderingServer.force_sync()
	if OS.get_environment("BRISA_CAPTURE")!="": print("SYNC_OK")
func snap(label):
	for j in 2: await RenderingServer.frame_post_draw
	var out=OS.get_environment("BRISA_CAPTURE")
	if out!="": get_viewport().get_texture().get_image().save_png(out+"/"+label+".png")

func living_photos():
	screen("")
	sim.s.autonomy=false
	sim.s.time=16*60+17
	update_sky()
	sim.s.speed=4
	inside(sim.household().lot)
	var lot=city.open_lot
	var person=sim.player()
	var peer=sim.s.people[sim.household().members[1]]
	peer.pos=Atlas.doorstep(lot)
	for k in [0,7,18,1]:
		person.tasks.clear()
		peer.tasks.clear()
		var entry=room.places.filter(func(item):return item[0]==k)[0]
		var station=Use.locate(sim,person,lot,entry)
		var pair=k in [0,1]
		if k==7: Use.go(sim,peer,lot,room.to_global(Vector3(2.42,.18,-1.82)))
		if not Use.order(sim,person,station) or (pair and not Use.home(sim,peer,"Dormir" if k==1 else "Descansar",false)):
			push_error("No se pudo iniciar la actividad")
			get_tree().quit(17)
			return
		frozen=false
		for j in 160:
			_process(.1)
			if Use.ready(person) and people[person.id].seated>=.99 and (not pair or people[peer.id].seated>=.99): break
		if not Use.ready(person) or (pair and not Use.ready(peer)):
			push_error("No se ha completado el recorrido")
			get_tree().quit(18)
			return
		for step in (32 if k==7 else 5): _process(.1)
		frozen=true
		await snap({0:"77-Sofa",7:"78-Estudio",18:"79-Sillon",1:"80-Dormir"}[k])
		print("HOME_PHOTO_OK ",k)
	await close_game()

func home_photos():
	screen("")
	sim.s.time=16*60+32
	update_sky()
	inside(sim.household().lot)
	await snap("36-Vivienda")
	ui.hide()
	focus=room.to_global(Vector3(1.71,1.26,-2.14))
	yaw=room.rotation.y-.41
	pitch=.107
	distance=4.26
	view()
	await snap("37-Salon")
	focus=room.to_global(Vector3(2.94,1.49,-3.66))
	yaw=room.rotation.y-.63
	pitch=.165
	distance=2.84
	view()
	await snap("38-Cocina")
	focus=room.to_global(Vector3(-3.16,1.11,-3.07))
	yaw=room.rotation.y+.36
	pitch=.384
	distance=2.87
	view()
	await snap("39-Dormitorio")
	ui.show()
	inside(sim.household().lot)
	screen("Construir")
	await snap("40-Catalogo")
	ui.choose_item(32)
	preview_item(cam.unproject_position(room.to_global(Vector3(-.84,.18,.93))))
	await snap("41-Previsualizacion")
	await close_game()

func ui_photos():
	screen("")
	sim.s.time=10*60+24
	update_sky()
	ui.refresh()
	focus=Vector3(0,1.52,-3.77)
	pitch=0.075
	distance=6.94
	yaw=-0.18
	people[1].animate(0.2,false,"Conversar")
	view()
	await snap("42-Barrio")
	inside(sim.household().lot)
	focus=room.to_global(Vector3(1.71,1.26,-2.14))
	yaw=room.rotation.y-.41
	pitch=.107
	distance=4.26
	view()
	screen("Ficha")
	await snap("43-Ficha")
	screen("Habilidades")
	await snap("44-Habilidades")
	screen("")
	outside()
	screen("Personaje")
	await snap("45-Editor")
	go_to_person()
	screen("Teléfono")
	await snap("46-Movil")
	focus=people[0].position+Vector3.UP*1.52
	pitch=.055
	yaw=.82
	distance=1.98
	view()
	screen("Foto")
	await snap("48-Fotografia")
	ui.overlay.hide()
	await snap("49-Retrato")
	ui.overlay.show()
	screen("Portada")
	await snap("47-Inicio")
	cover.switch(self,1)
	await snap("50-Costa")
	cover.restore(self)
	await close_game()

func faces_photos():
	screen("Personaje")
	await snap("51-Rostro")
	portrait.turn(.59)
	await snap("52-Perfil")
	screen("")
	focus=people[0].position+Vector3.UP*1.47
	pitch=.015
	yaw=.86
	distance=1.63
	people[0].feeling=sim.mood(sim.player())
	people[0].animate(.26,false,"")
	view()
	await snap("53-Calle")
	screen("Foto")
	bokeh=.012
	focus_lens()
	ui.overlay.hide()
	await snap("54-Enfoque")
	await close_game()

func daily_photos():
	frozen=true
	await snap("71-Portada")
	cover.timer=12.
	cover.animate(self,0.)
	await snap("72-Portada")
	screen("")
	sim.s.autonomy=false
	sim.s.speed=12
	ui.recipes()
	ui.kitchen_panel.order(30)
	var person=sim.player()
	for step in 90:
		frozen=false
		_process(.145)
		frozen=true
		if person.tasks.is_empty(): break
		if room and person.tasks.front().get("shown",false):
			await snap("73-Fogones")
			break
	if not room or person.tasks.is_empty() or not people[person.id].utensils or not people[person.id].utensils.visible:
		await close_game(19)
		return
	for step in 20:
		if not person.tasks: break
		sim.tick()
	if not sim.household().get("fridge",[]):
		await close_game(20)
		return
	print("COOKING_SCENE_OK")
	await close_game()
