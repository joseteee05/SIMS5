extends RefCounted
const City=preload("city.gd")
const Atlas=preload("atlas.gd")
const Archive=preload("archive.gd")
const THEMES=["Casas con jardín entre cafés, huertos y pequeños comercios.","Un paseo por el muelle, la playa y los cafés de la costa.","Oficinas, terrazas y música entre las luces de la ciudad.","Un campus universitario con bibliotecas y residencias.","Cabañas al pie de las montañas y senderos entre los pinos.","Playas, mercados y restaurantes junto al mar."]
# Punto de giro, azimut, elevación y distancia para cada paisaje.
const VIEWS=[
	[Vector3(-2.2,2.18,-6),-.43,.176,12.05],
	[Vector3(-6,1.3,42),2.21,.41,28.0],
	[Vector3(-3,4,0),1.11,.15,18.0],
	[Vector3(-14,2,-9),.55,.37,34.0],
	[Vector3(-6,3,-8),-.45,.2,25.0],
	[Vector3(19,1,44),2.35,.27,20.0]]
var original=[]
var scene
var world=-1
var timer=0.
var buttons=[]
var heading
var caption
var detail
var choosing=false
var initial=0
var seasons=[]
var conditions
var play
func restore(g):
	if original.is_empty(): return
	if scene and scene!=g.city:
		scene.queue_free()
		scene.hide()
	scene=null
	g.city.show()
	if choosing: g.update_sky(true)
	else: g.atmosphere.ground_cover(g.city,g.atmosphere.snow_mm)
	g.focus=original[0]
	g.yaw=original[1]
	g.pitch=original[2]
	g.distance=original[3]
	g.follow=original[4]
	original.clear()
	buttons.clear()
	seasons.clear()
	choosing=false
	world=-1
	g.view()
func select_season(g,index):
	if initial==index: return
	initial=index
	switch(g,world,true)
func switch(g,index,refresh=false):
	if world==index and not refresh: return
	if scene and scene!=g.city:
		scene.hide()
		scene.queue_free()
	if not choosing and index==g.sim.world() and not g.room:
		scene=g.city
		scene.show()
	else:
		g.city.hide()
		scene=City.new()
		g.add_child(scene)
		scene.paint(index,initial if choosing else (3 if index==4 else 0))
	if choosing:
		var minute=g.sim.first_hour(initial)
		var start=initial*7*1440+minute
		g.atmosphere.apply(g,true,scene,start)
		var s=g.atmosphere.state
		conditions.text="%02d:%02d   ·   %s   ·   %d °C"%[minute/60,minute%60,g.sim.Climate.NAMES[s.kind],s.temp]
		for i in seasons.size():
			var b=seasons[i]
			var active=initial==i
			b.add_theme_stylebox_override("normal",g.ui.style(g.ui.MINT if active else g.ui.SOFT,13,12))
			var ink=Color(g.ui.DARK if active else g.ui.INK)
			b.add_theme_color_override("font_color",ink)
			b.add_theme_color_override("icon_normal_color",ink)
	else:
		g.atmosphere.ground_cover(scene,g.atmosphere.snow_mm)
	world=index
	timer=0.
	for i in buttons.size():
		var b=buttons[i]
		var active=index==i
		b.add_theme_stylebox_override("normal",g.ui.style(g.ui.MINT if active else g.ui.SOFT,15,12))
		b.add_theme_color_override("font_color",Color(g.ui.DARK if active else g.ui.INK))
	heading.text=Atlas.WORLDS[index]
	caption.text=THEMES[index]
	detail.text="   ·   ".join(Atlas.DISTRICTS[index].slice(0,3))
	animate(g,0.)
func animate(g,dt):
	timer+=dt
	var view=VIEWS[world]
	g.focus=view[0]
	g.yaw=view[1]+(.068 if world==0 else .14)*sin(timer*.15)
	g.pitch=view[2]+.025*sin(timer*.2)
	g.distance=view[3]+(.67 if world==0 else 1.6)*sin(timer*.12)
	scene.motion(dt)
	g.view()
func build(ui,choose):
	var g=ui.g
	choosing=choose
	initial=0
	original=[g.focus,g.yaw,g.pitch,g.distance,g.follow]
	var side=ui.card(ui.overlay,ui.PAPER,20,0)
	side.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	side.offset_left=0
	side.offset_right=250
	side.offset_top=0
	side.offset_bottom=0
	var column=ui.container(side,false,13)
	column.alignment=BoxContainer.ALIGNMENT_CENTER
	var brand=ui.container(column,true,10)
	ui.symbol(brand,"",42).texture=preload("res://art/brisa.svg")
	ui.text_in(brand,"MENÚ PRINCIPAL",16,ui.MINT)
	ui.separator(column)
	for entry in [
		["Nueva partida","Hogar",g.screen.bind("Mundos")],
		["Continuar","Continuar",ui.open_slot.bind(0)],
		["Cargar partida","Cargar",g.screen.bind("Cargar")],
		["Crear personaje","Personaje",g.screen.bind("Personaje")],
		["Hogares","Vida social",g.screen.bind("Otros hogares")],
		["Ajustes","Ajustes",g.screen.bind("Ajustes")],
		["Créditos","Diario",g.screen.bind("Créditos")],
		["Salir","Salir",g.close_game]]:
		var b=ui.icon_button(column,entry[0],entry[2],entry[1],entry[1]=="Hogar",206)
		b.custom_minimum_size.y=47
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		if entry[1]=="Continuar": b.disabled=not Archive.load_slot(0)
	ui.separator(column)
	ui.text_in(column,"Proyecto independiente",15,ui.MID)
	ui.text_in(column,"Desarrollo interno",14,ui.MID)
	var brand_name=ui.container(ui.overlay,true,0)
	ui.place(brand_name,302,35)
	for word in ["SIMS"," 5"]:
		var title=ui.text_in(brand_name,word,81,ui.INK if word=="SIMS" else ui.MINT)
		title.add_theme_color_override("font_shadow_color",Color("06162f99"))
		title.add_theme_constant_override("shadow_offset_y",5)
		title.add_theme_constant_override("shadow_outline_size",7)
	var panel=ui.card(ui.overlay,ui.PAPER,23,26)
	ui.place(panel,125,-30,.5,1)
	var body=ui.container(panel,false,12)
	var tabs=ui.container(body,true,9)
	for i in 6:
		var b=ui.button(tabs,Atlas.WORLDS[i],switch.bind(g,i),ui.SOFT,ui.INK,165,17)
		b.custom_minimum_size.y=44
		buttons.append(b)
	if choosing:
		var options=ui.container(body,true,9)
		ui.text_in(options,"Estación inicial",17,ui.INK,151)
		for i in 4:
			var b=ui.icon_button(options,ui.D.SEASONS[i],select_season.bind(g,i),["Sol","Calor","Viento","Nieve"][i],false,145)
			seasons.append(b)
		conditions=ui.text_in(options,"",16,ui.MINT,246)
		conditions.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	ui.separator(body)
	var row=ui.container(body,true,16)
	var intro=ui.container(row,false,3)
	heading=ui.text_in(intro,"",30,ui.INK,755)
	caption=ui.text_in(intro,"",18,ui.INK)
	detail=ui.text_in(intro,"",15,ui.MINT)
	play=ui.icon_button(row,"Jugar en este mundo",func(): g.start_world(world,initial),"Acciones",true,250)
	play.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	play.custom_minimum_size.y=50
	var current=g.sim.world()
	switch(g,(current+1)%6 if choose else current)
