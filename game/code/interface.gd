extends "design.gd"
const Atlas=preload("atlas.gd")
const D=preload("data.gd")
const Archive=preload("archive.gd")
const Decor=preload("interior.gd")
const Kitchen=preload("kitchen.gd")
var cook_station={}
var pet_id=0
var forecast_panel
var radio_panel
var speaker
var kitchen_panel
var nursery_panel
const Taxi=preload("taxi.gd")
const sections=["Foto","Ficha","Teléfono","Mensajes","Banco","Redes","Guardar","Cargar","Mundos","Portada","Menú","Radio","El tiempo","Hogar","Armario","Acciones","Mapa","Solar","Personaje","Profesión","Universidad","Habilidades","Contactos","Contacto","Negocios","Mascotas","Viajes","Agenda","Diario","Construir","Ajustes","Créditos"]
var page=""
var hud
var overlay
var other=1
var lot=7
var widgets={}
var toast
var toast_until=0
var pane
var browse_group=0
var browse_text=""
var budget_only=false
var shelf
var slot_id
var dresser
var family_filter=0
var visit_panel
var tree_id= -1
var child_id= -1
func init(game):
	g=game
	l=g.sim
	l.changed.connect(alert)
func set_speed(speed):
	l.s.speed=speed
	refresh()
func hud_init():
	hud=Control.new()
	add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	widgets.clear()
	var panel=card(hud,PAPER,13)
	place(panel,24,22)
	var row=container(panel,true,12)
	var img=symbol(row,"",47)
	img.texture=preload("res://art/brisa.svg")
	var left=container(row,false,0)
	text_in(left,Atlas.WORLDS[l.world()],23)
	widgets.date=text_in(left,"",14,"bce7e1")
	var right=card(hud,PAPER,10)
	place(right,-24,22,1)
	var nav=container(right,true,5)
	for key in ["Mapa","Construir","Menú"]:
		icon_button(nav,key,g.screen.bind(key),"",key=="Menú")
	if g.room:
		icon_button(nav,"Salir al barrio",exit_room,"Salir")
	var tab=card(hud,PAPER,14,32)
	place(tab,86,-23,0,1)
	var column=container(tab,false,7)
	var needs=container(column,true,12)
	space(needs,126)
	widgets.bars={}
	for n in [0,1,2,4,5,3]:
		var group=container(needs,false,5)
		var title=D.NEEDS[n]
		var b=decorate(button(group,"",quick_need.bind(n),"102c44dc"),title,36)
		b.custom_minimum_size=Vector2(60,60)
		b.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
		for mode in ["normal","hover","pressed","focus"]:
			b.add_theme_stylebox_override(mode,style("173550" if mode=="normal" else "2c6382",30,0))
			b.add_theme_color_override("icon_"+mode+"_color",Color(INK))
		b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		var bar=meter(group,80,10)
		widgets.bars[n]=[bar,b]
		text_in(group,"Social" if n==5 else title,14).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var line=container(column,true,6)
	space(line,126)
	widgets.task=icon_button(line,"",g.screen.bind("Acciones"),"Acciones",false,164)
	widgets.task.clip_text=true
	widgets.task.custom_minimum_size.x=168
	widgets.task.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	widgets.sky=decorate(button(line,"",g.screen.bind("El tiempo"),SOFT,INK,48,15),"Sol",22)
	widgets.sky.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
	widgets.clock=text_in(line,"",18,INK,94)
	separator(line,true)
	widgets.speeds={}
	for v in [0,1,4,12]:
		var b=button(line,"" if v==0 else str(v)+"×",set_speed.bind(v),SOFT,INK,48,17)
		if v==0:
			decorate(b,"Pausa",19)
			b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		b.tooltip_text="Pausa" if v==0 else "Velocidad ×"+str(v)
		widgets.speeds[v]=b
	widgets.head=photo_button(hud,l.player(),180,g.screen.bind("Ficha"))
	place(widgets.head,24,-22,0,1)
	var wallet=card(hud,PAPER,16,30)
	place(wallet,-24,-23,1,1)
	var foot=container(wallet,true,10)
	coin(foot)
	widgets.money=text_in(foot,"",27,INK,112)
	separator(foot,true)
	for key in ["Teléfono","Hogar","Ajustes"]:
		var b=decorate(button(foot,key,g.screen.bind(key),"0f273900",INK,75,14),key,30)
		b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
		b.add_theme_constant_override("v_separation",5)
		b.custom_minimum_size.y=70
	if g.build_item>=0:
		var box=card(hud,PAPER,10)
		place(box,0,98,0.5)
		var tools=container(box,true)
		text_in(tools,"%s    ·    %d €    ·    Mayús para ajuste fino"%[Decor.ITEMS[g.build_item][0],Decor.ITEMS[g.build_item][1]],15,INK)
		button(tools,"Girar",func(): g.build_angle+=PI/2)
		button(tools,"Deshacer",g.undo)
		button(tools,"Rehacer",g.undo.bind(true))
		button(tools,"Listo",finish_build,MINT)
	refresh()
func finish_build():
	g.build_item=-1
	g.screen("")
func exit_room():
	if g.room: g.outside()
	g.screen("")
func space(parent,width):
	var spacer=Control.new()
	spacer.custom_minimum_size.x=width
	spacer.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(spacer)
func quick_need(n):
	if n==5: g.screen("Contactos")
	elif l.player().tasks.size()>=10: l.tell("La cola de acciones está llena")
	else:
		l.action(D.REMEDY[n])
		refresh()
