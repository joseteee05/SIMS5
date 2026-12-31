extends RefCounted

const Nursery=preload("nursery.gd")
const Age=preload("age.gd")
const Birth=Nursery.Birth
const View=preload("nursery_view.gd")
var ui
var sim
var field

func request(adopt):
	if Nursery.request(sim,field.text,adopt):
		if adopt: ui.show_child(sim.s.people.back().id)
		else: ui.g.screen("Crianza")

func plan_return():
	if not Birth.toggle(sim): return
	if Birth.waiting(sim.player()):
		ui.g.screen("")
		ui.g.go_to_person()
	else: ui.g.screen("Crianza")

func choose(id,verb,word=""):
	if verb==Nursery.TEACH and not word:
		ui.g.screen("Primeras palabras")
		return
	if Nursery.care(sim,sim.player(),id,verb,true,word):
		ui.g.screen("")
		ui.g.go_to_person()

func word_panel(screen):
	ui=screen
	sim=ui.l
	var child=sim.s.people[ui.child_id]
	var known=Nursery.Speech.learned(child)
	var first=Nursery.Speech.first(sim.player())
	var panel=ui.card(ui.overlay,ui.PAPER,32,28)
	ui.place(panel,0,0,.5,.5)
	var layout=ui.container(panel,false,18)
	var header=ui.container(layout,true,18)
	ui.symbol(header,"Mensajes",31,ui.MINT)
	var heading=ui.container(header,false,2)
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	ui.text_in(heading,"Primeras palabras",33)
	ui.text_in(heading,child.name+"   ·   "+Age.label(child),18,ui.MID)
	ui.icon_button(header,"Cuidados",ui.show_child.bind(child.id),"Hogar")
	ui.icon_button(header,"Cerrar",ui.g.screen.bind(""))
	ui.separator(layout)
	var status=ui.container(layout,true,16)
	var msg="Elige la primera palabra que aprenderá "+child.name.get_slice(" ",0)+"."
	if known:
		msg="Primera palabra · «"+known.front()+"»"
		if child.has("word_teacher"): msg+=" con "+sim.s.people[child.word_teacher].name
	ui.text_in(status,msg,19,ui.INK).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	ui.text_in(status,"%d de %d aprendidas"%[known.size(),Nursery.WORDS.size()],18,ui.MINT)
	ui.fill_bar(ui.meter(status,137,9),100.*known.size()/Nursery.WORDS.size())
	var deck=ui.container(layout,true,15)
	for word in Nursery.WORDS:
		var column=ui.container(deck,false,7)
		var b=ui.button(column,word.capitalize(),choose.bind(child.id,Nursery.TEACH,word),"fff7e2",ui.DARK,162,23)
		b.custom_minimum_size.y=200
		b.icon=preload("word_lesson.gd").PICTURES[word]
		b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
		b.expand_icon=true
		b.add_theme_constant_override("icon_max_width",136)
		b.add_theme_constant_override("v_separation",8)
		b.accessibility_name=("Repasar " if word in known else "Enseñar ")+word
		var review=word in known
		var label="Repasar" if review else "Enseñar"
		var note=ui.text_in(column,label,16,ui.MINT if review else ui.MID)
		note.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	ui.separator(layout)
	var tip="Enseña una tarjeta y espera la respuesta. Repasar una palabra sirve para pasar tiempo juntos."
	if first and first not in known and sim.player().id in child.parents:
		tip="Tu primera palabra fue «"+first+"». Puedes enseñársela para que siga en la familia."
	if child.has("family_word"): tip="Una palabra de familia · «"+child.family_word+"». Desde los seis años podrás contarle su historia."
	ui.text_in(layout,tip,17,ui.MID)

