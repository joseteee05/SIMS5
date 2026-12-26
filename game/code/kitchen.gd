extends RefCounted

# El índice de cada receta se guarda en la cola y en el frigorífico. No reordenar.
const CATEGORIES=["Desayunos","Ensaladas","Sopas","Arroces","Pasta","Del mar","De la huerta","Carnes","Panadería","Postres"]
# Cada entrada indica los ingredientes principales. Agua, sal y aceite son básicos de la cocina.
const MENU=[
"""Pan con tomate|pan tomate
Yogur con miel|yogur miel
Tostadas con aguacate|pan aguacate limón
Huevos revueltos|huevo leche
Avena con plátano|avena leche plátano
Tortilla de queso|huevo queso
Batido de fresas|fresa yogur leche
Tostadas francesas|pan leche huevo canela
Huevos con espinacas|huevo espinaca ajo
Porridge de manzana|manzana avena leche canela
Huevos rancheros|huevo maíz tomate chile
Tortitas de arándanos|harina leche huevo arándano
Gofres con nata|harina leche huevo nata
Huevos benedictinos|huevo pan mantequilla limón jamón
Desayuno de la bahía|salmón pan queso huevo aguacate""",
"""Tomate aliñado|tomate ajo
Pepino al yogur|pepino yogur
Ensalada de zanahoria|zanahoria limón
Ensalada verde|lechuga pepino tomate
Ensalada caprese|tomate mozzarella albahaca
Ensalada griega|pepino queso tomate aceituna
Ensalada de lentejas|lenteja zanahoria cebolla
Ensalada de pasta|pasta tomate atún maíz
Ensalada de garbanzos|garbanzo pimiento cebolla
Ensalada de quinoa|quinoa aguacate pepino
Remolacha y nueces|remolacha queso nuez
Ensalada de pollo|pollo lechuga pan queso
Ensalada de salmón|salmón lechuga aguacate limón
Ensaladilla casera|patata atún huevo zanahoria
Ensalada templada de gambas|gamba mango aguacate lechuga chile""",
"""Caldo vegetal|zanahoria cebolla
Sopa de fideos|pasta cebolla zanahoria
Crema de calabaza|calabaza patata leche
Crema de calabacín|calabacín queso patata
Sopa de tomate|tomate cebolla albahaca
Gazpacho|tomate pepino pimiento ajo
Sopa de ajo|ajo pan huevo
Crema de setas|seta nata cebolla
Sopa de cebolla|cebolla queso pan
Sopa de lentejas|lenteja tomate zanahoria comino
Minestrone|pasta judía tomate zanahoria
Crema de puerros|puerro nata patata mantequilla
Sopa de coco|coco pollo jengibre limón
Ramen con huevo|pasta huevo cerdo soja jengibre
Sopa de pescadores|merluza gamba mejillón tomate puerro""",
"""Arroz al ajo|arroz ajo
Arroz con maíz|arroz maíz cebolla
Arroz a la cubana|arroz huevo tomate plátano
Arroz con setas|arroz seta ajo
Arroz con pollo|arroz pollo pimiento
Arroz tres delicias|arroz jamón huevo guisante
Arroz con calabaza|arroz calabaza mantequilla
Arroz al curry|arroz curry coco zanahoria
Risotto de espárragos|arroz espárrago queso mantequilla
Arroz de verduras|arroz judía pimiento alcachofa
Risotto de limón|arroz limón queso albahaca
Arroz con costillas|arroz cerdo ajo tomate
Arroz negro|arroz calamar tinta ajo
Arroz caldoso|arroz gamba tomate merluza
Paella marinera|arroz azafrán gamba mejillón calamar""",
"""Macarrones con tomate|pasta tomate
Espaguetis al ajo|pasta ajo chile
Lazos con queso|pasta queso leche
Pasta con atún|pasta tomate atún
Pasta al pesto|pasta albahaca queso nuez
Pasta con verduras|pasta calabacín zanahoria
Tallarines con setas|pasta seta nata
Fideos con pollo|pasta pollo cebolla soja
Espaguetis con almejas|pasta almeja ajo limón
Pasta con salmón|pasta salmón nata espinaca
Penne con berenjena|pasta berenjena tomate mozzarella
Carbonara|pasta huevo queso panceta
Boloñesa|pasta ternera tomate cebolla zanahoria
Canelones de espinacas|pasta espinaca queso leche harina
Lasaña de la casa|pasta ternera leche queso tomate harina""",
"""Tostada de atún|pan atún
Sardinas al limón|sardina limón
Merluza a la plancha|merluza ajo
Mejillones al vapor|mejillón limón ajo
Gambas al ajillo|gamba ajo chile
Salmón con patatas|salmón patata limón
Calamares fritos|calamar harina limón
Bacalao con tomate|bacalao tomate cebolla
Tacos de pescado|merluza maíz aguacate chile
Ceviche de gambas|gamba cebolla limón mango
Dorada al horno|dorada patata pimiento limón
Atún con sésamo|atún sésamo soja jengibre
Merluza en salsa verde|merluza almeja guisante ajo
Bacalao al pilpil|bacalao ajo chile
Salmón en hojaldre|salmón harina mantequilla espinaca huevo""",
"""Patata asada|patata mantequilla
Zanahoria glaseada|zanahoria miel
Espinacas con ajo|espinaca ajo
Guisantes con jamón|guisante jamón cebolla
Hummus de limón|garbanzo sésamo limón
Setas salteadas|seta ajo cebolla
Pisto de verano|calabacín tomate pimiento
Falafel|garbanzo ajo comino harina
Curry de verduras|coliflor patata curry coco
Tortilla de patata|huevo patata cebolla
Lentejas estofadas|lenteja patata pimiento zanahoria
Calabacines rellenos|calabacín quinoa tomate queso
Berenjenas gratinadas|berenjena tomate queso albahaca
Alcachofas confitadas|alcachofa ajo limón
Milhojas de verduras|berenjena calabacín tomate mozzarella albahaca""",
"""Bocadillo de jamón|pan jamón
Pollo al limón|pollo limón
Lomo con ajo|cerdo ajo
Hamburguesa casera|ternera pan cebolla
Fajitas de pollo|pollo maíz pimiento
Pollo a la miel|pollo miel soja
Pinchos especiados|cerdo comino pimiento
Filete empanado|ternera pan huevo
Albóndigas con tomate|ternera huevo pan tomate
Pollo al curry|pollo coco curry cebolla
Costillas asadas|cerdo miel ajo patata
Ternera con setas|ternera seta nata cebolla
Estofado de ternera|ternera patata zanahoria puerro
Solomillo a la pimienta|ternera nata pimienta mantequilla
Cordero al romero|cordero romero ajo patata cebolla""",
"""Pan plano|harina yogur
Pan de maíz|maíz harina leche
Pan de ajo|harina ajo mantequilla
Panecillos de leche|harina leche levadura
Pan de avena|harina avena levadura
Focaccia al romero|harina levadura romero
Pan de aceitunas|harina aceituna levadura
Pizza margarita|harina levadura tomate mozzarella
Pan de nueces|harina nuez miel levadura
Empanada de atún|harina atún pimiento tomate
Quiche de puerros|harina puerro nata huevo
Brioche|harina huevo mantequilla levadura
Pan de centeno|centeno harina levadura sésamo
Cruasanes|harina mantequilla leche levadura
Trenza de canela|harina canela azúcar huevo mantequilla levadura""",
"""Macedonia|manzana plátano fresa
Manzana asada|manzana canela
Fresas con nata|fresa nata azúcar
Peras a la miel|pera miel nuez
Galletas de avena|avena huevo azúcar
Natillas|leche huevo azúcar canela
Bizcocho de limón|harina limón huevo azúcar
Arroz con leche|arroz leche azúcar canela
Brownie de nueces|chocolate nuez mantequilla huevo
Flan de vainilla|huevo leche vainilla azúcar
Tarta de zanahoria|harina zanahoria huevo canela queso
Mousse de chocolate|chocolate huevo nata
Tarta de queso|queso nata huevo azúcar
Tarta de manzana|harina manzana mantequilla huevo azúcar
Pastel de celebración|harina huevo nata chocolate fresa azúcar"""
]
const PREMIUM=["ternera","cordero","gamba","salmón","bacalao","atún","merluza","dorada","calamar","azafrán","almeja","mejillón"]
const BASIC=["ajo","sal","harina","arroz","patata","azúcar","leche","pasta","huevo","pan","cebolla","canela","tomate"]
static var book=[]
static func price(item):
	return 4 if item in PREMIUM else (1 if item in BASIC else 2)
