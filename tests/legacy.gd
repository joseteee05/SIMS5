extends SceneTree

const Life=preload("res://code/life.gd")
const Age=Life.Age
const N=Life.Nursery
const Legacy=Life.Legacy
const Save=preload("res://code/archive.gd")

func _initialize(): run.call_deferred()

func birthday(l,p):
	var days=posmod(p.birthday-l.day()%28,28)
	l.s.time=(l.day()+(days if days else 28))*1440-1
	l.tick()

func reload_slot(l):
	assert(Save.save(88,l.s,"Casa Abril"))
	var data=Save.load_slot(88)
	assert(not data.recovered)
	l.s=data.state
	Save.remove(88)

func trial():
	var l=Life.new()
	l.start()
	l.switch_to(l.s.greenvale_family)
	l.s.autonomy=false
	var h=l.household()
	var old=l.player()
	var clara=l.s.people[old.id+1]
	var ada=l.s.people[clara.id+1]
	h.savings=1711
	h.rentals.append(4)
	assert(Legacy.owner(h)==old.id and Legacy.next_in_line(l,h,old)==clara.id)
	assert(not Legacy.name_heir(l,0) and not Legacy.name_heir(l,old.id))
	assert(Legacy.name_heir(l,ada.id))
	assert(Legacy.name_heir(l,-1))
	assert(Legacy.name_heir(l,clara.id))
	l.switch_to(ada.id)
	assert(not Legacy.name_heir(l,old.id))
	l.switch_to(old.id)
	old.age=Legacy.lifetime(old)-1
	l.s.aging=false
	birthday(l,old)
	assert(old.alive and old.age==Legacy.lifetime(old)-1)
	l.s.aging=true
	reload_slot(l)
	h=l.household()
	old=l.player()
	assert(h.heir==clara.id)
	var start=h.money
	var lot=h.lot
	assert(l.queue(old,"Pasear"))
	assert(l.queue(l.s.people[ada.id],"Llamar",null,19,old.id))
	birthday(l,old)
	assert(not old.alive and not old.tasks and not l.s.people[ada.id].tasks)
	assert(not Legacy.depart(l,old) and h.succession.size()==1)
	assert(Legacy.owner(h)==clara.id and l.s.active==clara.id and old.id not in h.members)
	assert(h.savings==1711 and h.money==start-16-4*3+65 and h.lot==lot and h.rentals==[4])
	assert(not l.action("Llamar",old.id) and not l.queue(old,"Pasear"))
	l.switch_to(old.id)
	assert(l.s.active==clara.id and old.id in l.player().parents)
	assert(l.mood(l.player())=="Tristeza")
	reload_slot(l)
	assert(l.household().succession[0].to==clara.id and l.s.people[old.id].successor==clara.id)
	print("DEED_OK WILL_OK BEREAVEMENT_OK ESTATE_SAVE_OK")
	rites(l)

func run():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated":
		quit(2)
		return
	trial()
	guardian()
	interruptions()
	during_pregnancy()
	await scene()

func rites(l):
	var h=l.household()
	var old=h.memorials.front()
	var p=l.player()
	var teen=l.s.people[p.id+1]
	assert(not Legacy.begin(l,old,true))
	assert(Legacy.begin(l,old))
	assert(not Legacy.begin(l,old))
	p.tasks.clear()
	l.tick()
	assert(not l.s.vigils and not teen.tasks and not l.s.people[old].has("funeral"))
	assert(Legacy.begin(l,old))
	for i in 200:
		l.tick()
		if l.s.vigils[h.id].start>=0: break
	assert(l.s.vigils[h.id].start>=0 and l.s.vigils[h.id].guests.size()==3)
	var before=p.links[teen.id]
	reload_slot(l)
	for i in Legacy.DURATION: l.tick()
	assert(not l.s.vigils and l.s.people[old].mourners.size()==3)
	assert(l.player().links[teen.id]==before+8 and not Legacy.begin(l,old))
	l.s.time=l.day()*1440+12*60
	assert(not Legacy.begin(l,old,true))
	l.s.time=l.day()*1440+21*60
	assert(Legacy.begin(l,old,true))
	for i in 60: l.tick()
	assert(not l.s.vigils and not Legacy.begin(l,old,true))
	assert(l.mood(l.player())=="Inspiración" and not l.s.people[old].alive)
	print("FUNERAL_OK CANCEL_OK GROUP_OK VISIT_OK")

func guardian():
	var l=Life.new()
	l.start()
	l.s.autonomy=false
	var h=l.household()
	assert(N.request(l,"Sol",true))
	var kid=l.s.people.back()
	for id in [0,1]:
		var p=l.s.people[id]
		p.age=Legacy.lifetime(p)
		assert(Legacy.depart(l,p))
	assert(Legacy.owner(h)==kid.id and l.player().id==kid.guardian)
	assert(kid.parents==[0] and kid.guardian not in kid.parents)
	assert(N.care(l,l.player(),kid.id,N.FEED))
	assert(not Legacy.name_heir(l,kid.id))
	print("GUARDIAN_OK")

