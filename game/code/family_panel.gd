extends RefCounted

const Family=preload("family.gd")
const Age=preload("age.gd")
const Atlas=preload("atlas.gd")
const Avatar=preload("avatar.gd")
const MINT="68efd1"
const PAPER="092038fa"
const INK="ecfaf9"
const SUB="b1cfe0"
const CENTER=386.
const BOX=Vector2(184,134)
var ui
var sim
var board
var cards={}

func line(a,b):
	var path=Line2D.new()
	path.width=2.5
	path.default_color=Color("69c5bcab")
	var mid=(a.y+b.y)*.5
	path.points=PackedVector2Array([a,Vector2(a.x,mid),Vector2(b.x,mid),b])
	board.add_child(path)

func family_card(id,point,selected):
	var person=sim.s.people[id]
	var panel=ui.button(board,"",ui.family_tree.bind(id),"174158" if selected else "15344b",INK)
	panel.position=point-BOX*.5
	panel.size=BOX
	panel.tooltip_text=person.name+" · Ver su rama"
	var normal=ui.style("174958" if selected else "173650",19,0,9)
	normal.set_border_width_all(2 if selected else 1)
	normal.border_color=Color(MINT if selected else "3b6575")
	panel.add_theme_stylebox_override("normal",normal)
	panel.add_theme_stylebox_override("hover",ui.style("22526b",19,0))
	if DisplayServer.get_name()!="headless":
		var avatar=Avatar.new()
		panel.add_child(avatar)
		avatar.size=Vector2i(160,160)
		var portrait=TextureRect.new()
		portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
		portrait.texture=avatar.headshot(person)
		portrait.material=ShaderMaterial.new()
		portrait.material.shader=preload("medallion.gdshader")
		panel.add_child(portrait)
		portrait.position=Vector2(55,7)
		portrait.size=Vector2(74,74)
	var label=ui.text_in(panel,person.name,18,INK,174)
	label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.position=Vector2(5,82)
	label.size.x=174
	var age=ui.text_in(panel,Age.label(person),14,MINT if selected else SUB,180,false)
	age.position=Vector2(2,106)
	age.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER

func build(owner):
	ui=owner
	sim=ui.l
	var id=ui.tree_id if ui.tree_id>=0 and ui.tree_id<sim.s.people.size() else sim.s.active
	ui.tree_id=-1
	var person=sim.s.people[id]
	var focus=id
	var kids=Family.children(sim,id)
	# If the selected person is at the tip of a branch, frame the next
	# generation too. Keep parents and siblings clickable at either end.
	if not person.parents and kids.size()==1: focus=kids[0]
	elif kids.is_empty() and person.parents: focus=person.parents[0]
	var mid=sim.s.people[focus]
	var peers=[focus]
	if mid.partner>=0: peers.append(mid.partner)
	var parents=mid.parents.duplicate()
	var children=Family.children(sim,focus)
	var root=ui.card(ui.overlay,PAPER,25,32)
	ui.place(root,0,0,.5,.5)
	var column=ui.container(root,false,8)
	var header=ui.container(column,true,12)
	ui.symbol(header,"Hogar",31,MINT)
	ui.text_in(header,"Árbol familiar",31,INK,360)
	var back=ui.icon_button(header,"Mi rama",ui.family_tree.bind(sim.s.active),"Personaje")
	back.size_flags_horizontal=Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
	ui.icon_button(header,"Hogar",ui.g.screen.bind("Hogar"))
	ui.icon_button(header,"Cerrar",ui.g.screen.bind(""))
	ui.separator(column)
	var row=ui.container(column,true,18)
	var scroll=ScrollContainer.new()
	scroll.custom_minimum_size=Vector2(772,543)
	row.add_child(scroll)
	board=Control.new()
	board.custom_minimum_size=Vector2(maxf(772.,children.size()*198.+12.),523)
	scroll.add_child(board)
	var rows=[parents,peers,children]
	for j in 3:
		var list=rows[j]
		for k in list.size():
			var x=board.custom_minimum_size.x*.5+(k-(list.size()-1)*.5)*198.
			cards[list[k]]=Vector2(x,89.+j*177.)
	for key in cards:
		for parent in sim.s.people[key].parents:
			if parent in cards and cards[parent].y<cards[key].y:
				line(cards[parent]+Vector2.DOWN*66,cards[key]+Vector2.UP*66)
	if peers.size()==2: line(cards[focus],cards[mid.partner])
	for key in cards: family_card(key,cards[key],key==id)
	if cards.has(id): scroll.set_deferred("scroll_horizontal",maxi(0,roundi(cards[id].x-CENTER)))
	var details=ui.card(row,"102e46",22,23)
	details.custom_minimum_size.x=301
	var right=ui.container(details,false,11)
	ui.text_in(right,"HISTORIA FAMILIAR",14,MINT)
	var title=ui.text_in(right,person.name,26,INK,260)
	title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	ui.text_in(right,Age.label(person),17,SUB)
	var h=sim.s.homes[person.family]
	ui.text_in(right,Atlas.WORLDS[h.world]+" · "+Atlas.SITES[h.world][h.lot],16,SUB)
	if person.has("first_arms"):
		var welcome=ui.text_in(right,"Me recibió en brazos · "+sim.s.people[person.first_arms].name,16,MINT,253)
		welcome.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		welcome.max_lines_visible=2
	var word=sim.Nursery.Speech.first(person)
	if word:
		var memory="Primera palabra · «"+word+"»"
		if person.has("word_teacher"): memory+=" con "+sim.s.people[person.word_teacher].name
		var caption=ui.text_in(right,memory,17,MINT,253)
		caption.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		caption.max_lines_visible=2
	ui.separator(right)
	var detail=ui.text_in(right,person.diary.front() if person.diary else "Aún no hay recuerdos en el diario.",17,INK,253,false)
	detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	detail.max_lines_visible=3 if person.has("first_arms") else 5
	detail.size_flags_vertical=Control.SIZE_EXPAND_FILL
	if Family.can_tell(sim,sim.player(),person):
		ui.icon_button(right,"Contar una historia",ui.story.bind(id),"Diario",true)
	if not person.alive:
		if person.has("successor"):
			var successor=sim.s.people[person.successor]
			ui.icon_button(right,"Heredó "+successor.name,ui.family_tree.bind(successor.id),"Hogar",true)
		ui.icon_button(right,"Legado del hogar",ui.g.screen.bind("Legado"),"Diario")
	elif sim.Nursery.young(person):
		if person.family==sim.player().family:
			ui.icon_button(right,"Ver cuidados",ui.show_child.bind(id),"Hogar",true)
		else:
			ui.icon_button(right,"Ver contacto",ui.contact.bind(id),"Contactos")
	elif id!=sim.s.active:
		ui.icon_button(right,"Ver contacto",ui.contact.bind(id),"Contactos")
		ui.icon_button(right,"Controlar personaje",sim.switch_to.bind(id),"Personaje",true)
	else:
		ui.icon_button(right,"Ver diario",ui.g.screen.bind("Diario"),"Diario")
		ui.icon_button(right,"Seguir personaje",ui.follow_relative,"Personaje",true)
	ui.text_in(column,"Selecciona un retrato para explorar su rama familiar.",16,SUB,0,false)