func refresh():
	if not is_instance_valid(hud): return
	var p=l.player()
	var weekday=D.DAYS[l.day()%7]
	widgets.date.text=weekday+"  ·  "+D.SEASONS[l.season()]+"  ·  Día "+str(l.day()+1)
	widgets.money.text=cash(l.household().money)
	var forecast=l.forecast()
	widgets.sky.icon=Icons.get_icon(forecast.icon)
	widgets.sky.tooltip_text=l.Climate.NAMES[forecast.kind]+"  ·  "+str(forecast.temp)+" °C  ·  Ver previsión"
	widgets.clock.text=weekday.left(3)+"  "+l.now()
	widgets.head.tooltip_text=p.name+"   ·   "+l.mood(p)+"   ·   Ver ficha"
	widgets.task.text=("Cocinar" if p.tasks[0].has("recipe") else p.tasks[0].verb)+"  ·  "+str(p.tasks[0].left)+" min" if p.tasks else "Acciones"
	var trip=Taxi.current(p)
	if trip:
		match trip.phase:
			Taxi.PICKUP: widgets.task.text="Ir al taxi"
			Taxi.RIDING: widgets.task.text="Taxi · ~%d min"%p.tasks.front().left
			Taxi.EXIT: widgets.task.text="Llegando"
	widgets.task.tooltip_text=widgets.task.text+"   ·   Ver cola"
	if trip: widgets.task.tooltip_text=Atlas.SITES[p.world][trip.lot]+" · %d € · Ver cola"%trip.fare
	for n in widgets.bars:
		var pair=widgets.bars[n]
		fill_bar(pair[0],p.needs[n])
		pair[1].tooltip_text="%s  %d %%   ·   %s"%[D.NEEDS[n],roundi(p.needs[n]),"Contactos" if n==5 else D.REMEDY[n]]
	for v in widgets.speeds:
		var b=widgets.speeds[v]
		var active=l.s.speed==v
		b.add_theme_stylebox_override("normal",style(MINT if active else "00000000",12,8))
		b.add_theme_color_override("font_color",Color(DARK if active else INK))
		b.add_theme_color_override("icon_normal_color",Color(DARK if active else INK))
func profile():
	var panel=card(overlay,PAPER,22,30)
	place(panel,-26,0,1,.5)
	var layout=container(panel,false,12)
	var p=l.player()
	var top=container(layout,true,18)
	photo_button(top,p,144,g.screen.bind("Personaje"))
	var detail=container(top,false,8)
	detail.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var name_row=container(detail,true)
	var name_label=text_in(name_row,p.name,26,INK,171)
	name_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.tooltip_text=p.name
	var close=icon_button(name_row,"",g.screen.bind(""),"Cerrar")
	close.tooltip_text="Cerrar"
	icon_button(detail,l.mood(p),g.screen.bind("Diario"),"Ánimo",true)
	text_in(detail,D.TRAITS[p.trait]+"   ·   "+str(p.age)+" años",16,MID)
	for n in [0,1,2,4,5,3,6,7]:
		var line=container(layout,true,12)
		symbol(line,D.NEEDS[n],23,MINT)
		text_in(line,D.NEEDS[n],17,INK,128)
		fill_bar(meter(line,160,12),p.needs[n])
		text_in(line,str(roundi(p.needs[n]))+" %",14,MID,46).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	separator(layout)
	var header=container(layout,true)
	text_in(header,"Relaciones",21,INK,225)
	icon_button(header,"Contactos",g.screen.bind("Contactos"))
	var friends=p.links.keys()
	friends.sort_custom(func(a,b): return p.links[a]>p.links[b])
	if not friends: text_in(layout,"Aún no hay relaciones.",16,MID)
	for id in friends.slice(0,3):
		var line=container(layout,true,10)
		var b=icon_button(line,l.s.people[id].name,contact.bind(id),"Personaje",false,195)
		b.clip_text=true
		fill_bar(meter(line,137),clampf((p.links[id]+100)*.5,0,100))
		text_in(line,str(p.links[id]),15,MID)
	separator(layout)
	var links=container(layout,true)
	for key in ["Habilidades","Profesión","Hogar"]: icon_button(links,key,g.screen.bind(key))
	var center=icon_button(overlay,"Centrar cámara",func():
		g.screen("")
		g.go_to_person(),"Personaje",true)
	place(center,28,-26,0,1)
func alert():
	if is_instance_valid(toast): toast.queue_free()
	toast=card(self,PAPER,14)
	place(toast,0,112,0.5)
	text_in(toast,l.notice,17,INK)
	toast_until=Time.get_ticks_msec()+3600
func _process(_dt):
	if radio_panel: radio_panel.refresh()
	if is_instance_valid(toast) and Time.get_ticks_msec()>toast_until:
		toast.queue_free()
		toast=null
func cmd(title,cb):
	var btn=decorate(button(pane,title,cb),title)
	btn.alignment=HORIZONTAL_ALIGNMENT_LEFT
	return btn
func go(title): cmd(title,g.screen.bind(title))
func open_clothes():
	g.screen("Personaje")
	dresser.choose(3)
func dress_for(i):
	if l.change_outfit(i): g.screen("")
func recipes(station={}):
	cook_station=g.default_station() if station.is_empty() else station
	g.screen("Recetario")
func executed(verb,target=-1):
	if verb=="Cocinar":
		recipes()
		return
	l.action(verb,target)
	g.screen("")
func hint(title):
	var label=text_in(pane,title,16,MID)
	label.custom_minimum_size.x=355
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
func set_heir(id):
	if l.Legacy.name_heir(l,id): g.screen("Legado")

func gather(id,visit):
	if l.Legacy.begin(l,id,visit):
		if g.room: g.outside()
		g.screen("")
		g.go_to_person()

func legacy_panel():
	var h=l.household()
	var holder=l.s.people[l.Legacy.owner(h)]
	text_in(pane,Atlas.SITES[h.world][h.lot],23,INK)
	hint("Titular · "+holder.name)
	var beneficiary=l.Legacy.next_in_line(l,h,holder)
	if beneficiary>=0:
		hint(("Testamento · " if h.has("heir") else "Sucesión prevista · ")+l.s.people[beneficiary].name)
		hint("La vivienda, los ahorros y las deudas se conservan en el hogar.")
	else: hint("Vive una sola persona en este hogar.")
	if holder.id==l.s.active and holder.age>=18:
		for id in l.Legacy.candidates(l,h,holder):
			if id!=h.get("heir",-1): cmd("Nombrar a "+l.s.people[id].name,set_heir.bind(id))
		if h.has("heir"): cmd("Revocar testamento",set_heir.bind(-1))
	else: hint("La persona titular puede elegir a su heredero al cumplir los 18 años.")
	for entry in h.get("succession",[]):
		if entry.to>=0: hint("Día %d · %s heredó la casa de %s"%[entry.time/1440+1,l.s.people[entry.to].name,l.s.people[entry.from].name])
	for id in h.get("memorials",[]):
		separator(pane)
		var lost=l.s.people[id]
		cmd("Recordar a "+lost.name,family_tree.bind(id))
		if h.id in l.s.get("vigils",{}):
			hint("Hay una reunión en curso.")
		elif not lost.has("funeral"):
			hint("El hogar se reunirá a la entrada de la casa. Pueden acompañarte hasta tres personas disponibles.")
			cmd("Celebrar funeral",gather.bind(id,false))
		else:
			hint("Despedida · Día %d · Asistentes %d"%[lost.funeral/1440+1,lost.mourners.size()])
			if l.Legacy.night(l) and lost.get("last_visit",-1)!=l.day():
				cmd("Evocar su recuerdo",gather.bind(id,true))
			else: hint("Vuelve otra noche entre las 20:00 y las 06:00 para evocar su recuerdo.")
	go("Hogar")

