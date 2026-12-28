extends RefCounted

const V=preload("visits.gd")
const Avatar=preload("avatar.gd")
const Atlas=preload("atlas.gd")
var ui
var selected=[]
var buttons={}
var count_label
var action_list

func portrait(row,p):
	if DisplayServer.get_name()=="headless": return
	var camera=Avatar.new()
	row.add_child(camera)
	camera.size=Vector2i(128,128)
	var head=TextureRect.new()
	head.custom_minimum_size=Vector2(70,70)
	head.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	head.texture=camera.headshot(p)
	head.material=ShaderMaterial.new()
	head.material.shader=preload("medallion.gdshader")
	row.add_child(head)

func person(parent,p,host=false):
	var tile=ui.card(parent,"143650",12,16)
	var row=ui.container(tile,true,13)
	portrait(row,p)
	var words=ui.container(row,false,3)
	words.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var name_label=ui.text_in(words,p.name,21,ui.INK,210)
	name_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	var h=ui.l.s.homes[p.family]
	var sub=Atlas.SITES[h.world][h.lot]+"   ·   "+str(p.age)+" años"
	if V.birthday(ui.l,p): sub="Hoy cumple %d años"%p.age
	ui.text_in(words,sub,16,"ffd39d" if V.birthday(ui.l,p) else "c4dbe8",205,true)
	if host: return
	var b=ui.button(row,"Invitar",toggle.bind(p.id),ui.SOFT,ui.INK,122)
	b.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	buttons[p.id]=b

func toggle(id):
	if id in selected: selected.erase(id)
	elif selected.size()<V.LIMIT: selected.append(id)
	refresh()

func confirm(id):
	if V.start(ui.l,ui.l.s.active,selected,id):
		ui.g.screen("")
		ui.g.go_to_person()

func refresh():
	count_label.text="Invitados   ·   %d de %d"%[selected.size(),V.LIMIT]
	for id in buttons:
		var b=buttons[id]
		var active=id in selected
		var busy=V.busy(ui.l.s.people[id])
		b.text="Ocupado" if busy else ("Quitar" if active else "Invitar")
		b.disabled=busy or (not active and selected.size()==V.LIMIT)
		b.add_theme_stylebox_override("normal",ui.style("286562" if active else "244b68",12,11))
	for child in action_list.get_children():
		action_list.remove_child(child)
		child.queue_free()
	for id in [ui.l.s.active]+selected:
		var p=ui.l.s.people[id]
		if V.birthday(ui.l,p):
			var party=ui.button(action_list,"Celebrar el cumpleaños de "+p.name.get_slice(" ",0),confirm.bind(id),"ffd39d",ui.DARK,304,17)
			party.disabled=not selected or V.busy(ui.l.player())
	var start=ui.button(action_list,"Reunirse para merendar",confirm.bind(-1),ui.MINT,ui.DARK,304,17)
	start.disabled=not selected or V.busy(ui.l.player())

func build(owner):
	ui=owner
	var l=ui.l
	var host=l.player()
	var panel=ui.card(ui.overlay,ui.PAPER,26,27)
	ui.place(panel,0,0,.5,.5)
	var box=ui.container(panel,false,16)
	var header=ui.container(box,true,15)
	ui.symbol(header,"Hogar",30,ui.MINT)
	var title=ui.text_in(header,"Reunión familiar",31)
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	ui.icon_button(header,"Hogar",ui.g.screen.bind("Hogar"))
	ui.icon_button(header,"Cerrar",ui.g.screen.bind(""))
	ui.separator(box)
	var row=ui.container(box,true,26)
	var left=ui.container(row,false,14)
	ui.text_in(left,"En casa de",19,ui.MINT)
	person(left,host,true)
	var home=l.household()
	var n=home.get("gatherings",0)
	ui.text_in(left,"Reuniones en casa   ·   %d"%n,17,ui.INK)
	var tip="Invita a familiares y amigos de la ciudad a partir de los seis años. Si alguien cumple años hoy, podréis soplar las velas."
	if V.busy(host): tip="Termina tu actividad antes de organizar otra reunión."
	var info=ui.text_in(left,tip,17,"c4dbe8",331,true)
	info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var filler=Control.new()
	filler.size_flags_vertical=Control.SIZE_EXPAND_FILL
	left.add_child(filler)
	action_list=ui.container(left,false,10)
	var right=ui.container(row,false,13)
	count_label=ui.text_in(right,"",19,ui.MINT)
	var scroll=ScrollContainer.new()
	scroll.custom_minimum_size=Vector2(472,410)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(scroll)
	var list=ui.container(scroll,false,12)
	list.custom_minimum_size.x=452
	for q in l.s.people:
		if V.accepts(l,host,q): person(list,q)
	if not buttons: ui.text_in(list,"No hay invitados disponibles en la ciudad.",16,ui.MID)
	refresh()
