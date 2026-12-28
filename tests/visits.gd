extends SceneTree

const Life=preload("res://code/life.gd")
const V=Life.Visits
const Save=preload("res://code/archive.gd")
func _initialize(): run.call_deferred()

func setup():
	var l=Life.new()
	l.start()
	l.s.autonomy=false
	l.switch_to(l.s.greenvale_family+1)
	return l

func reload_slot(l):
	assert(Save.save(90,l.s,"Merienda"))
	var data=Save.load_slot(90)
	assert(not data.recovered)
	l.s=data.state
	Save.remove(90)

func trial():
	var l=setup()
	var c=l.s.active
	var partner=l.player().partner
	var guests=[c-1,c+2,partner]
	var child=l.s.people[c+2]
	assert(not V.start(l,c,[partner,partner]))
	assert(not V.start(l,c,[1]))
	assert(not V.start(l,c,[c+1],c))
	assert(not V.start(l,c,[c+2,c-1,partner,c+1]))
	assert(not V.accepts(l,l.player(),l.s.people[0]))
	l.s.time=child.birthday*1440-1
	l.tick()
	assert(V.birthday(l,child) and child.age==9)
	l.s.time+=16*60
	assert(V.start(l,c,guests,child.id),l.notice)
	assert(not V.start(l,c,[c+1]))
	assert(not l.queue(l.player(),"Pasear"))
	l.travel(1,1,true)
	assert(not l.s.holiday)
	var e=l.s.visits[6]
	assert(e.seats.size()==4 and e.members[0]==child.id)
	assert(not l.Use.home(l,l.s.people[c+1],"Descansar"))
	assert(l.s.people[partner].tasks.back().path)
	assert(l.Use.blocks_route(l,e.lot,{"kind":0,"pos":Vector3(0,.18,0),"turn":0.}))
	var stages=[]
	for i in 740:
		if not l.s.visits: break
		e=l.s.visits[6]
		if not e.stage in stages:
			stages.append(e.stage)
			reload_slot(l)
		l.tick()
	assert(stages==[V.STREET,V.HELLO,V.ENTER,V.TEA,V.LEAVE],str(stages))
	assert(not l.s.visits and l.household().gatherings==1)
	assert(not V.birthday(l,l.s.people[c+2]))
	assert(not V.start(l,c,guests,c+2))
	for id in guests+[c]:
		var p=l.s.people[id]
		assert(p.diary.front().contains("Cumpleaños de Lara García"))
		assert(p.meetings.size()==3)
		for other in p.meetings:
			assert(p.meetings[other].count==1 and p.links[other]==l.s.people[other].links[id])
	var q=l.s.people[partner]
	assert(q.tasks.front().verb=="Volver a casa" and q.tasks.front().path)
	for i in 180:
		if not q.tasks: break
		l.tick()
	assert(q.pos.distance_to(l.Atlas.doorstep(l.s.homes[q.family].lot))<1.)
	assert(l.Use.home(l,l.s.people[c+1],"Descansar"))
	print("BIRTHDAY_OK ROUNDTRIP_OK SEATS_OK SAVE_STAGES_OK")

func repeat():
	var l=setup()
	var c=l.s.active
	var child=l.s.people[c+2]
	var p=l.player()
	var before=p.links.get(child.id,0)
	for day in [0,0,1,2]:
		l.s.time=day*1440+13*60+100*day
		assert(V.start(l,c,[child.id]),l.notice)
		for i in 200:
			if not l.s.visits: break
			l.tick()
		assert(child.meetings[c].count==day+1)
	assert(child.links[c]==mini(100,before+21))
	assert(child.diary.front().contains("Tradición familiar"))
	assert(child.emotion_until-l.s.time>220)
	reload_slot(l)
	assert(l.player().meetings[child.id].count==3)
	print("TRADITION_OK PAIR_DAY_OK")

func interruptions():
	var l=setup()
	var p=l.player()
	var q=l.s.people[p.partner]
	var child=l.s.people[p.id+2]
	assert(l.queue(q,"Trabajar",null,70))
	assert(not V.start(l,p.id,[child.id,q.id]) and not p.tasks and not child.tasks)
	q.tasks.front().automatic=true
	assert(V.start(l,p.id,[q.id,child.id]),l.notice)
	l.tick()
	V.stop(l,p.family)
	assert(q.tasks.size()==1 and q.tasks.front().left==69 and not child.tasks)
	assert(V.start(l,p.id,[q.id,child.id]))
	q.age=l.Legacy.lifetime(q)
	assert(l.Legacy.depart(l,q))
	l.tick()
	assert(not l.s.visits and not p.tasks and not child.tasks and not p.has("meetings"))
	assert(not V.start(l,p.id,[q.id]))
	print("CANCEL_GROUP_OK LOSS_OK AUTONOMY_OK")

func run():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated":
		quit(2)
		return
	trial()
	repeat()
	interruptions()
	validate_homes()
	await scene()

func button(ui,title):
	var choices=ui.overlay.find_children("*","Button",true,false).filter(func(b):return b.text==title)
	assert(choices.size()==1 and not choices.front().disabled,title)
	choices.front().pressed.emit()