func show_child(id):
	child_id=id
	g.screen("Cuidados")
func family_tree(id):
	tree_id=id
	g.screen("Familia")
func follow_relative():
	g.screen("")
	g.go_to_person()
func story(id):
	if l.Family.tell_story(l,id): follow_relative()
func show_screen(id):
	if g.portrait: g.unpose()
	dresser=null
	if is_instance_valid(hud):
		hud.queue_free()
		hud=null
	if is_instance_valid(overlay):
		overlay.queue_free()
		overlay=null
	page=id
	if id!="Radio": speaker=null
	forecast_panel=null
	radio_panel=null
	kitchen_panel=null
	nursery_panel=null
	visit_panel=null
	if page=="":
		hud_init()
		return
	overlay=Control.new()
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg=ColorRect.new()
	bg.color=Color("0a1f3110" if id=="Personaje" else "0a1f313b")
	overlay.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if id=="Personaje":
		overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
		bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
		dresser=preload("dresser.gd").new()
		dresser.build(self)
		return
	if id in ["Portada","Mundos"]:
		bg.hide()
		g.cover.build(self,id=="Mundos")
		return
	if id=="El tiempo":
		forecast_panel=preload("forecast.gd").new()
		forecast_panel.build(self)
		return
	if id=="Foto":
		bg.hide()
		camera_controls()
		return
	if id=="Recetario":
		bg.material=ShaderMaterial.new()
		bg.material.shader=preload("mobile_blur.gdshader")
		kitchen_panel=preload("recipe_panel.gd").new()
		kitchen_panel.build(self)
		return
	if id=="Teléfono":
		bg.material=ShaderMaterial.new()
		bg.material.shader=preload("mobile_blur.gdshader")
		phone()
		return
	if id=="Primeras palabras":
		bg.material=ShaderMaterial.new()
		bg.material.shader=preload("mobile_blur.gdshader")
		nursery_panel=preload("nursery_panel.gd").new()
		nursery_panel.word_panel(self)
		return
	if id=="Reunión familiar":
		bg.material=ShaderMaterial.new()
		bg.material.shader=preload("mobile_blur.gdshader")
		visit_panel=preload("visit_panel.gd").new()
		visit_panel.build(self)
		return
	if id=="Familia":
		bg.material=ShaderMaterial.new()
		bg.material.shader=preload("mobile_blur.gdshader")
		preload("family_panel.gd").new().build(self)
		return
	if id=="Ficha":
		bg.hide()
		profile()
		return
	var panel=card(overlay,PAPER,24,24)
	place(panel,34,0,0,0.5)
	var layout=container(panel,false,12)
	var header=container(layout,true,18)
	symbol(header,id,28,MINT)
	text_in(header,page,28,INK,220)
	icon_button(header,"Cerrar",g.screen.bind(""))
	var scroll=ScrollContainer.new()
	layout.add_child(scroll)
	scroll.custom_minimum_size=Vector2(400,532)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	pane=container(scroll,false,8)
	pane.custom_minimum_size.x=379
	var p=l.player()
	var h=l.household()
	match id:
		"Banco","Mensajes","Chat","Redes":
			mobile_page(id,p,h)
		"Radio":
			radio_panel=preload("radio_panel.gd").new()
			radio_panel.build(self)
		"Menú":
			for item in ["Guardar","Cargar","Teléfono","Radio","Foto","Negocios","Profesión","Universidad","Habilidades","Viajes","Mascotas","Agenda","Ajustes","Portada"]: go(item)
			cmd("Guardar y salir",quit_game)
		"Acciones":
			hint(p.name+"   ·   "+l.mood(p))
			for j in p.tasks.size():
				var t=p.tasks[j]
				var title=Kitchen.recipes()[t.recipe].name if t.has("recipe") else t.verb
				if t.has("taxi"):
					var place=Atlas.SITES[p.world][t.taxi.lot]
					if t.taxi.phase==Taxi.RIDING:
						hint("En taxi a %s · %d € pagados"%[place,t.taxi.fare])
						continue
					title=("Taxi a " if t.taxi.phase==Taxi.PICKUP else "Caminar a ")+place
				cmd("Cancelar   ·   "+title,cancel.bind(j))
			for item in ["Comer","Dormir","Ducharse","Usar el baño","Bailar","Descansar","Meditar","Cocinar","Estudiar","Trabajar"]: cmd(item,executed.bind(item))
			go("Profesión")
			go("Habilidades")
		"Hogar":
			hint("Familia "+h.surname+"   ·   "+str(h.money)+" €")
			cmd("Árbol familiar",family_tree.bind(p.id))
			go("Crianza")
			go("Reunión familiar")
			go("Legado")
			if l.s.has("greenvale_family") and p.world==0 and l.s.people[l.s.greenvale_family].family!=p.family:
				cmd("Conocer a los García",family_tree.bind(l.s.greenvale_family))
			cmd("Ver vivienda",g.inside.bind(h.lot))
			for i in h.members:
				var person=l.s.people[i]
				cmd(person.name+"   ·   "+(l.Age.label(person) if person.age<6 else str(person.age)+" años"),show_child.bind(i) if person.age<6 else l.switch_to.bind(i))
			cmd("Recetario y despensa",recipes)
			if h.world==p.world:
				cmd("Estudiar en el escritorio",func():
					if l.Use.home(l,p,"Estudiar"): g.screen("")
					else: l.tell("El escritorio no está disponible"))
			for entry in ["Armario","Personaje","Diario","Mascotas","Otros hogares"]: go(entry)
		"Armario":
			hint("En uso · "+l.Wardrobe.OCCASIONS[p.get("occasion",0)])
			cmd("Editar conjuntos",open_clothes)
			var looks=p.get("looks",{})
			if looks.is_empty(): hint("Elige una ocasión y confirma tu primer conjunto.")
			for i in l.Wardrobe.OCCASIONS.size():
				if not looks.has(i): continue
				var change=cmd("Cambiarse · "+l.Wardrobe.OCCASIONS[i],dress_for.bind(i))
				change.disabled=p.get("occasion",0)==i and not p.tasks
		"Otros hogares":
			for family in l.s.homes:
				var active=family.members.filter(func(who): return l.s.people[who].age>=6 and l.s.people[who].alive)
				if active: cmd("%s  /  %s  ·  %d"%[family.surname,Atlas.WORLDS[family.world],family.id+1],l.switch_to.bind(active.front()))
		"Mapa":
			cmd("Vista cenital",overhead)
			go("Viajes")
			for i in 5:
				hint(Atlas.DISTRICTS[l.world()][i])
				for j in 4:
					var num=i+5*j
					cmd(Atlas.SITES[l.world()][num],choose_lot.bind(num))
		"Solar":
			hint(Atlas.SITES[l.world()][lot]+"   ·   "+Atlas.DISTRICTS[l.world()][lot%5])
			cmd("Ir andando",walk_to_lot)
			var quote=Taxi.quote(p.pos if not p.tasks else p.tasks[-1].end,lot)
			if quote:
				var reserve=cmd("Pedir taxi   ·   %d €"%quote.fare,call_taxi)
				reserve.disabled=h.money<quote.fare
				hint("Se cobra al subir. Puedes cancelar antes de la recogida." if not reserve.disabled else "Saldo insuficiente para el trayecto.")
			cmd("Centrar cámara",g.visit.bind(lot))
			if Atlas.kind(l.world(),lot)!="garden":
				cmd("Ver interior",g.inside.bind(lot))
			if Atlas.kind(l.world(),lot)=="home" and lot!=h.lot:
				var prop=str(l.world())+"/"+str(lot)
				if prop in h.rentals: cmd("Vender propiedad  ·  3 600 €",sell.bind(prop))
				else: cmd("Comprar para alquilar  ·  4 000 €",purchase.bind(prop))
			go("Mapa")
		"Profesión":
			if p.job>=0:
				var job=D.JOBS[p.job]
				hint("%s · Categoría %d · %02d:00 – %02d:00"%[job[0],p.rank,job[2],job[2]+job[3]])
				cmd("Ir a trabajar",executed.bind("Trabajar"))
				cmd("Dejar empleo",job_change.bind(-1))
			hint("Ofertas de empleo   /   Sueldo base")
			if p.age>=18:
				for i in D.JOBS.size():
					var job=D.JOBS[i]
					cmd(job[0]+"   ·   "+str(job[1])+" €/h",job_change.bind(i))
			else: hint("El empleo está disponible a partir de los 18 años.")
		"Universidad":
			if p.degree>=0: hint("Título en "+D.DEGREES[p.degree])
			if p.course>=0:
				hint(D.DEGREES[p.course]+"  ·  %d / 6 sesiones"%p.credits)
				cmd("Estudiar",executed.bind("Estudiar"))
			else:
				hint("Matrícula  ·  450 €  ·  Desde los 16 años")
				for i in D.DEGREES.size(): cmd(D.DEGREES[i],enroll.bind(i))
		"Habilidades":
			hint("Elige una habilidad para practicar.")
			for i in D.SKILLS.size():
				var skill=container(pane,true,9)
				var level=l.level(p,i)
				var label=button(skill,D.SKILLS[i],practice.bind(i),SOFT,INK,184,15)
				label.clip_text=true
				label.tooltip_text="Practicar "+D.SKILLS[i]
				text_in(skill,"Nv. "+str(level),15,MINT,42)
				var track=meter(skill,116,11)
				fill_bar(track,100 if level>=10 else p.skills.get(i,0)%100)
				track.get_theme_stylebox("fill").bg_color=Color(MINT)
		"Legado":
			legacy_panel()
		"Crianza","Cuidados","Ampliar familia":
			nursery_panel=preload("nursery_panel.gd").new()
			nursery_panel.build(self,id)
		"Contactos":
			for q in l.s.people:
				if q.alive and q.id!=p.id and (q.world==p.world or p.links.has(q.id)):
					cmd(q.name+"   ·   "+str(p.links.get(q.id,0)),contact.bind(q.id))
		"Contacto":
			var q=l.s.people[other]
			hint("%s   ·   Afinidad %d"%[q.name,p.links.get(q.id,0)])
			cmd("Árbol familiar",family_tree.bind(other))
			if not q.alive:
				hint(l.Age.label(q))
				return
			if l.Nursery.young(q):
				hint(l.Age.label(q))
				if q.family==p.family: cmd("Ver cuidados",show_child.bind(q.id))
				else: hint("Los cuidados se gestionan desde su hogar.")
				return
			var meetings=p.get("meetings",{}).get(q.id,{}).get("count",0)
			if meetings:
				var count="1 día" if meetings==1 else "%d días"%meetings
				var tradition=meetings>=3 and l.Family.related(l,p,q)
				hint(("Tradición familiar" if tradition else "Meriendas juntos")+"   ·   "+count)
			if l.Visits.accepts(l,p,q):
				cmd("Invitar a casa",meet.bind(p.id,q.id))
				if q.family!=p.family: cmd("Visitar en su casa",meet.bind(q.id,p.id))
			if l.Family.can_tell(l,p,q): cmd("Contar una historia",story.bind(other))
			cmd("Llamar",executed.bind("Llamar",other))
			cmd("Enviar mensaje",chat_with.bind(other))
			if q.world==p.world:
				for verb in ["Conversar","Discutir"]: cmd(verb,executed.bind(verb,other))
				if l.romance(p,q):
					cmd("Coquetear",executed.bind("Coquetear",other))
					if p.partner==other: cmd("Divorciarse",executed.bind("Divorciarse",other))
					elif p.links.get(other,0)>=65 and p.partner==-1 and q.partner==-1: cmd("Casarse",executed.bind("Casarse",other))
			cmd("Controlar a "+q.name,l.switch_to.bind(other))
		"Diario":
			hint(p.name+"   ·   "+D.TRAITS[p.trait])
			cmd("Árbol familiar",family_tree.bind(p.id))
			for msg in p.diary: hint(msg)
			if p.diary.is_empty(): hint("Aún no hay recuerdos.")
			for i in p.parents: hint("Progenitor · "+l.s.people[i].name)
			if p.partner!=-1: hint("Pareja · "+l.s.people[p.partner].name)
			go("Contactos")
		_: extra(id,h,p)
