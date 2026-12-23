extends CanvasLayer
const Atlas=preload("atlas.gd")
const D=preload("data.gd")
const Archive=preload("archive.gd")
const Decor=preload("interior.gd")
const INK="132c3c"
const OCEAN="006e6a"
const MINT="68efd1"
const PAPER="fffdf6"
const SOFT="e4efed"
const MID="46606c"
const FONT=preload("res://art/OutfitSemi.ttf")
const REG=preload("res://art/Outfit.ttf")
const sections=["Portada","Menú","Hogar","Acciones","Mapa","Solar","Personaje","Profesión","Universidad","Habilidades","Contactos","Contacto","Negocios","Mascotas","Viajes","Agenda","Diario","Construir","Ajustes","Créditos"]
var g
var l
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
var portrait=false
var family_filter=0
func init(game):
	g=game
	l=g.sim
	l.changed.connect(alert)
func style(col,r=14,pad=12,shadow=0):
	var s=StyleBoxFlat.new()
	s.bg_color=Color(col)
	s.set_corner_radius_all(r)
	s.content_margin_left=pad
	s.content_margin_right=pad
	s.content_margin_top=pad*0.68
	s.content_margin_bottom=pad*0.68
	if shadow:
		s.shadow_size=shadow
		s.shadow_color=Color(0,0.07,0.12,0.19)
		s.shadow_offset=Vector2(0,4)
	return s
func container(p,horizontal=false,gap=9):
	var node=HBoxContainer.new() if horizontal else VBoxContainer.new()
	node.add_theme_constant_override("separation",gap)
	p.add_child(node)
	return node
func card(p,col=PAPER,padding=18,r=22):
	var n=PanelContainer.new()
	n.add_theme_stylebox_override("panel",style(col,r,padding,13))
	p.add_child(n)
	return n
func place(node,x,y,a=0,b=0):
	node.set_anchors_preset(Control.PRESET_TOP_LEFT)
	node.anchor_left=a
	node.anchor_right=a
	node.anchor_top=b
	node.anchor_bottom=b
	node.grow_horizontal=Control.GROW_DIRECTION_BEGIN if a==1 else (Control.GROW_DIRECTION_BOTH if a==0.5 else Control.GROW_DIRECTION_END)
	node.grow_vertical=Control.GROW_DIRECTION_BEGIN if b==1 else (Control.GROW_DIRECTION_BOTH if b==0.5 else Control.GROW_DIRECTION_END)
	node.offset_left=x
	node.offset_right=x
	node.offset_top=y
	node.offset_bottom=y
func text_in(p,value,size=17,col=INK,width=0,bold=true):
	var label=Label.new()
	label.text=value
	label.add_theme_font_override("font",FONT if bold else REG)
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",Color(col))
	label.custom_minimum_size.x=width
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	p.add_child(label)
	return label
func button(p,value,callable,col=SOFT,fg=INK,width=0,size=16):
	var b=Button.new()
	p.add_child(b)
	b.text=value
	b.custom_minimum_size=Vector2(width,37)
	b.add_theme_font_override("font",FONT)
	b.add_theme_font_size_override("font_size",size)
	for mode in ["normal","hover","pressed","focus"]:
		var bg=col if mode=="normal" else ("b1f3db" if mode=="hover" else MINT)
		b.add_theme_stylebox_override(mode,style(bg,13,13))
		b.add_theme_color_override("font_"+("color" if mode=="normal" else mode+"_color"),Color(fg if mode=="normal" else INK))
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.pressed.connect(func():
		if g.audio_enabled: g.chime.play()
		b.release_focus()
		callable.call())
	return b
func select(p,items,current=0):
	var node=OptionButton.new()
	p.add_child(node)
	node.add_theme_stylebox_override("normal",style(MID))
	node.add_theme_font_override("font",FONT)
	node.add_theme_font_size_override("font_size",16)
	for v in items: node.add_item(str(v))
	node.select(current)
	return node
func set_speed(speed):
	l.s.speed=speed
	refresh()
