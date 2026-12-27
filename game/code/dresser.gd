extends RefCounted
const Actor=preload("actor.gd")
const D=preload("data.gd")
const Wardrobe=Actor.Wardrobe
const PAGES=["Cara","Estilo","Cuerpo","Ropa","Rasgos"]
const FIELD_NAMES={"Cheek":"Pómulos","Nose":"Nariz","Chin":"Mandíbula","Mouth":"Labios","Eyes":"Ojos","height":"Altura","width":"Complexión","freckles":"Pecas"}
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
var menus={}
var active=0
var dragging=""
var drag_start
var initial_value
var tip
var turn_only=false
func build(parent):
	ui=parent
	var g=ui.g
	g.pose()
	lens=g.portrait
	draft=ui.l.player().duplicate(true)
	Wardrobe.prepare(draft)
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
		var tab=ui.icon_button(strip,PAGES[i],choose.bind(i),["Ánimo","Cámara","Personaje","Ropa","Rasgos"][i],false,112)
		tabs.append(tab)
		var area=ui.container(frame,false,10)
		area.custom_minimum_size=Vector2(374,397)
		panels.append(area)
	body=panels[0]
	palette("Tono de piel","skin",Actor.SKINS)
	for key in Actor.FEATURES: adjustment(key,-.65,.65)
	adjustment("freckles",0.,1.)
	tip=ui.text_in(body,"Arrastra un rasgo en la cara para ajustarlo",15,"386075")
	body=panels[1]
	menu("Peinado","cut",Wardrobe.CUTS)
	palette("Color de pelo","hair",Actor.HAIR)
	palette("Color de ojos","iris",Wardrobe.IRIS)
	body=panels[2]
	styles=menu("Modelo","style",["Bruno","Lía","Álex","Celia"])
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
	menu("Forma de caminar","gait",Wardrobe.WALK)
	body=panels[3]
	menu("Guardar para","occasion",Wardrobe.OCCASIONS)
	menu("Conjunto","suit",Wardrobe.SUITS[draft.style%2])
	menu("Calzado","shoe",Wardrobe.SHOES)
	palette("Tinte de la ropa","shirt",shirt_colors())
	body=panels[4]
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
func menu(header,key,items):
	ui.text_in(body,header,17,DARK)
	var dropdown=ui.select(body,items,draft[key])
	dropdown.item_selected.connect(selected.bind(key))
	menus[key]=dropdown
	return dropdown
func shirt_colors():
	return Actor.KNIT if draft.style%2 and draft.suit==0 else Actor.WEAR
func update_clothes():
	menus.suit.clear()
	for text in Wardrobe.SUITS[draft.style%2]: menus.suit.add_item(text)
	menus.suit.select(draft.suit)
	menus.shoe.select(draft.shoe)
	mark("shirt")
func selected(index,key):
	if key=="occasion":
		Wardrobe.wear(draft,index)
	elif key=="style":
		if draft.style%2!=index%2: draft.suit=index>>1
		draft.style=index
	else: draft[key]=index
	if key in ["suit","style","occasion"]: update_clothes()
	lens.rebuild(draft)
func choose(index):
	active=index
	dragging=""
	turn_only=false
	for j in panels.size():
		panels[j].visible=j==index
		tabs[j].add_theme_stylebox_override("normal",ui.style(ui.MINT if j==index else ui.SOFT,12,11))
		var ink=Color(DARK if j==index else ui.INK)
		tabs[j].add_theme_color_override("font_color",ink)
		tabs[j].add_theme_color_override("icon_normal_color",ink)
	lens.close=index in [0,1]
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
		var tones=shirt_colors()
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
		elif key=="freckles": lens.model.set_freckles(v)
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
	draft.suit=rng.randi_range(0,Wardrobe.SUITS[draft.style%2].size()-1)
	for key in ["cut","shoe","gait"]:
		draft[key]=rng.randi_range(0,menus[key].item_count-1)
		menus[key].select(draft[key])
	update_clothes()
	lens.rebuild(draft)
func accept():
	var p=ui.l.player()
	if draft.name.strip_edges().is_empty(): draft.name=p.name
	Wardrobe.save_look(draft)
	for key in ["name","gender","age","trait","hair","skin","height","width","shirt","style"]+Actor.FEATURES+Wardrobe.KEYS:
		p[key]=draft[key]
	p.name=p.name.strip_edges()
	if p.age<18: p.job=-1
	ui.g.redress(p.id)
	ui.g.screen("")

func gesture(event):
	if event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
		dragging=""
		turn_only=event.pressed
		if event.pressed and event.button_index==MOUSE_BUTTON_LEFT and lens.close and active==0:
			dragging=lens.pick_feature(event.position)
			if dragging!="":
				drag_start=event.position
				initial_value=draft[dragging]
				turn_only=false
		if not event.pressed: tip.text="Arrastra un rasgo en la cara para ajustarlo"
	elif event is InputEventMouseMotion:
		if dragging!="" and event.button_mask&MOUSE_BUTTON_MASK_LEFT:
			var delta=event.position-drag_start
			controls[dragging].value=initial_value+(delta.x-delta.y*.58)/155.
			tip.text=FIELD_NAMES[dragging]+"   ·   "+str(roundi(100*draft[dragging]))
		elif turn_only and event.button_mask&(MOUSE_BUTTON_MASK_LEFT|MOUSE_BUTTON_MASK_RIGHT):
			lens.turn(event.relative.x*.012)
		elif active==0 and lens.close:
			var key=lens.pick_feature(event.position)
			tip.text=FIELD_NAMES[key]+"   ·   Arrastra para ajustar" if key!="" else "Arrastra un rasgo en la cara para ajustarlo"
