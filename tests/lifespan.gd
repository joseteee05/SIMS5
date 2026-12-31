extends SceneTree
# Exercise every midnight, skipping routine daytime minutes. A separate
# first_week test checks conception through the baby stage without jumps.
const Life=preload("res://code/life.gd")
const N=Life.Nursery
const Age=Life.Age
const Legacy=Life.Legacy
const Save=preload("res://code/archive.gd")

const Actor=preload("res://code/actor.gd")
const Infant=preload("res://code/infant.gd")
const Wardrobe=preload("res://code/wardrobe.gd")
var checked_faces=0

# Check the actual morph weights and skin and iris uniforms, not only
# the saved traits. This crosses the change of model at the sixth birthday.
func check_face(who):
	var small=who.age<6
	var model=Infant.new() if small else Actor.new()
	root.add_child(model)
	model.dress(who,small)
	var face=model.face
	var checked=[]
	var hair_color=Color(Actor.HAIR[who.hair])
	for i in face.mesh.get_surface_count():
		var key=face.mesh.surface_get_material(i).resource_name
		if key not in ["face","eyes"]: continue
		var shader=face.get_surface_override_material(i)
		var color=shader.get_shader_parameter("tone" if key=="face" else "pigment")
		var expected=Actor.SKINS[who.skin] if key=="face" else Wardrobe.IRIS[who.iris]
		assert(color.is_equal_approx(Color(expected)))
		if key=="face" and who.age==0:
			assert(shader.get_shader_parameter("down_color").is_equal_approx(hair_color))
		checked.append(key)
	assert(checked.size()==2 and "face" in checked and "eyes" in checked)
	if who.age>0:
		var has_hair=false
		for mesh in model.find_children("*","MeshInstance3D",true,false):
			for i in mesh.mesh.get_surface_count():
				var base=mesh.mesh.surface_get_material(i)
				if not base or not base.resource_name.begins_with("hair"): continue
				var tint=mesh.get_surface_override_material(i).get_shader_parameter("tint")
				assert(tint.is_equal_approx(hair_color))
				has_hair=true
		assert(has_hair)
	for key in Actor.FEATURES:
		var ix=face.find_blend_shape_by_name(key)
		assert(ix>=0)
		var weight=face.get_blend_shape_value(ix)
		if small:
			weight=(weight-(.21 if key=="Eyes" else 0.))/.63
		else:
			match key:
				"Cheek": weight-=.27*model.youth-.17*model.maturity
				"Chin": weight+=.24*model.youth-.12*model.maturity
				"Eyes": weight-=.18*model.youth
		assert(absf(weight-who[key])<.00001)
	model.free()
	checked_faces+=1

func traits(person):
	var result=[]
	for key in Actor.FEATURES+["skin","hair","iris","height","width","freckles"]:
		result.append(person[key])
	return result

func marriage(l,sol):
	var options=[]
	for i in 420:
		options=l.s.people.filter(func(q):return q.alive and q.world==sol.world and q.age>=20 and q.age<60 and q.partner<0 and not q.tasks and l.romance(sol,q))
		if options: break
		l.tick()
	assert(options)
	var partner=options.front()
	for i in 6:
		if sol.links.get(partner.id,0)>=65: break
		assert(l.action("Llamar",partner.id))
		for j in 35:
			l.tick()
			if not sol.tasks: break
	assert(sol.links[partner.id]>=65)
	for i in 360:
		if not partner.tasks: break
		l.tick()
	assert(l.action("Casarse",partner.id))
	for i in 300:
		l.tick()
		if sol.partner==partner.id: break
	assert(sol.partner==partner.id and partner.partner==sol.id)
	assert(N.request(l,"Mar",false))
	return partner.id

# Keep real walking, interaction durations and the linked listening task
# at family milestones even when the ordinary days in between are skipped.
func finish_activity(l):
	for i in 300:
		l.tick()
		if not l.player().tasks: return
	assert(false,"La interacción familiar no terminó")

func first_contact(l,child):
	var parent=l.player()
	assert(N.care(l,parent,child.id,N.Birth.HOLD))
	finish_activity(l)
	assert(child.first_arms==parent.id and child.care_count==1)

func teach(l,child):
	assert(N.care(l,l.player(),child.id,N.TEACH,false,"luna"))
	finish_activity(l)
	assert(child.word_teacher==l.s.active and N.Speech.first(child)=="luna")

func midnight(l):
	var time=(l.day()+1)*1440
	var skip=time-l.s.time-1
	for id in l.s.get("little_ones",[]):
		var child=l.s.people[id]
		# Do not skip a developmental boundary during the day.
		var to_day=N.DAY-child.minutes_old%N.DAY
		if to_day<=skip:
			skip=to_day-1
	l.s.time+=skip
	for id in l.s.get("little_ones",[]): l.s.people[id].minutes_old+=skip
	l.tick()