func hud_init():
	hud=Control.new()
	add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	widgets.clear()
	var panel=card(hud,"122d3df5",13)
	place(panel,24,22)
	var row=container(panel,true,14)
	var img=TextureRect.new()
	img.texture=preload("res://art/brisa.svg")
	img.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.custom_minimum_size=Vector2(47,47)
	row.add_child(img)
	var left=container(row,false,0)
	text_in(left,Atlas.WORLDS[l.world()],23,PAPER)
	widgets.date=text_in(left,"",14,"a5dacf")
	var right=card(hud,"122d3df5",10)
	place(right,-24,22,1)
	var nav=container(right,true,5)
	for key in ["Mapa","Hogar","Construir","Menú"]:
		button(nav,key,g.screen.bind(key),"203e4c" if key!="Menú" else MINT,PAPER if key!="Menú" else INK,76)
	var tab=card(hud,"fffdf6fb",17)
	place(tab,24,-24,0,1)
	var column=container(tab,false,7)
	var p=l.player()
	var bar=container(column,true,8)
	button(bar,p.name,g.go_to_person,INK,PAPER,130,19)
	widgets.mood=button(bar,"",g.screen.bind("Diario"),"cef2de","145644",104)
	var needs=GridContainer.new()
	needs.columns=2
	needs.add_theme_constant_override("h_separation",15)
	needs.add_theme_constant_override("v_separation",4)
	column.add_child(needs)
	widgets.bars=[]
	for n in 8:
		var line=container(needs,true,3)
		text_in(line,D.NEEDS[n],14,MID,74)
		var prog=ProgressBar.new()
		line.add_child(prog)
		prog.custom_minimum_size=Vector2(64,7)
		prog.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		prog.show_percentage=false
		prog.add_theme_stylebox_override("background",style("dfebe8",4,0))
		prog.add_theme_stylebox_override("fill",style("22af90",4,0))
		widgets.bars.append(prog)
	var center=card(hud,"112b3af7",10)
	place(center,0,-24,0.5,1)
	var line=container(center,true,5)
	widgets.clock=text_in(line,"",22,PAPER,69)
	widgets.speeds={}
	for v in [0,1,4,12]:
		widgets.speeds[v]=button(line,"II" if v==0 else str(v)+"×",set_speed.bind(v),INK,PAPER,47,17)
	var wallet=card(hud,"fffdf6fb",12)
	place(wallet,-24,-24,1,1)
	var foot=container(wallet,false,7)
	var top=container(foot,true,8)
	widgets.money=text_in(top,"",22,OCEAN,104)
	widgets.task=button(top,"",g.screen.bind("Acciones"),SOFT,MID,130,14)
	var shortcuts=container(foot,true,6)
	for key in (["Salir al barrio","Construir"] if g.room else ["Acciones","Contactos","Agenda"]):
		button(shortcuts,key,exit_room if key=="Salir al barrio" else g.screen.bind(key),OCEAN if key=="Acciones" else SOFT,PAPER if key=="Acciones" else INK)
	if g.build_item>=0:
		var box=card(hud,INK,10)
		place(box,0,98,0.5)
		var tools=container(box,true)
		text_in(tools,"%s    ·    %d €    ·    Mayús para ajuste fino"%[Decor.ITEMS[g.build_item][0],Decor.ITEMS[g.build_item][1]],15,PAPER)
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
func refresh():
	if not is_instance_valid(hud): return
	var p=l.player()
	widgets.date.text=D.DAYS[l.day()%7]+"  ·  "+D.SEASONS[l.season()]+"  ·  "+str(l.day()+1)
	var amount=l.household().money
	widgets.money.text=("%d %03d €"%[amount/1000,amount%1000]) if amount>=1000 else str(amount)+" €"
	widgets.clock.text=l.now()
	widgets.mood.text=l.mood(p)
	widgets.task.text=p.tasks[0].verb+"   ·   "+str(p.tasks[0].left)+" min" if p.tasks else "Tiempo libre"
	for n in 8:
		var meter=widgets.bars[n]
		meter.value=p.needs[n]
		meter.get_theme_stylebox("fill").bg_color=Color("df6654" if p.needs[n]<30 else ("edac41" if p.needs[n]<50 else "22af90"))
	for v in widgets.speeds:
		var b=widgets.speeds[v]
		b.add_theme_stylebox_override("normal",style(MINT if l.s.speed==v else INK,12,10))
		b.add_theme_color_override("font_color",Color(INK if l.s.speed==v else PAPER))
func alert():
	if is_instance_valid(toast): toast.queue_free()
	toast=card(self,INK,14)
	place(toast,0,112,0.5)
	text_in(toast,l.notice,17,PAPER)
	toast_until=Time.get_ticks_msec()+3600
func _process(_dt):
	if is_instance_valid(toast) and Time.get_ticks_msec()>toast_until:
		toast.queue_free()
		toast=null
func cmd(title,cb):
	var btn=button(pane,title,cb)
	btn.alignment=HORIZONTAL_ALIGNMENT_LEFT
	return btn
func go(title): cmd(title,g.screen.bind(title))
func executed(verb,target=-1):
	l.action(verb,target)
	g.screen("")