static func recipes():
	if book.is_empty():
		for category in MENU.size():
			var rank=0
			for row in MENU[category].split("\n",false):
				var columns=row.split("|")
				var level=1+int(rank*9.0/14.)
				var minutes=[5,6,14,18,12,12,11,14,20,10][category]+rank*2
				book.append({"id":book.size(),"name":columns[0],"items":columns[1].split(" "),"category":category,"level":level,"skill":int(category>=8),"minutes":minutes})
				rank+=1
	return book
static func prepare(h):
	if not h.has("pantry"): h.pantry={}
	if not h.has("fridge"): h.fridge=[]
	if not h.has("cooked"): h.cooked={}
static func cost(h,r):
	prepare(h)
	var total=0
	for item in r.items:
		if h.pantry.get(item,0)<1: total+=price(item)
	return total
static func buy(sim,r,count=1):
	var h=sim.household()
	prepare(h)
	if count not in [1,3]: return false
	var total=0
	for item in r.items: total+=price(item)*count
	if not sim.spend(total): return false
	for item in r.items: h.pantry[item]=h.pantry.get(item,0)+count
	sim.tell("Despensa · ingredientes para "+r.name)
	return true
static func order(sim,id,station={}):
	if id<0 or id>=recipes().size(): return false
	var p=sim.player()
	var r=book[id]
	if sim.level(p,r.skill)<r.level:
		sim.tell("Necesitas nivel %d"%r.level)
		return false
	if cost(sim.household(),r)>maxi(0,sim.household().money):
		sim.tell("Falta dinero para los ingredientes")
		return false
	var steps=PackedVector3Array()
	if station.has("spot") and station.has("lot"):
		var nav=sim.Use.navigation(sim,p,station.lot)
		steps=nav.route(sim.Use.start_cell(nav,p,station.lot),nav.cell(station.spot))
		if steps.is_empty():
			sim.tell("Deja libre el acceso a la cocina")
			return false
	if not sim.queue(p,"Cocinar",station.get("door"),r.minutes):
		sim.tell("La cola de acciones está llena")
		return false
	var task=p.tasks.back()
	task.recipe=id
	if station.has("spot"):
		task.indoors=station.spot
		task.facing=station.facing
		if station.has("lot"):
			task.cook_lot=station.lot
			sim.Use.Walk.assign(task,steps,station.lot)
	return true