func _initialize(): run.call_deferred()

func run():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated" or Save.load_slot(85):
		quit(2)
		return
	var l=Life.new()
	l.start()
	l.s.autonomy=false
	var ines=l.s.greenvale_family
	var clara=ines+1
	l.switch_to(ines)
	assert(Legacy.name_heir(l,clara))
	l.switch_to(clara)
	var h=l.household()
	assert(N.request(l,"Sol",false))
	var due=l.s.expected[h.id].due
	l.s.time=due-1
	l.tick()
	var sol=l.s.people.back()
	first_contact(l,sol)
	var genes=traits(sol)
	var inherited=[]
	var stages=[]
	var born=-1
	var partner=-1
	var heir=-1
	var passed=false
	var lot=h.lot
	while sol.alive and l.day()<100*28:
		var step=Age.stage(sol)
		if step not in stages:
			assert(traits(sol)==genes)
			check_face(sol)
			stages.append(step)
		if sol.age==1 and not sol.has("word_teacher"):
			assert(l.s.active==clara)
			teach(l,sol)
		if sol.age>=6 and l.s.active!=sol.id: l.switch_to(sol.id)
		if Legacy.owner(h)==clara and not h.has("heir"):
			l.switch_to(clara)
			assert(Legacy.name_heir(l,sol.id))
			l.switch_to(sol.id)
		if sol.age==25 and partner<0:
			partner=marriage(l,sol)
			born=l.s.expected[h.id].due
		if born>=0 and heir<0 and born<=(l.day()+1)*1440:
			l.s.time=born-1
			l.tick()
			var baby=l.s.people.back()
			heir=baby.id
			inherited=traits(baby)
			check_face(baby)
			assert(baby.parents==[sol.id,partner])
			for key in ["hair","skin","iris"]: assert(baby[key] in [sol[key],l.s.people[partner][key]])
			for key in l.Family.FEATURES:
				var a=l.Family.inherited_value(sol,key)
				var b=l.Family.inherited_value(l.s.people[partner],key)
				assert(baby[key]>=minf(a,b) and baby[key]<=maxf(a,b))
			assert(ines in l.Family.relatives(l,baby))
			first_contact(l,baby)
		if heir>=0:
			var mar=l.s.people[heir]
			if mar.age==1 and not mar.has("word_teacher"):
				teach(l,mar)
				assert(mar.word_origin==clara and mar.word_parent==sol.id)
			if mar.age==6 and not mar.get("word_story",false):
				assert(l.Family.tell_story(l,heir))
				finish_activity(l)
				assert(mar.word_story and mar.skills[8]==20)
		if Legacy.owner(h)==sol.id and heir>=0 and not passed:
			assert(Legacy.name_heir(l,heir))
			passed=true
		midnight(l)
	assert(stages==[0,1,2,3,4,5,6,7])
	assert(not sol.alive and passed and heir>=0 and sol.age==Legacy.lifetime(sol))
	assert(h.lot==lot and Legacy.owner(h)==heir and l.s.active==heir and l.s.people[heir].alive)
	assert(h.succession.size()==3 and h.succession.front().from==sol.id)
	assert(Save.save(85,l.s,"Cuatro generaciones"))
	var copy=Save.load_slot(85)
	assert(not copy.recovered)
	l.s=copy.state
	Save.remove(85)
	assert(l.player().id==heir and Legacy.owner(l.household())==heir)
	assert(ines in l.Family.relatives(l,l.player()) and l.s.people[sol.id].successor==heir)
	assert(traits(l.player())==inherited and traits(l.s.people[sol.id])==genes)
	check_face(l.player())
	check_face(l.s.people[sol.id])
	assert(checked_faces==11)
	var ancestor=l.s.people[sol.id]
	var owner=l.player()
	assert(ancestor.first_arms==clara and ancestor.word_teacher==clara)
	assert(owner.first_arms==ancestor.id and owner.word_teacher==ancestor.id)
	assert(owner.word_origin==clara and owner.family_word=="luna" and owner.word_story)
	assert(N.Speech.first(owner)==N.Speech.first(ancestor) and owner.skills[8]>=20)
	print("BIRTH_LEGACY_OK TWO_WELCOMES_OK FAMILY_WORD_OK STORY_INHERITED_OK")
	print("FAMILY_FACES_OK 11 EIGHT_STAGES_OK RELOADED_OK")
	for home in l.s.homes:
		assert(home.members and Legacy.owner(home) in home.members)
		for id in home.members: assert(l.s.people[id].alive and l.s.people[id].family==home.id)
	print("EIGHT_STAGES_OK GENETICS_OK DEEDS_OK ",h.succession.size()," AGE ",sol.age," DAYS ",l.day()," HEIR ",l.player().name)
	quit()
