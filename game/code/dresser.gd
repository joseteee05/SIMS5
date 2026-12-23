extends RefCounted
const Actor=preload("actor.gd")
const D=preload("data.gd")
const PAGES=["Cara","Cuerpo","Ropa","Rasgos"]
const FIELD_NAMES={"Cheek":"Pómulos","Nose":"Nariz","Chin":"Mandíbula","Mouth":"Labios","Eyes":"Ojos","height":"Altura","width":"Complexión"}
const DARK="102e44"
var draft
var ui
var lens
var panels=[]
var tabs=[]
var body
var colors={}
var controls={}
var labels={}
var styles
func build(parent):
	ui=parent
	var g=ui.g
	g.pose()
	lens=g.portrait
	draft=ui.l.player().duplicate(true)
	var initial=lens.model.traits(draft)
	for i in Actor.FEATURES.size(): draft[Actor.FEATURES[i]]=initial[i]
	var panel=ui.card(ui.overlay,"fafdfbfd",23,28)
	ui.place(panel,35,0,0,.5)
	var frame=ui.container(panel,false,12)
	var title=ui.container(frame,true,12)
	ui.text_in(title,"Personaje",28,DARK,218)
	ui.icon_button(title,"Aleatorio",shuffle,"Ánimo")
	var name_field=LineEdit.new()
	frame.add_child(name_field)
	name_field.placeholder_text="Nombre y apellidos"
	name_field.max_length=28
	name_field.text=draft.name
	name_field.add_theme_font_override("font",ui.FONT)
	name_field.add_theme_stylebox_override("normal",ui.style("284658",12,12))
	name_field.text_changed.connect(func(value): draft.name=value)
	var nav=ui.card(ui.overlay,ui.PAPER,10,19)
	ui.place(nav,145,22,.5)
	var strip=ui.container(nav,true,5)
	for i in PAGES.size():
		var tab=ui.icon_button(strip,PAGES[i],choose.bind(i),["Ánimo","Personaje","Ropa","Rasgos"][i],false,125)
		tabs.append(tab)
		var area=ui.container(frame,false,10)
		area.custom_minimum_size=Vector2(374,397)
		panels.append(area)
	body=panels[0]
	palette("Tono de piel","skin",Actor.SKINS)
	palette("Color de pelo","hair",Actor.HAIR)
	for key in Actor.FEATURES: adjustment(key,-.65,.65)
	body=panels[1]
	adjustment("height",.86,1.13)
	adjustment("width",.86,1.2)
	ui.text_in(body,"Edad",17,DARK)
	var age_row=ui.container(body,true)
	var value=ui.text_in(age_row,str(int(draft.age))+" años",16,DARK,103)
	var ages=ui.slider(6,89,draft.age,1,age_row)
	ages.value_changed.connect(func(v):
		var changes_size=(draft.age<13)!=(v<13)
		draft.age=int(v)
		value.text=str(int(v))+" años"
		if changes_size: lens.rebuild(draft))
	body=panels[2]
	ui.text_in(body,"Modelo y conjunto",18,DARK)
	styles=ui.select(body,["Camisa y pantalón","Camiseta y vaqueros","Conjunto urbano","Conjunto informal"],draft.style)
	styles.item_selected.connect(func(i):
		draft.style=i
		mark("shirt")
		lens.rebuild(draft))
	palette("Tinte de la ropa","shirt",Actor.KNIT if draft.style==1 else Actor.WEAR)
	body=panels[3]
	ui.text_in(body,"Identidad de género",17,DARK)
	var identity=LineEdit.new()
	body.add_child(identity)
	identity.text=draft.gender
	identity.max_length=28
	identity.add_theme_stylebox_override("normal",ui.style("284658",12,12))
	identity.text_changed.connect(func(text): draft.gender=text)
	ui.text_in(body,"Rasgo de personalidad",17,DARK)
	var traits=ui.select(body,D.TRAITS,draft.trait)
	traits.item_selected.connect(func(i): draft.trait=i)
	var actions=ui.container(frame,true,9)
	ui.icon_button(actions,"Cancelar",g.screen.bind(""),"Cerrar",false,125)
	ui.icon_button(actions,"Confirmar",accept,"Continuar",true,238)
	var spin=ui.card(ui.overlay,ui.PAPER,10,19)
	ui.place(spin,165,-22,.5,1)
	var tools=ui.container(spin,true,7)
	ui.button(tools,"Girar −",lens.turn.bind(-.42))
	ui.button(tools,"Rostro / Cuerpo",lens.zoom,ui.MINT)
	ui.button(tools,"Girar +",lens.turn.bind(.42))
	choose(0)
