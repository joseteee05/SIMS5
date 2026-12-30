extends SceneTree
const Life=preload("res://code/life.gd")
const N=Life.Nursery
const View=preload("res://code/nursery_view.gd")
const Speech=N.Speech
const Save=preload("res://code/archive.gd")
const Photos=preload("res://code/word_photos.gd")
const SLOT=97

func _initialize(): run.call_deferred()

static func reload_slot(sim):
	assert(Save.save(SLOT,sim.s,"La palabra de Sol"))
	var copy=Save.load_slot(SLOT)
	assert(copy and not copy.recovered)
	sim.s=copy.state
	Save.remove(SLOT)

static func grow(sim,p,age):
	p.minutes_old=age*28*N.DAY-1
	sim.tick()
	assert(p.age==age)

static func finish(l):
	for i in 200:
		l.tick()
		if not l.player().tasks: return
	assert(false)

static func learn(l,p,word):
	assert(N.care(l,l.player(),p.id,N.TEACH,false,word))
	assert(l.player().tasks[0].word==word)
	finish(l)

func family():
	var l=Life.new()
	l.start()
	l.switch_to(l.s.greenvale_family+1)
	l.s.autonomy=false
	var clara=l.player()
	var ines=l.s.people[clara.id-1]
	assert(N.request(l,"Sol",true))
	var sol=l.s.people.back()
	assert(not N.care(l,clara,sol.id,N.TEACH))
	grow(l,sol,1)
	assert(not N.care(l,clara,sol.id,N.TEACH,true,"desconocida"))
	assert(not N.care(l,clara,sol.id,N.READ,true,"luna"))
	sol.sleep_until=l.s.time+22
	assert(not N.care(l,clara,sol.id,N.TEACH))
	sol.erase("sleep_until")
	learn(l,sol,"flor")
	assert(sol.word_teacher==clara.id and Speech.first(sol)=="flor")
	assert(N.care(l,ines,sol.id,N.TEACH))
	assert(ines.tasks.front().word=="agua")
	assert(not N.care(l,clara,sol.id,N.TEACH))
	for i in 120:
		l.tick()
		if not ines.tasks: break
	assert(sol.word_teacher==clara.id and sol.words==2)
	for word in ["luna","luna","cuento","flor","casa","agua"]: learn(l,sol,word)
	assert(sol.vocabulary==["flor","agua","luna","cuento","casa"] and sol.words==5)
	grow(l,sol,6)
	sol.age=25
	l.switch_to(sol.id)
	assert(N.request(l,"Mar",true))
	var mar=l.s.people.back()
	grow(l,mar,2)
	var affinity=mar.links.get(clara.id,0)
	learn(l,mar,"luna")
	assert(not mar.has("family_word"))
	learn(l,mar,"flor")
	assert(mar.family_word=="flor" and mar.word_origin==clara.id and mar.word_parent==sol.id)
	assert(mar.links[clara.id]==affinity+8 and mar.links[clara.id]==clara.links[mar.id])
	learn(l,mar,"flor")
	assert(mar.links[clara.id]==affinity+8 and Speech.first(mar)=="luna")
	grow(l,mar,6)
	reload_slot(l)
	mar=l.s.people[mar.id]
	sol=l.player()
	assert(sol.word_teacher==clara.id and mar.word_teacher==sol.id and mar.word_origin==clara.id)
	assert(l.Family.tell_story(l,mar.id))
	mar.tasks.clear()
	finish(l)
	assert(not mar.has("word_story"))
	assert(l.Family.tell_story(l,mar.id))
	finish(l)
	assert(mar.word_story and mar.skills[8]==20 and mar.diary.front().contains("flor"))
	assert(sol.diary.front().contains(clara.name))
	for i in 3: l.tick()
	assert(l.Family.tell_story(l,mar.id))
	finish(l)
	assert(mar.skills[8]==20 and mar.diary.front().contains("la primera casa"))
	print("WORD_TRADITION_OK THREE_GENERATIONS_OK STORY_ONCE_OK")

func compatibility():
	for count in [0,1,3,5,39]:
		var data={"words":count}
		assert(Speech.learned(data)==N.WORDS.slice(0,mini(5,count)))
		assert(Speech.selection(data,{},0)==N.WORDS[count if count<5 else 0])
		assert(not data.has("word_teacher") and not data.has("vocabulary"))
	print("WORD_LEGACY_OK 5")

func scene():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	var l=g.sim
	l.start()
	l.s.autonomy=false
	l.switch_to(l.s.greenvale_family+1)
	assert(N.request(l,"Sol",true))
	var sol=l.s.people.back()
	grow(l,sol,2)
	g.ui.show_child(sol.id)
	assert(Photos.press(g,N.TEACH) and g.ui.page=="Primeras palabras")
	assert(Photos.press(g,"Luna") and g.ui.page=="")
	assert(Photos.advance(g,3.24))
	var node=g.nursery_views[sol.id]
	assert(node.lesson.visible and node.lesson.word=="luna" and node.lesson.adult_turn>.4)
	g.screen("Acciones")
	g.ui.cancel(0)
	g.screen("")
	g.advance_frame(.10)
	assert(not node.lesson.visible and sol.words==0 and not sol.has("word_teacher"))
	g.ui.show_child(sol.id)
	assert(Photos.press(g,N.TEACH) and Photos.press(g,"Casa"))
	assert(Photos.advance(g,3.24))
	node=g.nursery_views[sol.id]
	g.ui.set_speed(0)
	var pos=node.lesson.transform
	for i in 6: g.advance_frame(.10)
	assert(node.lesson.transform.is_equal_approx(pos))
	g.ui.set_speed(1)
	reload_slot(l)
	g.reload_world()
	g.advance_frame(.04)
	sol=l.s.people[sol.id]
	node=g.nursery_views[sol.id]
	assert(node.lesson.visible and node.lesson.word=="casa")
	var speakers=[0,0]
	for i in 230:
		g.advance_frame(.05)
		if not l.player().tasks: break
		var lesson=node.lesson
		assert(lesson.adult_turn*lesson.child_turn==0.)
		if lesson.adult_turn>.4:
			speakers[0]+=1
			assert(node.figure.expression("Speech")==0.)
		if lesson.child_turn>.4:
			speakers[1]+=1
			assert(node.figure.expression("Speech")>.29)
	assert(speakers.min()>5 and not node.lesson.visible, "Turnos %s, tarjeta visible %s" % [speakers, node.lesson.visible])
	assert(sol.vocabulary==["casa"] and sol.diary.front().contains("casa"))
	g.ui.family_tree(sol.id)
	var notes=g.ui.overlay.find_children("*","Label",true,false).filter(func(n): return "Primera palabra" in n.text and "casa" in n.text)
	assert(notes.size()==1)
	print("WORD_UI_OK CARD_CANCEL_OK CARD_RELOAD_OK SPEAKERS_OK ",speakers)
	await g.close_game()

func run():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated" or Save.load_slot(SLOT):
		quit(2)
		return
	compatibility()
	family()
	await scene()