func slider(lo,hi,val,step,p=null):
	var s=HSlider.new()
	s.min_value=lo
	s.max_value=hi
	s.step=step
	s.value=val
	s.custom_minimum_size=Vector2(225,27)
	(p if p else pane).add_child(s)
	return s
func input_field(value,placeholder="Nombre y apellidos"):
	var field=LineEdit.new()
	field.placeholder_text=placeholder
	field.text=value
	field.max_length=28
	field.add_theme_font_override("font",FONT)
	field.add_theme_stylebox_override("normal",style("173550"))
	pane.add_child(field)
	return field
func call_taxi():
	if Taxi.reserve(l,lot):
		g.go_to_person()
		g.screen("")
		g.sync_taxi()

func meet(host,guest):
	if l.Visits.start(l,host,[guest]):
		g.screen("")
		g.go_to_person()
func cancel(index):
	if index==0 and Taxi.current(l.player()).get("phase",-1)==Taxi.RIDING: return
	if index==0: l.Nursery.Outing.recall(l,l.player(),g.accum)
	# Keep the visual fraction of the current segment when cancelling outdoors.
	if index==0 and not g.room and l.player().tasks and l.player().tasks[0].path:
		var actor=g.people[l.s.active]
		if actor.visible and actor.position.distance_to(l.player().pos)<1.25: l.player().pos=actor.position
	var gathering=-1
	for task in l.player().tasks.slice(index):
		if task.has("visit_home"): gathering=task.visit_home
		if task.other>=0:
			var q=l.s.people[task.other]
			if q.tasks and q.tasks[0].verb=="Escuchar" and q.tasks[0].other==l.s.active: q.tasks.pop_front()
	if gathering>=0:
		# Remove earlier cancelled tasks before disbanding the group so the return walk survives.
		var last=l.player().tasks.pop_back()
		l.player().tasks.resize(index)
		l.player().tasks.append(last)
		l.Visits.stop(l,gathering)
	else: l.player().tasks.resize(index)
	if index==0 and l.s.get("vigils",{}).get(l.household().id,{}).get("host",-1)==l.s.active:
		l.Legacy.cancel(l,l.household().id)
	g.sync_taxi()
	g.screen(page)
