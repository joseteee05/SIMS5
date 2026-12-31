# Estado interno de producción

La versión 1.0 está pendiente. Las cantidades siguientes describen lo que contiene el código y delimitan lo que se ha comprobado. Una entrada en el catálogo, una localización o una prueba de lógica no acreditan por sí solas una experiencia jugable completa.

## Fase 1 en curso · La vida

Al empezar en Greenvale, Casa Abril reúne a Inés, su hija Clara y sus nietas Ada y Lara. Leo, la pareja de Clara, vive en Casa Jacaranda. Las hijas combinan rasgos físicos de ambos progenitores. El [árbol familiar](CONTROLES.md#tres-generaciones-en-greenvale) enlaza las dos casas y permite contar historias a los descendientes. Las dos personas se miran, gesticulan según su papel y recuerdan el relato al terminar.

El panel de [crianza](CONTROLES.md#ampliar-la-familia-y-cuidar-a-un-bebé) permite iniciar el embarazo y adoptar. Los nacimientos combinan rasgos de ambos progenitores. Los menores que llegan por adopción tienen rasgos propios. Recién nacidos, bebés y niños de primera infancia comparten un modelo articulado que cambia de tamaño, postura, ropa y actividad. Hasta los seis años se juega desde la perspectiva del cuidador. A partir de esa edad se utiliza el sistema de cuatro modelos base con cambios en las proporciones, la piel, las canas, la postura y el paso.

Entre uno y cinco años se puede [leer antes de dormir](CONTROLES.md#leer-antes-de-dormir). La animación combina una postura en cuclillas, un libro de tres escenas, una posición sentada y otra de descanso. El cuento pasa de una generación a otra. La actividad conserva el nombre de la primera persona que leyó al pequeño y el progreso por días. La siesta utiliza la alfombra de crianza.

En [Primeras palabras](CONTROLES.md#primeras-palabras), el adulto y el pequeño se turnan ante una tarjeta. Se conservan el orden de aprendizaje y la persona que enseñó la primera palabra. Si más tarde el pequeño se la enseña a su hijo, el vínculo de este con quien inició la tradición mejora en ocho puntos si sigue con vida. El relato familiar posterior aporta experiencia en Carisma una sola vez. Las animaciones usan gestos y movimiento de labios sin voz.

En [Legado](CONTROLES.md#testamento-y-despedida) se elige a un conviviente como heredero de la casa. La muerte por vejez interrumpe las actividades, modifica el estado de ánimo de la familia y deja el retrato en el árbol. Hay una despedida en la entrada de la vivienda y una aparición nocturna. La [simulación acelerada](PRUEBAS.md#el-legado-de-inés) ha recorrido las ocho etapas desde el nacimiento de Sol hasta la herencia de Mar. Queda por probar una vida completa sin saltos de tiempo. La sucesión individual se limita a la vivienda del hogar y a su economía compartida.

Las [visitas y los cumpleaños](CONTROLES.md#visitas-y-cumpleaños) reúnen hasta cuatro personas de la misma ciudad. El grupo usa la red de calles, la entrada y el mobiliario de la vivienda. Las reuniones en días distintos refuerzan la afinidad y pueden convertirse en una tradición. Quedan fuera los menores de seis años, los desplazamientos entre ciudades y los grupos que necesitan más plazas.

La [llegada de Sol](CONTROLES.md#la-llegada-de-sol) muestra la espera junto a la cuna y el primer contacto. Un cambio de encuadre enlaza ambos momentos. Faltan el acompañamiento de la familia durante el parto y más decisiones en la adopción. Las cunas usan posiciones predefinidas. Durante la primera infancia, el menor puede [ir a dar un abrazo](CONTROLES.md#el-primer-abrazo) y regresar a la alfombra, por iniciativa de un adulto o por indicación del jugador. Quedan pendientes la exploración libre, la esquiva dinámica entre personas, animaciones propias para cada cuidado y consecuencias específicas de cada etapa.

## Renderizado y dirección artística

Se ha trabajado sobre la escena 3D en tiempo real. Hay materiales con textura de color, mapas de normales y rugosidad, cielo panorámico, sol y sombras dinámicas, iluminación de farolas e interiores, oclusión ambiental y reflejos en espacio de pantalla en calidad alta. Los cristales usan también panoramas de entorno. La costa incorpora pendiente, arena húmeda, espuma, agua en movimiento, acantilados e islas de fondo. Las hojas se mueven con el viento. En los interiores se puede mirar al exterior a través del cristal. La cámara retira el techo y la parte superior de las paredes al subir. Las cortinas y el edredón tienen pliegues modelados. En la ciudad financiera hay edificios de fondo sin acceso y ventanas iluminadas por la noche.

Las fachadas cerradas ocultan la geometría que queda detrás. Los árboles usan dos niveles de detalle adicionales y las flores se agrupan por jardinera. Durante las tormentas de noche se atenúan las sombras de la luna. La [prueba de la calle](PRUEBAS.md#geometría-de-la-calle) cubre los dos modos de renderizado por software.

Quedan por mejorar la variedad arquitectónica, la luz indirecta, los interiores visibles a través del cristal, las superficies transparentes, los reflejos fuera del encuadre y los cambios de distancia de los modelos. La cámara puede atravesar edificios y vegetación. Los personajes requieren más detalle facial, pelo, ropa, expresiones, poses y animaciones de contacto. La calidad visual actual aún está lejos del objetivo de realismo.

## Estaciones y tiempo local

El calendario de cada mundo determina sus frentes de cuatro horas. La intensidad de las precipitaciones varía durante la transición. El cielo cambia por minutos y según la estación. El viento agita la copa de los árboles. La nieve aclara tejados y vegetación en invierno y el asfalto conserva humedad después de la lluvia. Los coches reducen la velocidad y encienden los faros cuando baja la visibilidad.

La previsión se puede consultar desde el reloj y el teléfono. Los desplazamientos a pie bajo lluvia, nieve, calor extremo y granizo afectan al bienestar o a la energía. Los personajes autónomos pueden buscar refugio en lugar de pasear. Falta integrar los cultivos, los pararrayos y el confort térmico de las viviendas.

El espesor de la nieve condiciona el tráfico, las hojas y la cobertura del pavimento, la hierba y los tejados inclinados. Los residentes sin conjuntos propios de las cuatro ciudades frías llevan chaqueta, botas y bufanda en invierno. El personaje activo conserva el control del vestuario. Faltan pisadas, acumulación volumétrica y la regulación del calor en interiores.

## Desplazamientos en taxi

El taxi espera junto a la acera, sigue los carriles de la ciudad y deja al viajero cerca de la puerta. La lluvia y la nieve pueden alargar el viaje. La tarifa se calcula por distancia y se cobra al subir. Hay una reserva activa por ciudad. El coche aparece en la recogida y se retira al terminar. Faltan el conductor visible, las animaciones de entrada y salida y la coordinación del tráfico para prevenir colisiones.

## Vida dentro de la vivienda

Los clics en el suelo permiten caminar por las habitaciones. Las rutas evitan obstáculos fijos. Diez tipos de mueble tienen plazas y posturas de uso. El sofá dispone de tres plazas y la cama de dos. Al compartir sofá los ocupantes pueden mirarse. El estudio en el portátil concede experiencia y, si hay matrícula, un crédito.

El personaje interpola la entrada y la salida de los asientos y de la cama, incluso si se cancela la acción. Al girar y apoyar los pies todavía puede deslizarse. El edredón usa cuatro formas prediseñadas y puede atravesar prendas según la talla. Faltan rutas de salida continuas, esquiva entre personas, interacción detallada con objetos pequeños y poses específicas por edad. La prueba de mesa todavía comparte la lógica general de comida.

## Mundos y contenidos

| Área | Implementación interna | Pendiente para la versión definitiva |
| --- | --- | --- |
| Geografía | Greenvale, Sunset Shores, Metropolis Bay, Westbridge, Pinewood y Golden Islands. Cada ciudad agrupa 20 solares en 5 barrios | Las 6 ciudades comparten la cuadrícula base. Faltan 30 barrios con diseño propio, más variedad de edificios y actividades específicas |
| Habitantes | 100 hogares y 300 residentes en total, incluido el personaje activo. En Greenvale una rama de tres generaciones tiene vínculos y recuerdos propios | Familias escritas individualmente, domicilios independientes, diversidad física y trayectorias personales completas |
| Personajes | Cuatro modelos articulados, edición directa de cinco rasgos faciales, pestañas, pecas, iris, diez peinados, doce conjuntos distribuidos entre dos tipos de cuerpo, seis acabados de calzado y memoria de once ocasiones por persona | Editor corporal y facial avanzado, modelos propios por etapa y catálogo de 500 prendas y accesorios |
| Construcción | 48 entradas con descripción, precio, búsqueda, filtros, giro, previsualización, anclaje, deshacer y rehacer | 1.000 objetos, herramientas de parcela, plantas, tejados, validación completa de colisiones, circulación interior y adaptación del mobiliario |
| Trabajo y estudio | 30 profesiones con turnos y pagos, 23 habilidades y 13 titulaciones con créditos | Profesiones activas, centros especializados, clases, ramas, minijuegos y progresión diferenciada |
| Comercio | 20 tipos con lógica común de inventario, plantilla, demanda, precio y horario | Locales y servicios gestionables con flujos específicos por tipo, personal individualizado y clientes presenciales |
| Animales | 6 especies con modelos animados, adopción, alimentación, necesidades, entrenamiento, vínculo individual, paseos, consulta veterinaria y crías | Navegación independiente con obstáculos, más especies, interacción física y visita al veterinario en un edificio propio |
| Transporte | Dos modelos propios, circulación ambiental y trayectos de pago en taxi con guardado en ruta | 50 modelos distintos, tráfico simulado, transporte público, propiedad y conducción |
| Móvil | Doce accesos, mensajes diferidos, publicaciones y reacciones, consultas y traspasos de ahorro | Transporte, reservas, compras completas y servicios por dispositivo |
| Cocina | 150 recetas en 10 categorías con ingredientes, niveles, costes, tiempo, calidad, despensa y raciones con caducidad | Utensilios y platos modelados por receta, elaboración por etapas y comidas familiares |
| Audio | Tres instrumentales propios, clic, fundidos, temas por escena, biblioteca local, selector de pistas y altavoces | 60 pistas, repertorio para las diez emisoras temáticas, sonido posicional, voces, ambientes y efectos sincronizados |
| Idiomas | Juego en español. El instalador ofrece siete idiomas para sus páginas estándar | Localización completa del juego, los textos propios del instalador y los manuales |
| Extensiones | El código y los recursos están organizados en módulos | Formato de contenido personalizado, carpeta Mods, gestor, validación y documentación externa |

## Simulación

El reloj avanza por minutos. Cada residente tiene ocho necesidades, cola de tareas, estado de ánimo, habilidades y relaciones. Existen decisiones autónomas, recuerdos, interacciones sociales, pareja, matrimonio y divorcio. El calendario incluye cumpleaños, jubilación, estaciones, clima y eventos. Las vacaciones permiten desplazarse entre ciudades y volver al origen. Hay gastos del hogar, ingresos y alquileres.

Queda por conectar el ciclo vital con las decisiones de los demás hogares. Los eventos, la noche, el turismo, la escolarización, los dispositivos, el mercado inmobiliario y los servicios urbanos siguen siendo parciales. Varias acciones se resuelven mediante tiempo y cambios de estado sin la animación específica. La ruta exterior no contempla todas las colisiones con muebles o vehículos.

## Condiciones para publicar

El proceso de exportación genera un paquete de pruebas local. Se ha probado la instalación silenciosa en Windows Server 2025. Faltan sesiones interactivas en Windows, una matriz de hardware con Direct3D 12 y Vulkan, comprobaciones de accesibilidad y localización, sesiones prolongadas de estabilidad, mediciones de memoria y tiempo por fotograma y pruebas de actualización del instalador. También falta validar las dependencias de ejecución, los requisitos del equipo, el nombre comercial y las licencias para distribución. Los resultados internos no autorizan la publicación de una versión incompleta.