func choose(index):
	for j in panels.size():
		panels[j].visible=j==index
		tabs[j].add_theme_stylebox_override("normal",ui.style(ui.MINT if j==index else ui.SOFT,12,11))
		var ink=Color(DARK if j==index else ui.INK)
		tabs[j].add_theme_color_override("font_color",ink)
		tabs[j].add_theme_color_override("icon_normal_color",ink)
	lens.close=index==0
	lens.reframe()
func palette(header,key,tones):
	ui.text_in(body,header,17,DARK)
	var options=ui.container(body,true,9)
	colors[key]=[]
	for i in tones.size():
		var b=ui.button(options,"",pick.bind(key,i),tones[i])
		b.custom_minimum_size=Vector2.ONE*38
		b.tooltip_text=header+"   ·   "+str(i+1)
		colors[key].append([b,tones[i]])
	mark(key)
func mark(key):
	if key=="shirt":
		var tones=Actor.KNIT if draft.style==1 else Actor.WEAR
		for i in colors.shirt.size(): colors.shirt[i][1]=tones[i]
	for i in colors[key].size():
		var pair=colors[key][i]
		var swatch=ui.style(pair[1],19,0)
		swatch.set_border_width_all(4 if i==draft[key] else 1)
		swatch.border_color=Color("008b77" if i==draft[key] else "c3d5d9")
		pair[0].add_theme_stylebox_override("normal",swatch)
		var highlight=swatch.duplicate()
		highlight.set_border_width_all(3)
		highlight.border_color=Color(DARK)
		for state in ["focus","hover","pressed"]: pair[0].add_theme_stylebox_override(state,highlight)
func pick(key,value):
	draft[key]=value
	mark(key)
	lens.rebuild(draft)
func adjustment(key,lo,hi):
	var row=ui.container(body,true,10)
	ui.text_in(row,FIELD_NAMES[key],16,DARK,106)
	var bar=ui.slider(lo,hi,draft[key],.01,row)
	bar.custom_minimum_size=Vector2(214,32)
	bar.add_theme_stylebox_override("slider",ui.style("c7d7de",6,4))
	bar.add_theme_stylebox_override("grabber_area",ui.style("098774",6,4))
	bar.add_theme_stylebox_override("grabber_area_highlight",ui.style("13b5a2",6,4))
	var amount=ui.text_in(row,"",14,DARK,34)
	labels[key]=amount
	controls[key]=bar
	paint_value(key,draft[key])
	bar.value_changed.connect(func(v):
		draft[key]=v
		paint_value(key,v)
		if key in Actor.FEATURES: lens.model.shape(key,v)
		else: lens.rebuild(draft))
func paint_value(key,value):
	labels[key].text=str(roundi(value*100))
func shuffle():
	var rng=RandomNumberGenerator.new()
	rng.randomize()
	for key in controls:
		var s=controls[key]
		draft[key]=snappedf(rng.randf_range(s.min_value,s.max_value),.01)
		s.set_value_no_signal(draft[key])
		paint_value(key,draft[key])
	for key in colors:
		draft[key]=rng.randi_range(0,colors[key].size()-1)
		mark(key)
	draft.style=rng.randi_range(0,Actor.MODELS.size()-1)
	styles.select(draft.style)
	mark("shirt")
	lens.rebuild(draft)
func accept():
	var p=ui.l.player()
	if draft.name.strip_edges().is_empty(): draft.name=p.name
	for key in ["name","gender","age","trait","hair","skin","height","width","shirt","style"]+Actor.FEATURES:
		p[key]=draft[key]
	p.name=p.name.strip_edges()
	if p.age<18: p.job=-1
	var angle=ui.g.people[p.id].rotation.y
	ui.g.spawn(p)
	ui.g.people[p.id].rotation.y=angle
	ui.g.screen("")
