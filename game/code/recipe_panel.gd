extends RefCounted
const Book=preload("kitchen.gd")
const Catalog=preload("catalog.gd")
const Data=preload("data.gd")
var ui
var h
var p
var list
var detail
var search
var group
var available
var selection=0
var funds
var count_label

func build(view):
	ui=view
	h=ui.l.household()
	p=ui.l.player()
	Book.prepare(h)
	Book.expire(h,ui.l.s.time)
	var panel=ui.card(ui.overlay,ui.PAPER,26,28)
	ui.place(panel,0,0,.5,.5)
	var column=ui.container(panel,false,16)
	var header=ui.container(column,true,12)
	ui.symbol(header,"Hambre",34,ui.MINT)
	ui.text_in(header,"Recetario",32,ui.INK,200)
	funds=ui.text_in(header,"",17,ui.MINT,264)
	ui.icon_button(header,"Despensa",storage,"Hogar",false,134)
	ui.icon_button(header,"Cerrar",ui.g.screen.bind(""),"Cerrar",false,114)
	var main=ui.container(column,true,22)
	var left=ui.container(main,false,9)
	var filters=ui.container(left,true,9)
	search=LineEdit.new()
	filters.add_child(search)
	search.clear_button_enabled=true
	search.placeholder_text="Plato o ingrediente"
	search.custom_minimum_size=Vector2(205,42)
	search.add_theme_font_override("font",ui.FONT)
	search.add_theme_stylebox_override("normal",ui.style("173550"))
	group=ui.select(filters,["Todo"]+Book.CATEGORIES)
	group.custom_minimum_size.x=168
	var tools=ui.container(left,true,10)
	available=CheckButton.new()
	tools.add_child(available)
	available.text="Solo disponibles"
	available.add_theme_font_override("font",ui.FONT)
	count_label=ui.text_in(tools,"",15,ui.MID)
	var scroller=ScrollContainer.new()
	left.add_child(scroller)
	scroller.custom_minimum_size=Vector2(395,397)
	scroller.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	list=ui.container(scroller,false,5)
	var tray=ui.card(main,"13344b",19,21)
	tray.custom_minimum_size.x=396
	detail=ui.container(tray,false,10)
	search.text_changed.connect(func(_value): refresh())
	group.item_selected.connect(func(_i): refresh())
	available.toggled.connect(func(_v): refresh())
	refresh()

func clear(parent):
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()
func refresh():
	clear(list)
	funds.text="%d €   ·   %d platos aprendidos"%[h.money,h.cooked.size()]
	var needle=Catalog.normalize(search.text)
	var n=0
	var first=-1
	var keep=false
	for r in Book.recipes():
		if group.selected and group.selected!=r.category+1: continue
		var can=ui.l.level(p,r.skill)>=r.level
		if available.button_pressed and (not can or Book.cost(h,r)>maxi(0,h.money)): continue
		if not needle.is_empty() and not Catalog.normalize(r.name+" "+" ".join(r.items)).contains(needle): continue
		if first<0: first=r.id
		if r.id==selection: keep=true
		n+=1
		var row=ui.container(list,true,6)
		var btn=ui.button(row,r.name,show_recipe.bind(r.id),ui.SOFT,ui.INK if can else ui.MID,290,15)
		btn.alignment=HORIZONTAL_ALIGNMENT_LEFT
		btn.clip_text=true
		btn.tooltip_text=r.name
		ui.text_in(row,("%d min"%r.minutes) if can else ("Niv. %d"%r.level),14,ui.MINT if can else "ebba7b",64)
	count_label.text="%d de %d platos"%[n,Book.recipes().size()]
	if first>=0: show_recipe(selection if keep else first)
	else:
		clear(detail)
		ui.text_in(detail,"Sin resultados",24)
		ui.text_in(detail,"Prueba otra categoría o ingrediente.",16,ui.MID)
func show_recipe(id):
	selection=id
	var r=Book.recipes()[id]
	clear(detail)
	var level=ui.l.level(p,r.skill)
	var cost=Book.cost(h,r)
	var portions=2 if r.category<2 else 4
	ui.text_in(detail,Book.CATEGORIES[r.category].to_upper()+"   /   "+Data.SKILLS[r.skill]+" "+str(level),15,ui.MINT)
	ui.text_in(detail,r.name,23)
	ui.text_in(detail,"%d min   ·   %d raciones   ·   Nivel %d"%[r.minutes,portions,r.level],16,ui.MID)
	ui.separator(detail)
	var buy_cost=0
	for ingredient in r.items:
		var row=ui.container(detail,true,10)
		var amount=h.pantry.get(ingredient,0)
		buy_cost+=Book.price(ingredient)
		ui.text_in(row,ingredient.capitalize(),16,ui.INK,190)
		ui.text_in(row,("En casa × %d"%amount) if amount else ("Comprar · %d €"%Book.price(ingredient)),15,ui.MINT if amount else "f9c68a")
	var free=Control.new()
	detail.add_child(free)
	free.size_flags_vertical=Control.SIZE_EXPAND_FILL
	ui.text_in(detail,"Se come una ración y se guarda el resto.",15,ui.MID)
	var cook=ui.icon_button(detail,("Cocinar   ·   %d €"%cost) if level>=r.level else "Requiere %s %d"%[Data.SKILLS[r.skill],r.level],order.bind(id),"Hambre",true)
	cook.disabled=level<r.level or (cost>0 and cost>h.money)
	cook.custom_minimum_size.y=46
	ui.button(detail,"Comprar ingredientes para 3 tandas   ·   %d €"%(buy_cost*3),buy.bind(id),ui.SOFT,ui.INK,0,15).disabled=buy_cost*3>h.money
func storage():
	clear(detail)
	ui.text_in(detail,"Nevera y despensa",24)
	var scroll=ScrollContainer.new()
	detail.add_child(scroll)
	scroll.custom_minimum_size=Vector2(350,338)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	var items=ui.container(scroll,false,8)
	if h.fridge.is_empty(): ui.text_in(items,"Sin raciones preparadas.",16,ui.MID)
	for dish in h.fridge:
		ui.text_in(items,"%s × %d"%[Book.recipes()[dish.recipe].name,dish.count],16)
		ui.text_in(items,"Calidad %d/3   ·   Quedan %d h"%[dish.quality,ceili((dish.until-ui.l.s.time)/60.)],15,ui.MINT)
	ui.separator(items)
	var names=h.pantry.keys()
	names.sort()
	if not names: ui.text_in(items,"Sin ingredientes guardados.",16,ui.MID)
	for ingredient in names: ui.text_in(items,"%s   × %d"%[ingredient.capitalize(),h.pantry[ingredient]],16,ui.MID)
	if h.fridge: ui.icon_button(detail,"Comer la primera ración",eat,"Hambre",true)
	ui.button(detail,"Volver al recetario",refresh)
func order(id):
	if ui.cook_station.is_empty():
		ui.l.tell("Entra en una cocina o regresa a tu vivienda.")
		return
	if Book.order(ui.l,id,ui.cook_station):
		ui.g.screen("")
		ui.l.tell("En camino a la cocina · "+Book.recipes()[id].name)
func eat():
	if ui.l.queue(ui.l.player(),"Comer de casa",null,12): ui.g.screen("")
	else: ui.l.tell("La cola de acciones está llena")
func buy(id):
	if Book.buy(ui.l,Book.recipes()[id],3): refresh()