func choose_lot(i):
	lot=i
	g.screen("Solar")
func walk_to_lot():
	l.queue(l.player(),"Caminar",Atlas.doorstep(lot),1)
	g.go_to_person()
	g.screen("")
func overhead():
	g.map_view()
	g.screen("")
func practice(i):
	l.queue(l.player(),"Practicar",null,30,-1,i)
	g.screen("")
func job_change(i):
	if l.employ(i): g.screen(page)
func enroll(i):
	l.enroll(i)
	g.screen(page)
func contact(i):
	other=i
	g.screen("Contacto")
func sell(prop):
	l.household().rentals.erase(prop)
	l.household().money+=3600
	g.screen(page)
func purchase(prop):
	if l.spend(4000):
		l.household().rentals.append(prop)
		g.screen(page)
func open_slot(i):
	var file=Archive.load_slot(i)
	if file:
		l.s=file.state
		g.current_slot=maxi(1,i)
		g.reload_world()
		if file.recovered: l.tell("Se recuperó la copia de seguridad")
func save_slot(i,title=""):
	if title.is_empty(): title=l.household().surname+"  ·  "+Atlas.WORLDS[l.world()]
	var ok=Archive.save(i,l.s,title)
	if ok: g.current_slot=maxi(1,i)
	l.tell("Partida guardada" if ok else "No se pudo guardar")
	return ok
func quit_game():
	if save_slot(0): g.close_game()
