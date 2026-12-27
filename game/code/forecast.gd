extends RefCounted

const Snow=preload("snow.gd")
const Climate=preload("climate.gd")
const Atlas=preload("atlas.gd")
const Data=preload("data.gd")
const Wardrobe=preload("wardrobe.gd")
var ui
var world
var now
var place_list
var data
var summary
var days=[]
var hours=[]
var outfit_button

func clock(value):
	return "%02d:%02d"%[(value/60)%24,value%60]

func build(parent):
	ui=parent
	var panel=ui.card(ui.overlay,ui.PAPER,25,26)
	ui.place(panel,36,0,0,.5)
	var page=ui.container(panel,false,12)
	var head=ui.container(page,true,14)
	ui.symbol(head,"Nubes",31,ui.MINT)
	ui.text_in(head,"El tiempo",30,ui.INK,257)
	ui.icon_button(head,"Cerrar",ui.g.screen.bind(""))
	place_list=ui.select(page,Atlas.WORLDS,ui.l.world())
	place_list.custom_minimum_size.y=36
	place_list.item_selected.connect(show_world)
	data=ui.container(page,false,10)
	show_world(ui.l.world())

func show_world(index):
	outfit_button=null
	for item in data.get_children():
		data.remove_child(item)
		item.queue_free()
	world=index
	place_list.select(world)
	var sim=ui.l
	now=sim.climate_time()
	summary=Climate.frame(world,now,sim.s.length)
	var s=summary
	var board=ui.card(data,"18495d" if s.day>.45 else "203952",17,19)
	var layout=ui.container(board,false,9)
	var current=ui.container(layout,true,12)
	ui.symbol(current,s.icon,48,"ffdd97" if s.kind in [Climate.CLEAR,Climate.HEAT] else "cfeafd")
	ui.text_in(current,str(s.temp)+"°",41,ui.INK,84)
	var facts=ui.container(current,false,1)
	ui.text_in(facts,Climate.NAMES[s.kind],22)
	ui.text_in(facts,Data.SEASONS[s.season]+"   ·   "+clock(now),15,ui.MID)
	var sun=ui.container(layout,true,8)
	for info in [["Viento",str(roundi(s.wind))+" km/h"],["Amanecer",clock(s.rise)],["Ocaso",clock(s.set)]]:
		ui.symbol(sun,info[0],21,ui.MINT)
		ui.text_in(sun,info[1],16,ui.INK,94)
	ui.separator(layout)
	var slots=ui.container(layout,true,8)
	hours.clear()
	for i in 5:
		var at=(now/60+1+i*2)*60
		var frame=Climate.frame(world,at,sim.s.length)
		hours.append(frame)
		var bar=ui.container(slots,false,5)
		ui.text_in(bar,clock(at),14,ui.MID,67).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		var glyph=ui.symbol(bar,frame.icon,25,"ffdf99" if frame.icon=="Sol" else ui.INK)
		glyph.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
		ui.text_in(bar,str(frame.temp)+"°",17,ui.INK,67).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	ui.text_in(data,"Próximos cinco días",19)
	days.clear()
	for j in range(1,6):
		var midnight=(now/1440+j)*1440
		var lo=99
		var hi= -99
		var noon=Climate.frame(world,midnight+14*60,sim.s.length)
		for hour in 24:
			var temp=Climate.frame(world,midnight+hour*60,sim.s.length).temp
			lo=mini(lo,temp)
			hi=maxi(hi,temp)
		days.append([midnight,noon,lo,hi])
		var row=ui.container(data,true,8)
		ui.text_in(row,Data.DAYS[(sim.day()+j)%7],16,ui.INK,91)
		ui.symbol(row,noon.icon,23,ui.MINT)
		ui.text_in(row,Climate.NAMES[noon.kind],16,ui.MID,154)
		ui.text_in(row,str(lo)+"°",16,ui.MID,45).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		ui.text_in(row,str(hi)+"°",16,ui.INK,45).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	ui.separator(data)
	var depth=Snow.depth(world,now,sim.s.length)
	var advice=Climate.ADVICE[s.kind]
	if depth>=1.: advice="Nieve en el suelo · %.1f cm\n"%(depth*.1)+advice
	var note=ui.text_in(data,advice,16,ui.MID,394)
	note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if world!=sim.world():
		ui.icon_button(data,"Ver viajes",ui.g.screen.bind("Viajes"),"Viajes")
	elif Climate.outfit(s.kind)>=0:
		var id=Climate.outfit(s.kind)
		var available=sim.player().get("looks",{}).has(id)
		var action=ui.dress_for.bind(id) if available else edit_outfit.bind(id)
		var worn=sim.player().get("occasion",0)==id
		var text="Conjunto actual" if worn else ("Cambiarse" if available else "Preparar conjunto")
		outfit_button=ui.icon_button(data,text+"   ·   "+Wardrobe.OCCASIONS[id],action,"Ropa",true)
		outfit_button.disabled=worn
	else:
		ui.icon_button(data,"Ver agenda",ui.g.screen.bind("Agenda"),"Agenda")

func edit_outfit(index):
	ui.open_clothes()
	ui.dresser.menus.occasion.select(index)
	ui.dresser.selected(index,"occasion")