func hint(title):
	var label=text_in(pane,title,16,MID)
	label.custom_minimum_size.x=355
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
func show_screen(id):
	if g.portrait: g.unpose()
	if is_instance_valid(hud): hud.queue_free()
	if is_instance_valid(overlay): overlay.queue_free()
	page=id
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
	var panel=card(overlay,"fffdf6fd",24,24)
	place(panel,34,0,0,0.5)
	var layout=container(panel,false,12)
	var header=container(layout,true,18)
	if id!="Portada":
		text_in(header,page,29,INK,266)
		button(header,"Cerrar",g.screen.bind(""),INK,PAPER,83)
	var scroll=ScrollContainer.new()
	layout.add_child(scroll)
	scroll.custom_minimum_size=Vector2(400,532 if id!="Portada" else (450 if Archive.load_slot(0) else 405))
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	pane=container(scroll,false,8)
	pane.custom_minimum_size.x=379
	var p=l.player()
	var h=l.household()
	match id:
		"Portada":
			if g.room: g.outside()
			g.focus=Vector3(-1.85,2.4,-5.7)
			g.distance=12.4
			g.yaw=-0.41
			g.pitch=0.02
			g.view()
			var logo=container(pane,true,14)
			var mark=TextureRect.new()
			mark.texture=preload("res://art/brisa.svg")
			mark.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			mark.custom_minimum_size=Vector2(84,84)
			mark.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			logo.add_child(mark)
			text_in(logo,"SIMS 5",56)
			text_in(pane,"PROYECTO INDEPENDIENTE   /   USO INTERNO",14,OCEAN)
			button(pane,"Nueva partida",g.screen.bind("Mundos"),OCEAN,PAPER,0,21)
			if Archive.load_slot(0): cmd("Continuar",open_slot.bind(0))
			go("Cargar")
			go("Personaje")
			go("Ajustes")
			go("Créditos")
			cmd("Salir",g.close_game)
		"Mundos":
			hint("Elige dónde comenzará la historia de tu hogar.")
			for i in 6: cmd(Atlas.WORLDS[i],g.start_world.bind(i))
		"Menú":
			for item in ["Guardar","Cargar","Negocios","Profesión","Universidad","Habilidades","Viajes","Mascotas","Agenda","Ajustes","Portada"]: go(item)
			cmd("Guardar y salir",quit_game)
		"Acciones":
			hint(p.name+"   ·   "+l.mood(p))
			for j in p.tasks.size(): cmd("Cancelar   ·   "+p.tasks[j].verb,cancel.bind(j))
			for item in ["Comer","Dormir","Ducharse","Usar el baño","Bailar","Descansar","Meditar","Cocinar","Estudiar","Trabajar"]: cmd(item,executed.bind(item))
			go("Profesión")
			go("Habilidades")
		"Hogar":
			hint("Familia "+h.surname+"   ·   "+str(h.money)+" €")
			cmd("Ver vivienda",g.inside.bind(h.lot))
			for i in h.members: cmd(l.s.people[i].name+"   ·   "+str(l.s.people[i].age)+" años",l.switch_to.bind(i))
			for entry in ["Personaje","Diario","Mascotas","Otros hogares"]: go(entry)
		"Otros hogares":
			for family in l.s.homes: cmd("%s  /  %s  ·  %d"%( [family.surname,Atlas.WORLDS[family.world],family.id+1]),l.switch_to.bind(family.members[0]))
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
			cmd("Centrar cámara",g.visit.bind(lot))
			if Atlas.kind(l.world(),lot)!="garden":
				cmd("Ver interior",g.inside.bind(lot))
			if Atlas.kind(l.world(),lot)=="home" and lot!=h.lot:
				var prop=str(l.world())+"/"+str(lot)
				if prop in h.rentals: cmd("Vender propiedad  ·  3 600 €",sell.bind(prop))
				else: cmd("Comprar para alquilar  ·  4 000 €",purchase.bind(prop))
			go("Mapa")
		"Personaje":
			g.pose()
			var spinbox=card(overlay,INK,9)
			place(spinbox,180,-28,0.5,1)
			var ctrl=container(spinbox,true)
			button(ctrl,"Girar −",g.portrait.turn.bind(-0.46))
			button(ctrl,"Rostro / Cuerpo",g.portrait.zoom,MINT)
			button(ctrl,"Girar +",g.portrait.turn.bind(0.46))
			var name_field=input_field(p.name)
			var identity=input_field(p.gender,"Identidad de género")
			var years=text_in(pane,"Edad   ·   "+str(p.age)+" años",16,MID)
			var age=slider(6,89,p.age,1)
			age.value_changed.connect(func(value): years.text="Edad   ·   "+str(int(value))+" años")
			var traits=select(pane,D.TRAITS,p.trait)
			for key in ["style","shirt","hair","skin","height","width"]:
				var names={"style":"Conjunto","shirt":"Tono de ropa","hair":"Color de pelo","skin":"Tono de piel","height":"Altura","width":"Complexión"}
				var limits={"style":3,"shirt":7,"hair":6,"skin":5,"height":1.13,"width":1.2}
				var coarse=key not in ["width","height"]
				var row=container(pane,true)
				text_in(row,names[key],15,MID,135)
				var s=slider(0 if coarse else 0.86,limits[key],p[key],1 if coarse else 0.01,row)
				s.value_changed.connect(change_appearance.bind(key,coarse))
			button(pane,"Confirmar",func():
				if name_field.text.strip_edges()!="": p.name=name_field.text.strip_edges()
				p.gender=identity.text
				p.age=int(age.value)
				if p.age<18: p.job=-1
				p.trait=traits.selected
				g.spawn(p)
				g.screen(""),OCEAN,PAPER)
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
			for i in D.SKILLS.size(): cmd("%s  ·  Nivel %d"%[D.SKILLS[i],l.level(p,i)],practice.bind(i))
		"Contactos":
			for q in l.s.people:
				if q.id!=p.id and (q.world==p.world or p.links.has(q.id)):
					cmd(q.name+"   ·   "+str(p.links.get(q.id,0)),contact.bind(q.id))
		"Contacto":
			var q=l.s.people[other]
			hint("%s   ·   Afinidad %d"%[q.name,p.links.get(q.id,0)])
			cmd("Llamar",executed.bind("Llamar",other))
			if q.world==p.world:
				for verb in ["Conversar","Discutir"]: cmd(verb,executed.bind(verb,other))
				if l.romance(p,q):
					cmd("Coquetear",executed.bind("Coquetear",other))
					if p.partner==other: cmd("Divorciarse",executed.bind("Divorciarse",other))
					elif p.links.get(other,0)>=65 and p.partner==-1 and q.partner==-1: cmd("Casarse",executed.bind("Casarse",other))
			cmd("Controlar a "+q.name,l.switch_to.bind(other))
		"Diario":
			hint(p.name+"   ·   "+D.TRAITS[p.trait])
			for msg in p.diary: hint(msg)
			if p.diary.is_empty(): hint("Aún no hay recuerdos.")
			for i in p.parents: hint("Progenitor · "+l.s.people[i].name)
			if p.partner!=-1: hint("Pareja · "+l.s.people[p.partner].name)
			go("Contactos")
		_: extra(id,h,p)