func advance(g,stage,minute):
	for i in 1150:
		g.advance_frame(.10)
		var e=V.current(g.sim,g.sim.player())
		if e and e.stage==stage and e.elapsed>=minute: return true
	return false

func scene():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.frozen=true
	var l=g.sim
	l.start()
	l.s.autonomy=false
	l.switch_to(l.s.greenvale_family+1)
	var host=l.player()
	var child=l.s.people[host.id+2]
	var partner=l.s.people[host.partner]
	l.s.time=child.birthday*1440-1
	l.tick()
	l.s.time+=16*60
	g.screen("Hogar")
	button(g.ui,"Reunión familiar")
	var panel=g.ui.visit_panel
	for id in [host.id-1,child.id,host.partner]:
		assert(not panel.buttons[id].disabled)
		panel.buttons[id].pressed.emit()
	assert(panel.buttons[host.id+1].disabled)
	button(g.ui,"Celebrar el cumpleaños de Lara")
	assert(advance(g,V.HELLO,2) and not g.room)
	var guest=g.people[partner.id]
	var wrist=guest.hand_point("_r")
	var left=guest.hand_point("_l")
	for i in 12: g.advance_frame(.10)
	assert(maxf(wrist.distance_to(guest.hand_point("_r")),left.distance_to(guest.hand_point("_l")))>.02)
	assert(advance(g,V.TEA,4) and g.room and g.tea)
	var e=l.s.visits[6]
	for i in e.members.size():
		var a=g.people[e.members[i]]
		assert(a.seated>.99 and a.position.is_equal_approx(e.seats[i].position))
	for item in g.room.table_decor: assert(not item.visible)
	assert(advance(g,V.TEA,13) and g.tea.light.visible)
	var girl=g.people[child.id]
	var lean=girl.Posture.joint(girl,"head")
	g.ui.set_speed(0)
	var pos=g.tea.flames.front().rotation
	for i in 4: g.advance_frame(.10)
	assert(pos==g.tea.flames.front().rotation)
	g.ui.set_speed(1)
	assert(advance(g,V.TEA,16) and not g.tea.light.visible)
	assert(g.tea.ribbons.any(func(r):return r.visible))
	assert(girl.Posture.joint(girl,"head").distance_to(lean)>.06)
	var parent=g.people[partner.id]
	var gaps=[]
	for i in 15:
		g.advance_frame(.10)
		gaps.append(parent.hand_point("_r").distance_to(parent.hand_point("_l")))
	assert(gaps.max()-gaps.min()>.075)
	g.screen("Acciones")
	g.ui.cancel(0)
	g.screen("")
	g.advance_frame(.1)
	assert(not l.s.visits and not g.tea and not child.has("party_at"))
	for item in g.room.table_decor: assert(item.visible)
	assert(partner.tasks and partner.tasks.front().verb=="Volver a casa")
	for i in 480:
		if not partner.tasks: break
		g.advance_frame(.1)
	g.ui.contact(partner.id)
	button(g.ui,"Visitar en su casa")
	assert(advance(g,V.TEA,5) and g.city.open_lot==l.s.homes[partner.family].lot)
	assert(not g.tea.light and g.people[host.id].seated>.99)
	reload_slot(l)
	g.reload_world()
	g.advance_frame(.1)
	assert(g.room and g.tea and g.people[host.id].seated>.99)
	for i in 420:
		if not l.s.visits: break
		g.advance_frame(.1)
	assert(not l.s.visits and not g.tea)
	assert(not g.room and g.follow and l.player().tasks.front().verb=="Volver a casa")
	assert(l.player().diary.front().contains("Merienda en Casa Jacaranda"))
	print("VISITS_UI_OK WAVE_OK CANDLES_OK APPLAUSE_OK GUEST_OK")
	await g.close_game()

func validate_homes():
	var l=setup()
	var c=l.s.active
	var partner=l.player().partner
	var child=l.s.people[c+2]
	var foreign=l.s.people[l.s.homes[1].members.front()]
	l.Family.bond(l.player(),foreign,85)
	assert(not V.start(l,c,[foreign.id]))
	var age=child.age
	child.age=5
	assert(not V.start(l,c,[child.id]))
	child.age=age
	var h=l.household()
	l.s.furniture["0/6"]=[{"kind":0,"pos":Vector3(0,.18,2.),"turn":0.}]
	assert(not V.start(l,c,[partner]) and not l.player().tasks)
	l.s.furniture.clear()
	var duplicate=l.s.homes.filter(func(a):return a.world==0 and a.id!=h.id and a.lot==h.lot).front()
	var other=l.s.people[duplicate.members[0]]
	other.age=28
	assert(l.Use.home(l,other,"Descansar",false))
	assert(not V.start(l,c,[partner]))
	other.tasks.clear()
	assert(V.start(l,c,[partner]))
	l.switch_to(other.id)
	var friend=l.s.people[duplicate.members[1]]
	friend.age=21
	assert(not V.start(l,other.id,[friend.id]))
	l.switch_to(c)
	l.s.visits[h.id].elapsed=720
	l.tick()
	assert(not l.s.visits and not l.player().tasks and not l.player().has("meetings"))
	print("BLOCKED_ROOM_OK SHARED_ADDRESS_OK TIMEOUT_OK")