func button(ui,title):
	var choices=ui.overlay.find_children("*","Button",true,false).filter(func(b):return b.text==title)
	assert(choices.size()==1,title)
	choices.front().pressed.emit()

func scene():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	var l=g.sim
	l.start()
	l.s.autonomy=false
	l.switch_to(l.s.greenvale_family)
	var old=l.player()
	g.screen("Hogar")
	button(g.ui,"Legado")
	button(g.ui,"Nombrar a Clara García")
	assert(l.household().heir==old.id+1)
	g.screen("")
	old.age=Legacy.lifetime(old)-1
	birthday(l,old)
	assert(not old.alive and old.id not in g.people and g.people.has(l.s.active))
	g.ui.family_tree(old.id)
	button(g.ui,"Heredó Clara García")
	g.screen("Legado")
	button(g.ui,"Celebrar funeral")
	assert(l.s.vigils and g.ui.page=="")
	for i in 200:
		g.advance_frame(.10)
		if g.memorial and l.player().tasks.front().left==15: break
	assert(g.memorial and not g.memorial.spirit and g.memorial.embers.size()==5)
	var before=g.memorial.clock
	g.ui.set_speed(0)
	for i in 4: g.advance_frame(.10)
	assert(g.memorial.clock==before)
	g.ui.set_speed(1)
	for i in 145: g.advance_frame(.10)
	assert(not g.memorial and old.has("funeral"))
	l.s.time=l.day()*1440+21*60
	g.screen("Legado")
	button(g.ui,"Evocar su recuerdo")
	for i in 140:
		g.advance_frame(.10)
		if g.memorial and l.player().tasks.front().left==15: break
	assert(g.memorial and g.memorial.spirit and g.memorial.materials.size()>2)
	assert(not g.people.has(old.id) and not old.alive)
	g.screen("Acciones")
	g.ui.cancel(0)
	g.screen("")
	g.advance_frame(.10)
	assert(not l.s.vigils and not g.memorial and not old.has("last_visit"))
	print("LEGACY_UI_OK MEMORIAL_OK SPIRIT_OK")
	await g.close_game()

func interruptions():
	var l=Life.new()
	l.start()
	l.s.autonomy=false
	var home=l.household()
	var holder=l.player()
	var other=l.s.people[1]
	assert(Legacy.name_heir(l,other.id))
	assert(l.Mobile.exchange(l,other.id,"Hasta mañana"))
	assert(l.action("Llamar",other.id))
	other.age=Legacy.lifetime(other)
	assert(Legacy.depart(l,other))
	assert(not home.has("heir") and not holder.tasks)
	for i in 20: l.tick()
	assert(holder.messages.size()==1 and not l.s.replies)
	assert(not l.Mobile.exchange(l,other.id,"¿Estás?"))
	assert(Legacy.begin(l,other.id))
	l.travel(1,1,false)
	assert(l.world()==1)
	l.tick()
	assert(not l.s.vigils and not other.has("funeral"))
	l.return_trip()
	home.rentals.append(4)
	assert(l.Mobile.transfer(l,415))
	var before=home.money
	holder.age=Legacy.lifetime(holder)
	assert(Legacy.depart(l,holder))
	assert(home.members.size()==1 and l.player().id==300)
	assert(home.succession.front().closed and home.succession.front().balance==before)
	assert(home.succession.front().savings==415 and home.succession.front().rentals==[4])
	assert(home.money==3800 and not home.rentals and not home.has("savings"))
	assert(not l.player().parents and not l.Family.related(l,l.player(),holder))
	print("EARLY_HEIR_LOSS_OK ARCHIVED_CHAT_OK TRAVEL_CANCEL_OK NEW_RESIDENT_OK")

func during_pregnancy():
	var l=Life.new()
	l.start()
	l.switch_to(l.s.greenvale_family+1)
	l.s.autonomy=false
	var p=l.player()
	var q=l.s.people[p.partner]
	assert(N.request(l,"Sol",false))
	q.age=Legacy.lifetime(q)
	assert(Legacy.depart(l,q))
	var final_entry=q.diary.front()
	assert(p.widowed==q.id and p.partner==-1)
	l.s.time=l.s.expected[p.family].due-1
	l.tick()
	var child=l.s.people.back()
	assert(child.parents==[p.id,q.id] and q.id in l.Family.relatives(l,child))
	child.minutes_old=3*N.DAY-1
	l.tick()
	assert(q.diary.front()==final_entry and not q.alive)
	print("WIDOWED_OK PARENTAGE_OK")