static func cook(sim,p,id):
	var h=sim.s.homes[p.family]
	var r=recipes()[id]
	var total=cost(h,r)
	if total>0 and total>h.money:
		if p.id==sim.s.active: sim.tell("El presupuesto ha cambiado. No se han gastado ingredientes.")
		return false
	h.money-=total
	for item in r.items:
		if h.pantry.get(item,0)>0:
			h.pantry[item]-=1
			if not h.pantry[item]: h.pantry.erase(item)
	var experience=sim.level(p,r.skill)-r.level
	var quality=clampi(1+int(experience/2)+int(h.cooked.get(id,0)>=3),1,3)
	h.cooked[id]=h.cooked.get(id,0)+1
	var servings=2 if r.category<2 else 4
	h.fridge.append({"recipe":id,"count":servings-1,"until":sim.s.time+1440*(1 if r.category in [1,5] else 3),"quality":quality})
	sim.gain(p,r.skill,24+r.level*3)
	sim.soothe(p,0,50+quality*13)
	sim.soothe(p,4,quality*6)
	if quality>1: sim.emotion(p,"Inspiración",quality)
	if h.cooked[id]==1: sim.memory(p,"Primera receta · "+r.name)
	elif p.id==sim.s.active: sim.tell("%s · %d raciones en la nevera"%[r.name,servings-1])
	return true
static func expire(h,now):
	if h.has("fridge"):
		h.fridge=h.fridge.filter(func(d): return d.until>now and d.count>0)
static func eat(sim,p):
	var h=sim.s.homes[p.family]
	expire(h,sim.s.time)
	if not h.get("fridge",[]): return false
	var dish=h.fridge.front()
	dish.count-=1
	if dish.count<=0: h.fridge.pop_front()
	sim.soothe(p,0,50+dish.quality*13)
	sim.soothe(p,7,5*dish.quality)
	if p.id==sim.s.active: sim.tell("Comida de casa · "+recipes()[dish.recipe].name)
	return true
