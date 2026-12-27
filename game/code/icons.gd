extends RefCounted

# Pictogramas dibujados en una retícula de 24 unidades. Se rasterizan una vez.
const PATHS={
	"Lluvia":"M6 14a4 4 0 0 1 0-8 6.5 6.5 0 0 1 12 1 3.5 3.5 0 1 1 0 7H6Zm1 3-2 4m8-4-2 4m8-4-2 4",
	"Tormenta":"M6 15a4 4 0 1 1 0-8 6.5 6.5 0 0 1 12 1 3.5 3.5 0 1 1 0 7M13 10l-5 7h5l-2 5 6-8h-5z",
	"Niebla":"M5 5h14M2 10h13m3 0h4M4 15h4m3 0h10M6 20h12",
	"Nieve":"M12 2v20M3 7l18 10M3 17 21 7M9 4l3 3 3-3M9 20l3-3 3 3M3 11l4-2-1-4m12 0-1 4 4 2M3 13l4 2-1 4m12 0-1-4 4-2",
	"Granizo":"M6 14a4 4 0 0 1 0-8 6.5 6.5 0 0 1 12 1 3.5 3.5 0 1 1 0 7H6Zm0 4h.3m5 3h.3m5-3h.3",
	"Calor":"M7 15V5a3 3 0 0 1 6 0v10a4 4 0 1 1-6 0ZM10 18v-8m6-4h5m-5 4h3m-3 4h5",
	"Viento":"M3 8h9a3 3 0 1 0-3-3M2 12h17a3 3 0 1 0-3-3M5 16h10a3 3 0 1 1-3 3",
	"Amanecer":"M2 17h20M6 21h12M6 16a6 6 0 0 1 12 0M12 8V2m-3 3 3-3 3 3M4 8l2 2m14-2-2 2",
	"Ocaso":"M2 17h20M6 21h12M6 16a6 6 0 0 1 12 0M12 2v6m-3-3 3 3 3-3M4 8l2 2m14-2-2 2",
	"Radio":"M3 7l16-5M4 7h16q2 0 2 2v10q0 2-2 2H4q-2 0-2-2V9q0-2 2-2ZM15 11h4m-4 4h3M8 11a3 3 0 1 1 0 6 3 3 0 1 1 0-6",
	"Música":"M9 17V5l12-3v12M9 9l12-3M9 17a3.5 3 0 1 1-7 0 3.5 3 0 1 1 7 0m12-3a3.5 3 0 1 1-7 0 3.5 3 0 1 1 7 0",
	"Siguiente":"M5 4l12 8-12 8zM19 4v16",
	"Encender":"M12 2v10M6 5a9 9 0 1 0 12 0",
	"Carpeta":"M2 7V5q0-1 1-1h6l3 3h8q2 0 2 2v9q0 2-2 2H4q-2 0-2-2V7zm0 3h20",
	"Actualizar":"M21 5v6h-6M3 19v-6h6M4 8a9 9 0 0 1 17 3M3 13a9 9 0 0 0 17 3",
	"Hambre":"M3 3v6q0 3 4 3t4-3V3M7 3v18M19 21V3c-3 2-4 5-4 11h4",
	"Energía":"M14 2 4 14h7l-1 8 10-13h-7z",
	"Higiene":"M21 11V5Q21 1 17 2L15 4M15 5q-5-3-8 2l9 4q2-4-1-6M6 11l-1 2m5 0-1 2m5 0-1 2M4 16l-1 2m5 0-1 2m5 0-1 2",
	"Vejiga":"M12 2C10 7 5 10 5 15a7 7 0 0 0 14 0c0-5-5-8-7-13zM9 15q0 2 2 3",
	"Diversión":"M8 6q4 1 8 0c4-1 5 3 6 10 0 5-4 3-6-1H8c-2 4-6 6-6 1C3 9 4 5 8 6ZM6 11h4m-2-2v4m7-1h.1m2.8-2.5h.1",
	"Vida social":"M11 8a4 4 0 1 1-8 0 4 4 0 1 1 8 0ZM1 20q0-6 6-6t6 6zM15 5a3.5 3.5 0 1 1 0 7m1 2q6 0 6 6h-5",
	"Comodidad":"M5 11V7q0-4 4-4h6q4 0 4 4v4M2 12q2-3 4 0v3h12v-3q2-3 4 0v6H2zM5 18v3m14-3v3",
	"Bienestar":"M12 20Q1 19 2 9q10 1 10 11 0-10 10-11 1 10-10 11M8 10l4-7 4 7",
	"Mapa":"M2 7l5-3 10 3 5-3v14l-5 3-10-3-5 3zM7 5v13m10-11v13",
	"Construir":"M2 19 12 9l3 3L5 22zM7 5q7-5 11 0l-1 2 2 2 2-1 2 3-4 4-3-2 1-2-4-4z",
	"Menú":"M3 6h18M3 12h18M3 18h18",
	"Hogar":"M2 11 12 3l10 8M5 10v11h5v-6h4v6h5V10",
	"Teléfono":"M7 2h10q2 0 2 2v16q0 2-2 2H7q-2 0-2-2V4q0-2 2-2ZM10 5h4m-3 14h2",
	"Ajustes":"M9 3l1-1h4l1 3 2 1 3-1 2 4-2 2v2l2 2-2 4-3-1-2 1-1 3h-4l-1-3-2-1-3 1-2-4 2-2v-2L2 9l2-4 3 1 2-1zM16 12a4 4 0 1 1-8 0 4 4 0 1 1 8 0Z",
	"Agenda":"M3 5h18v16H3zM3 10h18M8 3v4m8-4v4M8 14h.2m4 0h.2m4 0h.2M8 17.5h.2m4 0h.2",
	"Banco":"M2 5h20v14H2zM2 9h20M6 15h4",
	"Profesión":"M3 6h18v14H3zM8 6V3h8v3M3 11q9 4 18 0M12 12v3",
	"Viajes":"M2 10 22 2l-8 20-3-9zM11 13 22 2",
	"Cámara":"M3 7h4l2-3h6l2 3h4q1 0 1 2v10H2V9q0-2 1-2M16 12.5a4 4 0 1 1-8 0 4 4 0 1 1 8 0Z",
	"Mensajes":"M4 4h16q2 0 2 2v10q0 2-2 2H10l-6 4v-4q-2 0-2-2V6q0-2 2-2ZM7 11h.1M12 11h.1M17 11h.1",
	"Negocios":"M2 10l3-7h14l3 7q-2 4-5 1-2 3-5 0-3 3-5 0-3 3-5-1ZM5 13v8h14v-8M9 21v-6h6v6",
	"Universidad":"M1 9 12 4l11 5-11 5zM5 11v6q7 6 14 0v-6M22 9v8",
	"Personaje":"M16 7a4 4 0 1 1-8 0 4 4 0 1 1 8 0ZM4 21q0-7 8-7t8 7z",
	"Diario":"M12 6Q7 3 2 4v15q5-1 10 2 5-3 10-2V4q-5-1-10 2v15",
	"Habilidades":"M4 21v-7h3v7zm7 0V9h3v12zm7 0V3h3v18z",
	"Guardar":"M3 3h14l4 4v14H3zM8 3v6h8V3M8 21v-7h8v7",
	"Cargar":"M3 19V5h7l2 3h9v3M2 20l3-9h18l-3 9z",
	"Continuar":"M22 12a10 10 0 1 1-20 0 10 10 0 1 1 20 0ZM10 8l6 4-6 4z",
	"Salir":"M12 3H4v18h8m-2-9h12m-5-5 5 5-5 5",
	"Sol":"M17 12a5 5 0 1 1-10 0 5 5 0 1 1 10 0ZM12 1v2m0 18v2M1 12h2m18 0h2M4 4l2 2m12 12 2 2M4 20l2-2M18 6l2-2",
	"Luna":"M19 17A10 10 0 0 1 8 3a10 10 0 1 0 11 14Z",
	"Nubes":"M6 17a4 4 0 0 1 0-8 6.5 6.5 0 0 1 13 1 3.5 3.5 0 0 1 0 7z",
	"Cerrar":"M5 5l14 14M5 19 19 5",
	"Atrás":"M19 12H4M11 5l-7 7 7 7",
	"Pausa":"M8 5v14m8-14v14",
	"Acciones":"M6 4l14 8-14 8z",
	"Ánimo":"M22 12a10 10 0 1 1-20 0 10 10 0 1 1 20 0ZM8 10h.2m7.6 0h.2M8 14q4 6 8 0",
	"Mascotas":"M6 17q6-13 12 0c2 6-2 3-6 3s-8 3-6-3M4 10v1m5-7v2m6-2v2m5 4v1",
	"Ropa":"M2 7l6-4q4 5 8 0l6 4-3 5-2-1v10H7V11l-2 1z",
	"Rasgos":"M12 21 3 12C-2 4 8 1 12 8c4-7 14-4 9 4z",
	"Redes":"M16 8 8 12l8 5M8 12a3 3 0 1 1-6 0 3 3 0 1 1 6 0ZM22 6a3 3 0 1 1-6 0 3 3 0 1 1 6 0ZM22 18a3 3 0 1 1-6 0 3 3 0 1 1 6 0Z",
}
const ALIAS={"Armario":"Ropa","Foto":"Cámara","Contacto":"Personaje","Chat":"Mensajes","Contactos":"Vida social","Créditos":"Vida social","Mundos":"Mapa","Portada":"Hogar","Trabajo":"Profesión","Comprar":"Construir","Calendario":"Agenda","Opciones":"Ajustes","Otros hogares":"Vida social"}
static var cache={}
static func get_icon(label):
	var key=ALIAS.get(label,label)
	if not PATHS.has(key): return null
	if not cache.has(key):
		var source='<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 24 24"><path stroke="white" fill="none" stroke-width="1.85" stroke-linecap="round" stroke-linejoin="round" d="'+PATHS[key]+'"/></svg>'
		var pixels=Image.new()
		if pixels.load_svg_from_string(source)!=OK: return null
		pixels.generate_mipmaps()
		cache[key]=ImageTexture.create_from_image(pixels)
	return cache[key]