func extra(id,h,p):
	match id:
		"Guardar","Cargar":
			var title=input_field("","Nombre de la partida") if id=="Guardar" else null
			var count=0
			for i in 6:
				var entry=Archive.load_slot(i)
				if i==0 and id=="Guardar": continue
				if entry:
					hint(("%d   ·   "%i)+entry.title+"   /   "+entry.date)
					count+=1
				if id=="Guardar":
					cmd(("Sobrescribir " if entry else "Guardar en ranura ")+str(i),write_slot.bind(i,title))
				elif entry:
					var row=container(pane,true)
					button(row,"Cargar",open_slot.bind(i),OCEAN,PAPER)
					button(row,"Renombrar",manage.bind(i,"Renombrar"))
					button(row,"Borrar",manage.bind(i,"Eliminar"))
			if count==0 and id=="Cargar": hint("Aún no hay partidas guardadas.")
		"Renombrar":
			var entry=Archive.load_slot(slot_id)
			var field=input_field(entry.title)
			cmd("Guardar nombre",func():
				Archive.save(slot_id,entry.state,field.text)
				g.screen("Cargar"))
		"Eliminar":
			hint("Se eliminarán la partida de la ranura %d y su copia de seguridad."%slot_id)
			cmd("Confirmar eliminación",func():
				Archive.remove(slot_id)
				g.screen("Cargar"))
		"Viajes":
			if l.s.holiday:
				hint("Regreso dentro de %d horas"%ceili((l.s.holiday.until-l.s.time)/60.0))
				cmd("Volver hoy",l.return_trip)
			else:
				hint("125 € por persona y 95 € por día de alojamiento.")
				var where=select(pane,Atlas.WORLDS,(p.world+1)%6)
				var duration=select(pane,["1 día","2 días","3 días","4 días","5 días","6 días","7 días"])
				cmd("Viajar en solitario",func(): l.travel(where.selected,duration.selected+1,false))
				cmd("Viajar con el hogar",func(): l.travel(where.selected,duration.selected+1,true))
		"Agenda":
			hint("%s, día %d   ·   %s"%[D.DAYS[l.day()%7],l.day()+1,l.now()])
			for e in l.s.events: hint("Día %d   ·   %s   ·   %s"%[e.time/1440+1,e.title,e.place])
			var title=input_field("","Nombre de la celebración")
			var venue=select(pane,Atlas.SITES[p.world])
			var delay=select(pane,["Hoy o mañana a las 19 h","Dentro de dos días","Dentro de tres días"])
			cmd("Organizar celebración  ·  160 €",func():
				if title.text!="" and l.spend(160):
					var day=l.day()+(1 if l.hour()>=19 else 0)+delay.selected
					l.s.events.append({"host":p.id,"title":title.text,"place":Atlas.SITES[p.world][venue.selected],"time":day*1440+1140})
					g.screen(page))
			for e in l.s.history: hint("Celebrado   ·   "+e.title)
		"Negocios":
			hint("Fondos del hogar   ·   %d €"%h.money)
			for firm in h.firms:
				var f=firm
				text_in(pane,f.name,21)
				hint("Caja neta %d €  ·  Reputación %d  ·  Stock %d"%[f.sales-f.cost,f.rep,f.stock])
				hint("Equipo %d  ·  Precio %d €  ·  Apertura %02d h"%[f.staff,f.price,f.start])
				var a=container(pane,true)
				button(a,"Emplear",trade.bind(f,"staff",1,100))
				button(a,"Despedir",trade.bind(f,"staff",-1,0))
				button(a,"Stock +25",trade.bind(f,"stock",25,80))
				var b=container(pane,true)
				button(b,"+1 €",trade.bind(f,"price",1,0))
				button(b,"−1 €",trade.bind(f,"price",-1,0))
				button(b,"Hora +1",trade.bind(f,"start",1,0))
				button(b,"Anuncio",trade.bind(f,"rep",10,70))
				cmd("Vender por 1 200 €",sell_firm.bind(f))
			var title=input_field("","Nombre comercial")
			var options=[]
			for i in D.FIRMS.size(): options.append(D.FIRMS[i]+"  ·  %d €"%(1800+75*i))
			var kind=select(pane,options)
			cmd("Abrir un negocio",func():
				l.open_firm(kind.selected,title.text)
				g.screen(page))
			hint("Contratación 100 €. Reposición 80 €. Publicidad 70 €. Cada turno dura nueve horas.")
		"Mascotas":
			pets_page(h,p)
		"Refugio":
			shelter(h)
		"Construir":
			if not g.room:
				if h.world==l.world(): cmd("Entrar en mi vivienda",prepare_build.bind(h.lot))
				else: hint("Regresa de vacaciones para reformar tu vivienda.")
				return
			var search=input_field(browse_text,"Buscar muebles, uso o material")
			search.clear_button_enabled=true
			search.text_changed.connect(func(value):
				browse_text=value
				list_items())
			var group=select(pane,Decor.Catalog.GROUPS,browse_group)
			group.item_selected.connect(func(i):
				browse_group=i
				list_items())
			var pair=container(pane,true)
			button(pair,"Deshacer",g.undo)
			button(pair,"Rehacer",g.undo.bind(true))
			var affordable=button(pair,"A mi alcance",func():
				budget_only=not budget_only
				g.screen("Construir"),MINT if budget_only else SOFT)
			affordable.tooltip_text="Mostrar solo los objetos que se pueden pagar"
			var row=container(pane,true,14)
			text_in(row,"Acabado",16)
			var palette=select(row,["Petróleo","Arcilla","Arena","Pizarra","Rosa"],g.build_color)
			palette.item_selected.connect(func(i): g.build_color=i)
			shelf=container(pane,false,7)
			list_items()
		"Ajustes":
			cmd("Pantalla completa / ventana",g.fullscreen)
			hint("Calidad gráfica")
			var prefs=g.preferences
			var quality=select(pane,["Baja","Media","Alta"],prefs.quality)
			quality.item_selected.connect(prefs.change_quality.bind(g))
			if RenderingServer.get_current_rendering_method()=="gl_compatibility":
				hint("Compatibilidad · OpenGL sin reflejos en pantalla ni desenfoque de lente.")
			hint("Música")
			slider(0,1,prefs.music,0.01).value_changed.connect(prefs.change_volume.bind("music",g))
			hint("Sonidos de interfaz")
			slider(0,1,prefs.effects,0.01).value_changed.connect(prefs.change_volume.bind("effects",g))
			cmd("Autonomía   ·   "+("Sí" if l.s.autonomy else "No"),toggle.bind("autonomy"))
			cmd("Envejecimiento   ·   "+("Sí" if l.s.aging else "No"),toggle.bind("aging"))
			hint("Duración de la estación")
			var duration=select(pane,["7 días","14 días","28 días"],[7,14,28].find(l.s.length))
			duration.item_selected.connect(season_length)
			hint("Necesidades")
			var level=select(pane,["Relajado","Normal","Difícil"],[0.65,1.0,1.4].find(l.s.difficulty))
			level.item_selected.connect(func(i): l.s.difficulty=[0.65,1.0,1.4][i])
		"Créditos":
			hint("Proyecto original de simulación de vida. Nombre provisional. Sin afiliación con Electronic Arts ni Maxis.")
			hint("Motor Godot 4.7.2   /   Licencia MIT")
			hint("Modelos y materiales de Poly Haven y MakeHuman bajo CC0. Tipografía Outfit bajo SIL OFL.")
			hint("Música original   /   Ventanas, Planos, Azotea.")
			go("Portada")
func prepare_build(i):
	g.inside(i)
	g.screen("Construir")
func choose_item(i):
	g.build_angle=0.
	g.build_item=i
	g.screen("")
func manage(i,what):
	slot_id=i
	g.screen(what)
func write_slot(i,field):
	if save_slot(i,field.text): g.screen("")
func trade(f,k,step,cost):
	if k=="staff" and f.staff+step<0: return
	if k=="price" and f.price+step<1: return
	if cost and not l.spend(cost): return
	f.cost+=cost
	f[k]+=step
	f.rep=mini(100,f.rep)
	f.start%=24
	g.screen(page)
func sell_firm(f):
	l.household().firms.erase(f)
	l.household().money+=1200
	g.screen(page)
func feed(pet):
	if l.feed(pet): g.screen(page)
func toggle(key):
	l.s[key]=not l.s[key]
	g.screen(page)
func list_items():
	for child in shelf.get_children():
		shelf.remove_child(child)
		child.queue_free()
	var balance=l.household().money
	var items=Decor.Catalog.search(browse_text,browse_group,budget_only,balance)
	text_in(shelf,"%d objetos    ·    %d € disponibles"%[items.size(),balance],16,OCEAN)
	if items.is_empty():
		text_in(shelf,"Prueba con otro término o categoría.",15,MID)
	for i in items:
		var row=Decor.ITEMS[i]
		var b=button(shelf,"%s   ·   %d €"%[row[0],row[1]],choose_item.bind(i),SOFT,INK,370)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.disabled=balance<row[1]
		b.tooltip_text="Sin fondos suficientes" if b.disabled else "Colocar en "+row[9]
		var sub=text_in(shelf,row[4],15,MID,351)
		sub.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