func people_angle(): return g.people[l.s.active].rotation.y
func change_appearance(v,key,coarse):
	if coarse: l.player()[key]=int(v)
	else: l.player()[key]=v
	g.portrait.rebuild(l.player())
	var a=people_angle()
	g.spawn(l.player())
	g.people[l.s.active].rotation.y=a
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
	field.add_theme_stylebox_override("normal",style(MID))
	pane.add_child(field)
	return field
func cancel(index):
	for task in l.player().tasks.slice(index):
		if task.other>=0:
			var q=l.s.people[task.other]
			if q.tasks and q.tasks[0].verb=="Escuchar" and q.tasks[0].other==l.s.active: q.tasks.pop_front()
	l.player().tasks.resize(index)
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
			for pet in h.pets:
				hint("%s  ·  %s  ·  Comida %d  ·  Vínculo %d"%[pet.name,pet.species,pet.food,pet.link])
				cmd("Alimentar y jugar  ·  6 €",feed.bind(pet))
			var name_field=input_field("","Nombre de la mascota")
			var species=select(pane,D.PETS)
			cmd("Adoptar  ·  85 €",func():
				if l.adopt(species.selected,name_field.text):
					g.screen(page))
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
			var quality=select(pane,["Baja","Media","Alta"],2 if g.env.ssao_enabled else (1 if g.sun.shadow_enabled else 0))
			quality.item_selected.connect(func(i):
				g.env.ssao_enabled=i==2
				g.env.ssr_enabled=i==2
				g.sun.shadow_enabled=i>0
				g.get_viewport().scaling_3d_scale=[0.6,0.82,1.0][i])
			hint("Música")
			slider(0,1,db_to_linear(g.music.volume_db),0.01).value_changed.connect(func(v): g.music.volume_db=linear_to_db(v))
			hint("Sonidos de interfaz")
			slider(0,1,db_to_linear(g.chime.volume_db),0.01).value_changed.connect(func(v): g.chime.volume_db=linear_to_db(v))
			cmd("Autonomía   ·   "+("Sí" if l.s.autonomy else "No"),toggle.bind("autonomy"))
			cmd("Envejecimiento   ·   "+("Sí" if l.s.aging else "No"),toggle.bind("aging"))
			hint("Duración de la estación")
			var duration=select(pane,["7 días","14 días","28 días"],[7,14,28].find(l.s.length))
			duration.item_selected.connect(func(i): l.s.length=[7,14,28][i])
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
