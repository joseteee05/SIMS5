extends RefCounted

const WORLDS = ["Greenvale","Sunset Shores","Metropolis Bay","Westbridge","Pinewood","Golden Islands"]
const DISTRICTS = [
	["Casco histórico","Urbanización residencial","Barrio de clase media","Zona rural","Urbanización de lujo"],
	["Paseo marítimo","Puerto deportivo","Casco antiguo","Distrito hotelero","Urbanización costera de lujo"],
	["Distrito financiero","Centro urbano","Distrito nocturno","Barrio artístico","Zona residencial de lujo"],
	["Campus universitario","Residencias estudiantiles","Distrito tecnológico","Barrio universitario","Distrito deportivo"],
	["Pueblo tradicional","Bosque","Estación de esquí","Zona de cabañas","Lago natural"],
	["Isla principal","Costa tropical","Puerto turístico","Resort exclusivo","Aldea tradicional"]]
# Columns are districts. Each entry describes an actual lot.
const SITES = [
	["Ayuntamiento","Escuela","Hospital","Granja","Villa Olmo","Biblioteca","Casa Abril","Café Nube","Mercado","Club de campo","Plaza Mayor","Casa Jacaranda","Parque del Sol","Huerto","Restaurante","Comisaría","Casa Menta","Gimnasio","Bomberos","Casa Nácar"],
	["Hotel Coral","Club náutico","Museo","Hotel Brisa","Villa Sal","Heladería","Restaurante","Casa Alba","Bar Mirador","Casa Arena","Playa Azul","Lonja","Plaza Mayor","Piscina","Club Mar","Chiringuito","Casa Vela","Boutique","Discoteca","Villa Faro"],
	["Banco","Hospital","Hotel Ámbar","Estudio","Casa Azul","Oficinas","Cine","Club Neón","Galería","Casa Cielo","Bolsa","Plaza Mayor","Karaoke","Museo","Parque Este","Rascacielos","Casa Órbita","Bar Eclipse","Teatro","Restaurante"],
	["Universidad","Casa Olivo","Oficinas","Biblioteca","Gimnasio","Aulas","Residencia","Laboratorio","Café Tinta","Piscina","Plaza Mayor","Casa Alba","Parque Sur","Casa Pino","Estadio","Facultad","Comedor","Centro I+D","Bar Aula","Pista"],
	["Mercado","Camping","Hotel Nieve","Casa Roble","Embarcadero","Casa Haya","Refugio","Club Esquí","Cabaña Sol","Restaurante","Plaza Mayor","Sendero","Mirador","Casa Nieve","Parque del Lago","Café Leña","Cabaña Pino","Escuela","Cabaña Oso","Pesca"],
	["Mercado","Playa Coral","Hotel Palma","Spa","Casa Lima","Casa Coco","Club Duna","Café Mar","Villa Loto","Artesanía","Plaza Mayor","Piscina","Restaurante","Parque Azul","Villa Sur","Hotel Sol","Casa Ola","Excursiones","Bar Isla","Huerto"]]
static func center(i):
	return Vector3((i%5-2)*18,0,(floori(i/5.0)-1.5)*18)
static func face(i):
	return 1 if int(i/5)%2 == 1 else -1
static func doorstep(i):
	return center(i)+Vector3(0,0,face(i)*5.35)
static func kind(w,i):
	var n=SITES[w][i].get_slice(" ",0)
	if n in ["Casa","Villa","Cabaña","Residencia"]: return "home"
	if n in ["Plaza","Parque","Playa","Camping","Huerto","Sendero","Mirador","Pista","Pesca","Granja","Piscina","Embarcadero","Estadio"]: return "garden"
	if n in ["Café","Restaurante","Mercado","Comedor","Heladería","Chiringuito","Bar","Lonja"]: return "food"
	if n in ["Club","Discoteca","Karaoke","Teatro","Cine"]: return "music"
	if n in ["Universidad","Escuela","Biblioteca","Laboratorio","Facultad","Aulas","Centro","Museo"]: return "study"
	return "work"
