extends RefCounted

const NEEDS=["Hambre","Energía","Higiene","Vejiga","Diversión","Vida social","Comodidad","Bienestar"]
const DECAY=[5.3,4.0,3.8,5.6,3.7,3.0,3.2,2.4]
const REMEDY=["Comer","Dormir","Ducharse","Usar el baño","Bailar","Llamar","Descansar","Meditar"]
const TRAITS=["Creativa","Sociable","Deportista","Ambiciosa","Curiosa","Hogareña"]
const SKILLS=["Cocina","Repostería","Fotografía","Programación","Música","Canto","Pintura","Escritura","Carisma","Deportes","Jardinería","Reparaciones","Lógica","Negociación","Gestión empresarial","Marketing","Producción musical","Mezcla DJ","Baile","Pesca","Investigación","Medicina","Videojuegos"]
# Job title, gross hourly rate, start hour, duration, skill, workplace preference
const JOBS=[
	["Medicina",41,8,7,21,"work"],["Enfermería",26,7,8,21,"work"],["Docencia",23,8,6,8,"study"],
	["Policía",25,9,8,9,"work"],["Bomberos",29,6,8,9,"work"],["Abogacía",39,10,7,13,"work"],
	["Ingeniería",33,8,8,12,"work"],["Programación",34,10,7,3,"work"],["Diseño",22,11,6,6,"study"],
	["Arquitectura",35,9,7,6,"work"],["Chef",26,12,8,0,"food"],["Camarero",17,15,7,8,"food"],
	["Emprendimiento",29,8,7,14,"work"],["DJ",33,19,4,17,"music"],["Artista",22,12,5,6,"study"],
	["Música",25,17,5,4,"music"],["Cantante",28,16,5,5,"music"],["Fotografía",23,11,7,2,"garden"],
	["Periodismo",25,8,7,7,"work"],["Organización de eventos",27,11,7,15,"music"],
	["Agente inmobiliario",27,9,6,13,"home"],["Deporte profesional",31,8,5,9,"garden"],
	["Ciencia",37,9,8,20,"study"],["Creación de contenido",21,13,5,16,"work"],
	["Veterinaria",32,7,6,21,"work"],["Mecánica",24,8,7,11,"work"],["Administración pública",26,8,6,12,"work"],
	["Investigación",33,10,7,20,"study"],["Pilotaje",45,7,8,12,"work"],["Dirección ejecutiva",53,9,9,14,"work"]]
const DEGREES=["Informática","Ingeniería","Medicina","Derecho","Administración de empresas","Marketing","Arquitectura","Diseño","Comunicación","Artes","Educación","Ciencias","Turismo"]
const FIRMS=["Restaurante","Cafetería","Panadería","Supermercado","Floristería","Boutique","Peluquería","Gimnasio","Hotel","Discoteca","Club de playa","Electrónica","Estudio creativo","Tecnología","Agencia de eventos","Clínica veterinaria","Galería de arte","Librería","Heladería","Taller"]
const PETS=["Perro","Gato","Ave","Pez","Hámster","Conejo"]
const SEASONS=["Primavera","Verano","Otoño","Invierno"]
const DAYS=["Lunes","Martes","Miércoles","Jueves","Viernes","Sábado","Domingo"]
const NAMES=["Lía","Álex","Dani","Ari","Gael","Iris","Bruno","Vera","Leo","Noa","Jan","Elsa","Nil","Alba","Eric","Bella","Sara","Teo","Mara","Adri","Lucas","Isabel","Diego","Daniela","Nico","Blanca","Luna","Julia","Emma","Mar","Joel","Gabriel","Eva","Martín","Laura","Ada","Lara","Amir","Inés","Max"]
const LAST=["Vega","Serra","Vidal","García","Ruiz","Torres","Castro","Costa","Cruz","Bravo","Gómez","Aranda","Campos","Sanz","León","Ortiz","Roca","Santos","Marín","Díaz","Gil","Molina","Soto","Soler","Ríos","Silva","Mur","Martí","Rey","Méndez","Sierra","López","Fort","Ramos","Marco","Luz","Oller","Solís","Guerra","Blanco"]
