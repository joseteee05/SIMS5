extends RefCounted

# Los identificadores son índices persistentes. Se añaden al final para conservar las partidas.
const GROUPS=["Todo","Salón","Dormitorio","Cocina","Baño","Comedor","Oficina","Electrónica","Iluminación","Decoración","Jardín","Arquitectura"]
# Nombre, precio, acción, grupo, descripción, anchura, fondo, altura de apoyo, malla y anclaje.
const ITEMS=[
	["Sofá",420,"Descansar",1,"Tres plazas, piel oscura y reposabrazos curvos.",2.67,.9,0.0,"","suelo"],
	["Cama",580,"Dormir",2,"Cama doble con cabecero de roble y funda de lino.",1.67,2.4,0.0,"","suelo"],
	["Mesa",175,"Comer",5,"Mesa de jardín con dos sillas plegables.",2.0,1.35,.86,"","suelo"],
	["Silla",58,"Descansar",5,"Silla de madera pintada con respaldo de listones.",.46,.51,0.0,"","suelo"],
	["Jardinera",83,"Meditar",10,"Una pequeña colección de flores de temporada.",1.02,.52,0.0,"","suelo"],
	["Lámpara",90,"Descansar",8,"Luz cálida de lectura para el rincón del sofá.",.52,.52,0.0,"","suelo"],
	["Cocina",625,"Cocinar",3,"Fogones, horno eléctrico y cajones bajo encimeras de mármol.",2.14,.73,.96,"","suelo"],
	["Escritorio",345,"Estudiar",6,"Puesto con sillón, ordenador portátil y flexo.",1.86,1.46,.74,"","suelo"],
	["Ducha",480,"Ducharse",4,"Plato bajo con mampara y rociador.",.95,.95,0.0,"","suelo"],
	["Inodoro",210,"Usar el baño",4,"Sanitario compacto con cisterna.",.58,.85,0.0,"","suelo"],
	["Altavoz",170,"Bailar",7,"Caja acústica de dos vías.",.41,.46,0.0,"","suelo"],
	["Estantería",190,"Estudiar",6,"Biblioteca de cinco baldas con libros.",1.75,.58,0.0,"","suelo"],
	["Pared",37,"",11,"Tabique de yeso para separar ambientes.",.14,1.98,0.0,"","suelo"],
	["Ventana",95,"",11,"Panel de cristal alto con marco.",.18,1.6,0.0,"","suelo"],
	["Columna",46,"",11,"Pilar de sección circular.",.36,.36,0.0,"","suelo"],
	["Alfombra",64,"Meditar",1,"Tejido de trama geométrica y tonos claros.",2.65,1.79,0.0,"","textil"],
	["Mesa de centro",147,"Descansar",1,"Mesa baja de madera con base de acero.",1.21,.6,.44,"","suelo"],
	["Mesilla",90,"",2,"Mesilla clásica de madera con cajón.",.57,.42,.70,"","suelo"],
	["Butaca",172,"Descansar",1,"Asiento individual tapizado en piel.",.84,.96,0.0,"","suelo"],
	["Maceta",55,"Meditar",10,"Planta compacta en tiesto de cerámica.",.3,.3,0.0,"","apoyo"],
	["Diván",315,"Dormir",2,"Asiento largo con respaldo para la siesta.",2.2,.9,0.0,"","suelo"],
	["Horno",515,"Cocinar",3,"Cocina eléctrica independiente.",.51,.66,.86,"","suelo"],
	["Ordenador portátil",610,"Estudiar",7,"Portátil abierto para estudiar desde casa.",.46,.32,0.0,"","apoyo"],
	["Lámpara de mesa",110,"Estudiar",8,"Flexo articulado de escritorio.",.27,.28,0.0,"","apoyo"],
	["Cojines de lino",39,"Descansar",1,"Conjunto de cojines de suelo para un rincón de lectura.",1.04,.65,0.0,"throw_pillows_01","apoyo"],
	["Colgante de comedor",129,"",8,"Pantalla suspendida con luz descendente cálida.",.45,.45,0.0,"modern_ceiling_lamp_01","techo"],
	["Aparador bajo",379,"",1,"Mueble ancho de roble con puertas correderas.",2.45,.53,.68,"modern_wooden_cabinet","suelo"],
	["Archivador de madera",249,"",6,"Cajones estrechos para organizar el despacho.",1.15,.5,1.88,"drawer_cabinet","suelo"],
	["Olla de latón",52,"Cocinar",3,"Olla de dos asas y tapa para guisos.",.31,.31,0.0,"brass_pot_01","apoyo"],
	["Sartén",31,"Cocinar",3,"Sartén de metal con mango alargado.",.2,.46,0.0,"brass_pan_01","apoyo"],
	["Hervidor eléctrico",44,"",3,"Hervidor de sobremesa con asa aislante.",.34,.26,0.0,"vintage_electric_kettle","apoyo"],
	["Cuenco de madera",13,"",5,"Cuenco torneado para la mesa.",.15,.16,0.0,"wooden_bowl_02","apoyo"],
	["Planta alta",74,"Meditar",10,"Follaje de interior en maceta de pie.",.6,.6,0.0,"potted_plant_01","suelo"],
	["Planta de rincón",61,"Meditar",10,"Planta de hoja ancha y porte medio.",.67,.66,0.0,"potted_plant_02","suelo"],
	["Lámina enmarcada",96,"",9,"Lámina vertical para la pared del fondo.",.59,.04,0.0,"hanging_picture_frame_01","pared"],
	["Jarrón de cerámica",32,"",9,"Pieza de cerámica para decorar una balda.",.2,.2,0.0,"ceramic_vase_04","apoyo"],
	["Campana industrial",155,"",8,"Lámpara de techo con pantalla metálica.",.55,.55,0.0,"hanging_industrial_lamp","techo"],
	["Sillón de lectura",299,"Descansar",1,"Butaca reclinada de respaldo alto.",1.03,1.2,0.0,"mid_century_lounge_chair","suelo"],
	["Silla de comedor",91,"Descansar",5,"Asiento alto de madera para la mesa de diario.",.44,.58,0.0,"dining_chair_02","suelo"],
	["Reloj de pared",48,"",9,"Reloj de esfera circular para la pared del fondo.",.32,.06,0.0,"wall_clock","pared"],
	["Espejo ornamental",139,"",9,"Marco tallado con acabado antiguo.",.5,.04,0.0,"ornate_mirror_01","pared"],
	["Portarretratos",23,"",9,"Marco de sobremesa con pie de apoyo.",.11,.2,0.0,"standing_picture_frame_01","apoyo"],
	["Cuaderno de anillas",8,"Estudiar",6,"Cuaderno abierto para tomar apuntes.",.58,.21,0.0,"binder_notebook","apoyo"],
	["Ventilador de techo",119,"",7,"Aspas de madera sobre un eje de techo.",1.48,1.48,0.0,"ceiling_fan","techo"],
	["Florero de latón",33,"",9,"Jarrón esbelto de acabado satinado.",.1,.1,0.0,"brass_vase_03","apoyo"],
	["Botellas de bodega",66,"",5,"Colección de botellas decorativas para el aparador.",.68,.11,0.0,"wine_bottles_01","apoyo"],
	["Taburete de barra",72,"Descansar",5,"Asiento redondo para una barra alta.",.49,.49,0.0,"bar_chair_round_01","suelo"],
	["Cómoda vintage",360,"Armario",2,"Cómoda de madera maciza con cajones.",1.72,1.02,1.09,"vintage_wooden_drawer_01","suelo"]]
static func normalize(value):
	var s=value.strip_edges().to_lower()
	for pair in ["áa","ée","íi","óo","úu","üu"]: s=s.replace(pair[0],pair[1])
	return s
static func search(query,group,affordable,balance):
	var matches=[]
	var needle=normalize(query)
	for i in ITEMS.size():
		var row=ITEMS[i]
		if group!=0 and group!=row[3]: continue
		if affordable and balance<row[1]: continue
		if needle.is_empty() or needle in normalize(row[0]+" "+row[2]+" "+row[4]+" "+GROUPS[row[3]]): matches.append(i)
	return matches