const Mobile=preload("mobile.gd")
const PHONE_APPS=["Contactos","Mensajes","Redes","Trabajo","Viajes","Banco","Cámara","Calendario","Negocios","Universidad","Mapa","Comprar"]
const APP_PAGE={"Trabajo":"Profesión","Calendario":"Agenda","Comprar":"Construir","Cámara":"Foto"}
func phone():
	var body=card(overlay,"030e1e",9,44)
	place(body,0,0,.5,.5)
	var rim=body.get_theme_stylebox("panel")
	rim.set_border_width_all(3)
	rim.border_color=Color("657e93")
	var display=card(body,"0b243c",21,37)
	var column=container(display,false,20)
	var status=container(column,true)
	text_in(status,l.now(),15,INK,135)
	var lens=card(status,"031222",1,10)
	lens.custom_minimum_size=Vector2(70,18)
	var charge=text_in(status,"Brisa   5G",14,MID)
	charge.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	charge.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	var title=container(column,true,12)
	text_in(title,"Móvil",39)
	symbol(title,"Teléfono",24,MINT)
	var grid=GridContainer.new()
	grid.columns=4
	grid.add_theme_constant_override("h_separation",10)
	grid.add_theme_constant_override("v_separation",18)
	column.add_child(grid)
	for app in PHONE_APPS:
		var cell=container(grid,false,5)
		var b=decorate(button(cell,"",g.screen.bind(APP_PAGE.get(app,app)),"173550",INK,70),app,37)
		b.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
		b.custom_minimum_size.y=70
		b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		if app in ["Contactos","Viajes","Negocios","Banco"]: b.add_theme_color_override("icon_normal_color",Color(MINT))
		b.tooltip_text=app
		text_in(cell,app,14,INK,89).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	separator(column)
	var today=container(column,true,10)
	var weather=l.forecast()
	icon_button(today,str(weather.temp)+" °C",g.screen.bind("El tiempo"),weather.icon).tooltip_text="El tiempo"
	text_in(today,"%s, día %d   ·   %s"%[D.DAYS[l.day()%7],l.day()+1,D.SEASONS[l.season()]],15,MID)
	var actions=container(column,true)
	icon_button(actions,"Llamar",g.screen.bind("Contactos"),"Teléfono",true,118)
	icon_button(actions,"Mensajes",g.screen.bind("Mensajes"),"",false,131)
	icon_button(actions,"Cerrar",g.screen.bind(""),"",false,111)
	var swipe=card(column,"deeff9",0,3)
	swipe.custom_minimum_size=Vector2(120,4)
	swipe.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
func timestamp(t):
	return "Día %d   ·   %02d:%02d"%[t/1440+1,t/60%24,t%60]
func chat_with(id):
	other=id
	g.screen("Chat")
func send_message(field):
	if Mobile.exchange(l,other,field.text): g.screen("Chat")
	else: l.tell("Escribe un mensaje para un contacto disponible")
func bank_move(amount):
	if Mobile.transfer(l,amount): g.screen("Banco")
	else: l.tell("Saldo insuficiente para esa operación")
func mobile_page(id,p,h):
	icon_button(pane,"Volver al móvil",g.screen.bind("Teléfono"),"Atrás")
	match id:
		"Banco":
			hint("Cuenta familiar   ·   "+h.surname)
			text_in(pane,cash(h.money),32,MINT)
			hint("Ahorro   ·   "+cash(h.get("savings",0)))
			for amount in [50,250,1000]:
				var row=container(pane,true)
				button(row,"Ingresar %d €"%amount,bank_move.bind(amount),SOFT,INK,183).disabled=h.money<amount
				button(row,"Retirar %d €"%amount,bank_move.bind(-amount),SOFT,INK,183).disabled=h.get("savings",0)<amount
			separator(pane)
			hint("Últimos traspasos")
			for entry in h.get("transfers",[]):
				hint("%s    ·    %+d €    ·    %s"%[timestamp(entry.time),entry.amount,l.s.people[entry.who].name])
		"Mensajes":
			var known=[]
			for msg in p.get("messages",[]):
				var to=msg.from if msg.from!=p.id else msg.to
				if to in known: continue
				known.append(to)
				cmd(l.s.people[to].name+"   ·   "+timestamp(msg.time),chat_with.bind(to))
				hint(msg.text)
			separator(pane)
			hint("Iniciar conversación")
			for q in l.s.people:
				if q.age>=6 and q.id!=p.id and q.alive and q.id not in known and (q.world==p.world or p.links.has(q.id)):
					cmd(q.name,chat_with.bind(q.id))
		"Chat":
			hint("Conversación con "+l.s.people[other].name)
			if l.s.people[other].alive:
				var field=input_field("","Escribe un mensaje")
				field.max_length=160
				field.text_submitted.connect(func(_value): send_message(field))
				var row=container(pane,true)
				icon_button(row,"Enviar",send_message.bind(field),"Viajes",true)
				icon_button(row,"Llamar",executed.bind("Llamar",other),"Teléfono")
				icon_button(row,"Bandeja",g.screen.bind("Mensajes"),"Mensajes")
			else:
				hint("Conversación archivada")
				go("Mensajes")
			for msg in p.get("messages",[]):
				if other!=msg.from and other!=msg.to: continue
				separator(pane)
				text_in(pane,("Tú" if msg.from==p.id else l.s.people[other].name)+"   ·   "+timestamp(msg.time),14,MINT)
				hint(msg.text)
		"Redes":
			hint("Plaza   ·   Publicaciones del vecindario")
			var field=input_field("","Comparte una novedad")
			field.max_length=160
			icon_button(pane,"Publicar",func():
				if Mobile.post(l,field.text): g.screen("Redes"),"Redes",true)
			for post in l.s.get("posts",[]):
				separator(pane)
				hint(l.s.people[post.from].name+"   ·   "+timestamp(post.time))
				hint(post.text)
				var like=icon_button(pane,"Me gusta   ·   "+str(post.likes.size()),react.bind(post),"Rasgos")
				like.disabled=p.id==post.from or p.id in post.likes
func react(post):
	if Mobile.react(l,post): g.screen("Redes")