func build(screen,page):
	ui=screen
	sim=ui.l
	var p=sim.player()
	var h=sim.household()
	var order=sim.s.get("expected",{}).get(h.id,{})
	if page=="Ampliar familia":
		ui.hint("El apellido del hogar es "+h.surname+".")
		field=ui.input_field("","Nombre del bebé")
		field.max_length=20
		var q=Nursery.partner(sim,p)
		if q:
			ui.hint("Progenitores · "+p.name+" y "+q.name)
			if p.age<67 and q.world==p.world:
				ui.hint("El embarazo dura tres días de juego. El bebé heredará rasgos de ambos.")
				ui.cmd("Iniciar embarazo",request.bind(false))
		else:
			ui.hint("Para iniciar un embarazo hace falta una pareja adulta en tu ciudad.")
		ui.hint("La adopción incorpora hoy al hogar a un recién nacido con rasgos propios.")
		ui.cmd("Adoptar",request.bind(true))
		ui.go("Crianza")
		return
	if page=="Crianza":
		if order:
			var left=order.due-sim.s.time
			ui.text_in(ui.pane,"En camino",22,ui.MINT)
			ui.hint(order.name+" · Embarazo de "+sim.s.people[order.parents[0]].name)
			ui.fill_bar(ui.meter(ui.pane,348),100.*(1.-float(left)/Nursery.TERM))
			ui.hint("Trimestre %d de 3   ·   Faltan %d h y %d min"%[1+(Nursery.TERM-left)/1440,left/60,left%60])
			if p.id==order.parents.front():
				if Birth.waiting(p):
					ui.hint("La vuelta está en marcha. Puedes cancelarla desde Acciones.")
					ui.cmd("Seguir personaje",ui.follow_relative)
				else:
					ui.hint("En las dos últimas horas, vuelve a casa cuando termines tus tareas para recibir al bebé en brazos.")
					ui.cmd(Birth.CANCEL if order.get("return_home",false) else Birth.PLAN,plan_return)
					if order.get("return_home",false):
						ui.hint("Vuelta prevista · Al quedar libre en tu ciudad.")
				if p.world==h.world: ui.cmd("Ver la cuna",View.focus_birth.bind(ui.g,p,order.spot,false))
		elif p.age>=18 and h.world==p.world:
			ui.go("Ampliar familia")
		else: ui.hint("Elige a un adulto que esté en su ciudad de residencia para ampliar la familia.")
		for id in h.members:
			var child=sim.s.people[id]
			if not Nursery.young(child): continue
			ui.separator(ui.pane)
			ui.cmd(child.name,ui.show_child.bind(id))
			ui.hint(Age.label(child)+"   ·   "+sim.mood(child))
		ui.cmd("Árbol familiar",ui.family_tree.bind(p.id))
		ui.go("Hogar")
		return
	var child=sim.s.people[ui.child_id]
	ui.text_in(ui.pane,child.name,23,ui.INK)
	ui.hint(Age.label(child)+("   ·   Adoptado" if child.adopted else ""))
	if p.world!=child.world or Nursery.lot(sim,p)<0:
		ui.hint("Vuelve a tu ciudad para ver los cuidados.")
		ui.go("Crianza")
		return
	ui.cmd("Ver en casa",View.focus_child.bind(ui.g,child.id,true))
	for need in [["Alimentación",0],["Energía",1],["Higiene",2],["Afecto",5]]:
		var line=ui.container(ui.pane,true,8)
		ui.text_in(line,need[0],16,ui.INK,121)
		ui.fill_bar(ui.meter(line,157,9),child.needs[need[1]])
		ui.text_in(line,str(roundi(child.needs[need[1]]))+" %",15,ui.MID,55)
	if child.age:
		if child.get("sleep_until",0)>sim.s.time: ui.hint("Durmiendo · %d min"%(child.sleep_until-sim.s.time))
		if child.has("first_reader"):
			ui.hint(Nursery.BOOK+" · %d de 3 días"%mini(3,child.book_days))
			ui.hint("Primera lectura con "+sim.s.people[child.first_reader].name)
		ui.hint("Palabras · %d de %d     Prácticas · %d"%[Nursery.Speech.learned(child).size(),Nursery.WORDS.size(),child.steps])
		if not Nursery.Outing.learned(child): ui.hint("Practica los pasos para que pueda ir a darte un abrazo.")
		elif child.has("first_hug"):
			ui.hint("Primer abrazo con "+sim.s.people[child.first_hug].name+" · %d de 3 días"%mini(3,child.hug_days))
	if child.has("first_arms"):
		ui.hint("Me recibió en brazos · "+sim.s.people[child.first_arms].name)
	elif Birth.eligible(child):
		ui.hint("Puedes darle la bienvenida en brazos durante sus tres primeros días.")
	var carer=Nursery.caregiver(sim,child.id)
	if child.has("homeward"): ui.hint("Volviendo a la alfombra")
	elif carer: ui.hint(carer.name+" · "+carer.tasks.front().verb)
	elif p.age<18: ui.hint("Elige a un adulto del hogar para atenderle.")
	elif p.tasks: ui.hint("Termina o cancela la acción en curso para atenderle.")
	else:
		for verb in Nursery.options(child):
			if verb in [Nursery.TEACH,Nursery.HUG] and child.get("sleep_until",0)>sim.s.time: continue
			ui.cmd(verb,choose.bind(child.id,verb))
	ui.cmd("Árbol familiar",ui.family_tree.bind(child.id))
	ui.go("Crianza")