func camera_controls():
	overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var grid=preload("composition.gd").new()
	overlay.add_child(grid)
	grid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grid.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var panel=card(overlay,PAPER,21,24)
	place(panel,-26,0,1,.5)
	var layout=container(panel,false,12)
	var head=container(layout,true,12)
	symbol(head,"Cámara",25,MINT)
	text_in(head,"Fotografía",25,INK,167)
	icon_button(head,"",g.screen.bind(""),"Cerrar").tooltip_text="Volver a la partida"
	separator(layout)
	adjust(layout,"Campo de visión","°",22,86,g.cam.fov,1,func(v): g.cam.fov=v)
	if RenderingServer.get_current_rendering_method()=="gl_compatibility":
		text_in(layout,"Desenfoque desactivado en Compatibilidad",14,MID)
	else:
		var focus=adjust(layout,"Enfoque"," m",.5,100,g.lens_distance,.05,func(v):
			g.lens_distance=v
			g.focus_lens())
		icon_button(layout,"Enfocar el centro de giro",func(): focus.value=g.distance,"Personaje")
		adjust(layout,"Desenfoque"," %",0,100,g.bokeh*500,1,func(v):
			g.bokeh=v*.002
			g.focus_lens())
	adjust(layout,"Exposición"," EV",-2.,2.,0.,.1,func(v): g.cam.attributes.exposure_multiplier=pow(2,v))
	separator(layout)
	icon_button(layout,"Mostrar u ocultar guías",func(): grid.visible=not grid.visible,"Mapa")
	text_in(layout,"WASD   Mover     ·     Q / E   Altura",15,MID)
	text_in(layout,"Botón derecho   Girar     ·     Rueda   Zoom",15,MID)
	text_in(layout,"H   Ocultar panel     ·     Esc   Salir",15,MID)
	icon_button(layout,"Hacer foto   ·   F12",g.photograph,"Cámara",true)
func adjust(parent,title,units,lo,hi,value,step,callback):
	var labels=container(parent,true)
	text_in(labels,title,16,INK,165)
	var amount=text_in(labels,str(snappedf(value,.01))+units,16,MINT,94)
	amount.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	var input=slider(lo,hi,value,step,parent)
	input.value_changed.connect(func(v):
		amount.text=str(snappedf(v,.01))+units
		callback.call(v))
	return input

func pets_page(h,p):
	l.Pets.ensure(h)
	if h.pets:
		pet_id=clampi(pet_id,0,h.pets.size()-1)
		var names=h.pets.map(func(a): return a.name+"  ·  "+a.species)
		var selector=select(pane,names,pet_id)
		selector.item_selected.connect(func(i):
			pet_id=i
			g.screen(page))
		var pet=h.pets[pet_id]
		var badge=l.Pets.TRAITS[pet.trait]+"  ·  "+l.Pets.COATS[pet.coat]
		hint(badge+"  ·  Vínculo contigo "+str(pet.bonds.get(p.id,0)))
		for entry in [["Comida",pet.food],["Salud",pet.health],["Energía",pet.energy],["Diversión",pet.fun],["Aprendizaje",pet.training]]:
			var row=container(pane,true,9)
			text_in(row,entry[0],15,INK,122)
			var bar=meter(row,174,10)
			bar.value=entry[1]
			bar.add_theme_stylebox_override("fill",style("ec9163" if entry[1]<25 else MINT,6,0))
			text_in(row,str(entry[1]),14,MID)
		if pet.health<35: hint("Está enfermo. Pide una consulta veterinaria.")
		if pet.training>=30:
			hint("Trucos · "+", ".join(l.Pets.TRICKS[D.PETS.find(pet.species)].slice(0,pet.training/30)))
		if pet.due>=0: hint("Se espera una cría en %d horas"%ceili((pet.due-l.s.time)/60.))
		icon_button(pane,"Ver a "+pet.name,g.see_pet.bind(pet_id),"Foto",true)
		var care=container(pane,true,7)
		button(care,"Alimentar · 6 €",feed.bind(pet),SOFT,INK,181)
		button(care,"Jugar",pet_activity.bind(pet,0),SOFT,INK,181).disabled=not l.Pets.authorize(pet,0)
		var pair=container(pane,true,7)
		button(pair,"Entrenar",pet_activity.bind(pet,1),SOFT,INK,181).disabled=not l.Pets.authorize(pet,1)
		button(pair,"Descansar",pet_activity.bind(pet,4),SOFT,INK,181)
		if pet.species in ["Perro","Gato","Conejo"]:
			cmd("Pasear por el parque",pet_activity.bind(pet,2)).disabled=not l.Pets.authorize(pet,2)
		cmd("Consulta veterinaria  ·  45 €",pet_activity.bind(pet,3))
		for other_pet in h.pets:
			if l.Pets.available(h)>0 and l.Pets.can_pair(pet,other_pet,l.s.time): cmd("Tener una cría con "+other_pet.name,breed.bind(pet,other_pet))
		separator(pane)
	else:
		hint("Adopta un compañero en el refugio. Los peces y hámsteres se pueden ver en la vivienda.")
	icon_button(pane,"Refugio  ·  %d de 8"%(8-l.Pets.available(h)),g.screen.bind("Refugio"),"Hogar",true)
func shelter(h):
	hint("Adopción  ·  85 €   /   Presupuesto "+str(h.money)+" €")
	var name_field=input_field("","Nombre de la mascota")
	name_field.max_length=24
	var species=select(pane,D.PETS)
	hint("Personalidad")
	var temper=select(pane,l.Pets.TRAITS)
	hint("Color")
	var coat=select(pane,l.Pets.COATS)
	hint("El carácter determina cómo aprende, juega y se relaciona. Los peces y hámsteres viven en casa.")
	icon_button(pane,"Adoptar",func():
		if name_field.text.strip_edges().is_empty(): l.tell("Elige un nombre")
		elif l.adopt(species.selected,name_field.text,temper.selected,coat.selected):
			pet_id=h.pets.size()-1
			g.refresh_pets()
			g.screen("Mascotas"),"Hogar",true)
	cmd("Volver",g.screen.bind("Mascotas"))
func pet_activity(pet,k):
	if l.Pets.schedule(l,pet,k):
		if k==2 and g.room: g.outside()
		g.screen("")
func breed(pet,mate):
	if l.Pets.pair(l,pet,mate): g.screen(page)
	else: l.tell("Falta espacio en el hogar")

func season_length(index):
	var before=l.season()
	l.s.length=[7,14,28][index]
	if before!=l.season():
		var lot=g.city.open_lot
		g.reload_world()
		if lot>=0: g.inside(lot)
		g.screen("Ajustes")
	else: g.update_sky(true)
