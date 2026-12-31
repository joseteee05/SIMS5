# Seguimiento de requisitos de la versión 1.0

Cada fila resume un apartado del encargo. El criterio pendiente es una condición necesaria para cerrar ese apartado. El cumplimiento de los mínimos numéricos también requiere que cada contenido sea distinto, funcional y probado. Las variantes de color y las repeticiones de una misma malla quedan fuera de ese recuento.

## Avance estimado

**Alrededor del 21 % hacia la versión 1.0.** La revisión de los 43 apartados suma 920 puntos de 4.300 posibles (21,4 %). Ningún apartado ha superado todavía todas sus condiciones de cierre.

La fase 1 sigue abierta. El apartado 7 recibe 50 puntos por embarazo, nacimiento, adopción, crianza, crecimiento, jubilación y sucesión. La [prueba acelerada de cuatro generaciones](PRUEBAS.md#el-legado-de-inés) comprueba las ocho etapas y la transmisión de Casa Abril. Se han simulado [87 días consecutivos desde el embarazo hasta el tercer cumpleaños](PRUEBAS.md#hasta-el-tercer-cumpleaños). Faltan actividades propias de cada etapa y una vida completa sin saltos. Los [ajustes por trimestre y el crecimiento de un modelo](PRUEBAS.md#crianza-en-greenvale) quedan fuera del recuento de prendas y personajes adicionales.

El apartado 11 tiene 50 puntos por la prueba conjunta de dos hogares, tres generaciones, parentesco, invitaciones, cumpleaños y afinidad persistente. La [prueba de visitas](PRUEBAS.md#visitas-y-cumpleaños) conserva el grupo al guardar y volver a cargar la partida.

El [primer abrazo](PRUEBAS.md#el-primer-abrazo) permite comprobar el movimiento fuera de la alfombra y la relación entre el aprendizaje y los paseos. Las cinco tallas probadas corresponden a un único modelo infantil. La [comprobación de los rasgos familiares](PRUEBAS.md#el-rostro-a-lo-largo-de-cuatro-generaciones) sigue a Sol a través del cambio de modelo a los seis años y hasta la sucesión de Casa Abril. Las [pruebas del rostro y del instalador](PRUEBAS.md#instalador-05a8674) incluyen siete edades y la descarga de la compilación de Windows. La [lectura compartida y la siesta](PRUEBAS.md#lectura-y-descanso) amplían la primera infancia del apartado 7. La tradición familiar se conserva de una generación a otra. Los apartados 7 y 11 siguen en el mismo nivel de desarrollo. Ni el libro ni la tarta están a la venta en el catálogo. Las animaciones, el peinado, la manta y la corrección de la falda tampoco añaden prendas, muebles o personajes al inventario.

La [prueba de las primeras palabras](PRUEBAS.md#primeras-palabras) comprueba una actividad de crianza del apartado 7 y su efecto posterior en tres generaciones del apartado 11. Las cinco ilustraciones corresponden a una misma actividad y se usan también en la interfaz. La puntuación y el catálogo se mantienen sin cambios.

La [prueba de la llegada de Sol](PRUEBAS.md#la-llegada-de-sol) cubre el regreso a casa, la espera, la primera bienvenida y el descanso del recién nacido. La adopción comparte la misma bienvenida. El apartado 7 sigue en 50 puntos. La manta y la placa con el nombre son parte de la escena y quedan fuera del catálogo.

Cada apartado pesa lo mismo. La puntuación refleja una valoración del alcance funcional. Las horas restantes y el nivel de realismo visual pueden evolucionar a otro ritmo. La tabla de inventario recoge por separado las cantidades observables en el juego. Desde la raíz del proyecto, `python3 tools/comprobar_avance.py` verifica la numeración, las puntuaciones permitidas, el reparto de apartados y la suma.

| Puntos | Criterio de revisión | Apartados |
| ---: | --- | ---: |
| 0 | Falta una implementación específica o la entrega solicitada | 3 |
| 10 | Existen componentes iniciales, datos o un recorrido muy limitado | 17 |
| 25 | Funciona un recorrido principal y faltan sistemas o actividades importantes | 16 |
| 50 | Funcionan varias partes principales y se han probado en conjunto | 7 |
| 75 | Alcance y cantidades cubiertos, pendiente la validación final | 0 |
| 100 | Todos los requisitos del apartado verificados en la versión de destino | 0 |

## Revisión por apartado

| N.º | Puntos | Apartado | Evidencia actual | Para cerrar el apartado |
| --- | ---: | --- | --- | --- |
| 1 | 25 | Objetivo | Proyecto nativo 3D y exportación para Windows x64 | Una partida completa con los sistemas integrados y probados |
| 2 | 10 | Condiciones | Sin tienda ni conexión obligatoria durante el juego | Verificar todo el contenido de lanzamiento y que cada control sea funcional |
| 3 | 25 | Motor | Forward+, materiales con normales, sombras, cristales, reflejos de la calle en charcos, cielo por capas, nubes en movimiento, ciclo solar, vegetación, agua y fotografía | Iluminación global, mayor naturalidad facial, verificación de niebla volumétrica en GPU y validación de resoluciones en GPU |
| 4 | 25 | Mundo abierto | Rutas peatonales, simulación común y recorridos interiores por clic con obstáculos fijos | Transporte, acceso continuo y esquiva entre peatones |
| 5 | 10 | Seis mundos | 6 escenas generadas con 30 agrupaciones y 120 solares | Trazado, servicios y equipamientos distintivos de cada barrio |
| 6 | 25 | Personajes | Cinco rasgos faciales, cuatro expresiones, altura, complexión, pecas, ocho iris, diez peinados, tres marchas, armario por ocasión y mezcla de rasgos de los progenitores en los nacimientos | Modelado corporal por zonas, preferencias, voces y combinación por prenda |
| 7 | 50 | Etapas | Embarazo por trimestres, regreso a casa, nacimiento, adopción, primera bienvenida en brazos, cuna, primeros pasos y palabras, paseos y abrazos, lectura compartida, siesta, crecimiento, cumpleaños, jubilación, envejecimiento opcional, muerte por vejez, funeral y sucesión | Ampliar la escena de parto, las necesidades, actividades, animaciones y responsabilidades de cada edad y validar el ciclo completo en juego continuo |
| 8 | 25 | Inteligencia artificial | Autonomía, necesidades, horarios y cola | Planificación a largo plazo, decisiones por personalidad y consecuencias |
| 9 | 50 | Necesidades | 8 indicadores y acciones de recuperación probadas | Probar las respuestas por edad, situación y dificultad en sesiones largas |
| 10 | 10 | Personalidad y recuerdos | Rasgos, estados de ánimo y diario | Aspiraciones, temores, memoria de eventos y efectos sobre las decisiones |
| 11 | 50 | Relaciones y familias | Hogares, llamadas, pareja, matrimonio, divorcio, árbol con nacimientos y adopciones, parentesco tras el fallecimiento, relatos, duelo, visitas, cumpleaños y tradiciones | Mejores amigos, enemistades, celos, reconciliaciones, convivencia con cambios de hogar y encuentros entre ciudades |
| 12 | 10 | Construcción | Cuadrícula, ajuste fino, rotación, previsualización, ocupación básica, deshacer y rehacer | Parcelas, plantas, estancias, escaleras, tejados, terreno, planos y validación de tránsito |
| 13 | 10 | Compra y decoración | 48 entradas con descripciones, precios, búsqueda y filtros. Diez con poses y reserva de plazas | Catálogo de 1.000 objetos con acabados, categorías, funciones y animaciones |
| 14 | 25 | Negocios | 20 tipos comparten una simulación de caja, stock, plantilla y demanda | Actividad y atención al cliente diferenciadas por negocio |
| 15 | 10 | Vida nocturna | Salas, baile e instrumental propio | Programación, espectáculos, aforos y actividades diferenciadas |
| 16 | 10 | Educación | Escolarización básica, 13 titulaciones, estudio en casa y créditos | Clases, campus, exámenes, becas y vida estudiantil |
| 17 | 10 | Vacaciones | Viaje individual y de grupo con gastos y regreso | Alojamientos, excursiones y gestión de propiedades vacacionales |
| 18 | 10 | Profesiones | 30 turnos configurados y cálculo de salarios y ascensos | Jornadas activas, entrevistas, vacaciones y objetivos específicos |
| 19 | 10 | Habilidades | 23 habilidades con niveles hasta 10 | Recompensas e interacciones por nivel en cada actividad |
| 20 | 25 | Mascotas | 6 especies con modelos, cuidados y vínculos individuales | Navegación autónoma, clínica visitable, interacciones y animaciones específicas de cada truco |
| 21 | 25 | Estaciones | Cuatro estaciones, nueve estados de tiempo regionales, previsión de cinco días, lluvia, nieve con espesor variable, granizo, vegetación, tráfico, refugio y desgaste por exposición | Cultivos, huellas persistentes, tormenta eléctrica, gestión del calor en interiores y reacciones individuales |
| 22 | 10 | Calendario | Agenda, paso de días y eventos | Celebraciones con reglas y contenido específico |
| 23 | 25 | Transporte | Berlina Brisa, taxi Estela, reservas y trayectos de pago en las seis ciudades | 50 modelos, propiedad, conducción, transporte público, tráfico y rutas entre ciudades |
| 24 | 25 | Dispositivos | Móvil, llamadas, mensajes con respuesta, red local ficticia, cámara, banca y ordenador para estudiar | Transporte, reservas y dispositivos interactivos con más servicios |
| 25 | 10 | Música | Tres instrumentales cortos propios, cinco contextos, rotación y fundido entre dos reproductores | 60 composiciones distintas con mezcla, duración y distribución adecuadas |
| 26 | 25 | Radio | Brisa con tres temas, biblioteca personal, selector, volumen y altavoces con acciones de escuchar y bailar. Diez emisoras configurables | Dotar de repertorio a cada emisora, audio espacial por aparato, vehículos y locales |
| 27 | 10 | Sonido y voces | Clic de interfaz, volumen y reproducción de audio comprobada con salida simulada | Voces y efectos ambientales, espaciales y de interacción |
| 28 | 25 | Economía | Saldos, transferencias de ahorro, facturas, trabajo, inventario comercial y rentas | Mercado inmobiliario, inventario doméstico y finanzas completas |
| 29 | 10 | Eventos | Planificación con lugar, anfitrión y recuerdo | Asistencia real, objetivos y evaluación de celebraciones |
| 30 | 25 | Interfaz | Barra de necesidades, ficha con retrato 3D, paneles de gestión, cámara, mapa y ajustes | Navegación, accesibilidad, traducciones y pruebas de todos los flujos |
| 31 | 50 | Tiempo | Reloj común, pausa y tres velocidades | Verificar horarios y calendario anual durante simulaciones prolongadas |
| 32 | 25 | Menú | Portada 3D con cámara animada, selector de seis escenarios y guardados | Probar las transiciones y completar la gestión de mundos y contenido personalizado |
| 33 | 50 | Identidad visual | Símbolo, PNG e ICO multirresolución | Aplicación uniforme en ejecutable, arranque, barra de tareas y portada |
| 34 | 0 | Carga | Cambio de ciudad y apertura de partidas | Progreso real, transiciones, ilustraciones y música por mundo |
| 35 | 50 | Guardado | Validación, migración, ranuras, autoguardado y respaldo | Persistencia de cada sistema añadido y pruebas de actualización e interrupción |
| 36 | 10 | Idiomas | Juego en español e instalador con siete idiomas para páginas estándar | Catálogo completo de cadenas y control de calidad en siete idiomas |
| 37 | 10 | Contenido | Recuento detallado en [Estado](ESTADO.md) | Cubrir todos los mínimos, incluidas 100 familias diseñadas, 300 NPC, 500 prendas y animaciones de cocina |
| 38 | 0 | Mods | Recursos y lógica separados por módulos | Carga, compatibilidad, gestor y guía para autores |
| 39 | 25 | Arquitectura | Separación de escena, simulación, catálogo, guardado, cámara y navegación | Interfaces estables y cobertura de cada módulo |
| 40 | 10 | Rendimiento | Instancias, oclusión, niveles de detalle, tres perfiles y [geometría de la calle](PRUEBAS.md#geometría-de-la-calle) | Medir memoria, fluidez, streaming y espacio en equipos objetivo |
| 41 | 50 | Instalador | NSIS por usuario, escritorio, menú Inicio con tres modos gráficos y desinstalación | Verificar dependencias, actualizaciones, idiomas y espacio en Windows real |
| 42 | 25 | Control de calidad | Pruebas automáticas en Linux, Wine y Windows Server 2025 sin ventana | Sesiones completas, regresiones, rendimiento y estabilidad en Windows |
| 43 | 0 | Entrega | Código, recursos, documentación y capturas de desarrollo | Entregar solo la versión definitiva comprobada con instalador descargable |

## Auditoría del contenido inicial

El comando `godot --headless --path game --script ../tests/content.gd` examina las definiciones y una partida nueva. La prueba cubre nombres de entradas, distribución de hogares, residentes y duración de cada pista. Además, `tests/furniture.gd` comprueba la asignación de recursos a los artículos importados. Los recuentos se mantienen separados de la aceptación funcional, que exige revisar diferencias reales de geometría, actividades, reglas y experiencia de juego.

| Contenido del apartado 37 | Mínimo solicitado | Medición actual |
| --- | --- | --- |
| Mundos | 6 | 6 escenarios con geometría y reglas comunes |
| Barrios | 30 | 30 divisiones con nombre, aún con trazados repetidos |
| Solares | 120 a 240 | 120 ubicaciones de la escena, incluidas las viviendas compartidas |
| Familias prediseñadas | 100 | 100 hogares comparten 28 direcciones. Al comenzar en Greenvale hay una rama familiar escrita a mano entre dos hogares. Faltan los domicilios y las historias individuales |
| Personajes no activos | 300 | 299 residentes al margen del personaje activo |
| Mobiliario y decoración | 1.000 | 48 entradas del catálogo pendientes de aceptación individual |
| Prendas y accesorios | 500 | 12 conjuntos completos, 3 modelos de calzado y 1 bufanda. La chaqueta compartida cuenta una sola vez. Los seis acabados de calzado no cuentan como modelos adicionales. Falta separar cada prenda |
| Profesiones | 30 | 30 definiciones con turnos. Faltan las actividades específicas |
| Tipos de negocio | 20 | 20 definiciones que comparten lógica |
| Habilidades | 23 | 23 progresiones de nivel |
| Recetas | 150 | 150 nombres únicos, 10 categorías, niveles, ingredientes, costes, tiempo, calidad y raciones. Las animaciones son compartidas |
| Vehículos | 50 | 2 modelos distintos, la berlina Brisa y el taxi Estela |
| Pistas musicales | 60 | 3 piezas cortas. Ventanas dura 21,57 s, Planos dura 18,64 s y Azotea dura 15,48 s |
| Emisoras | 10 | Brisa reproduce los tres temas. Las diez emisoras temáticas configuradas aún no tienen repertorio y no se contabilizan |
| Mascotas | Varias especies | 6 especies con modelos animados y simulación parcial. Peces y hámsteres se ven en la vivienda |
| Animaciones e interacciones | Cientos | Falta el inventario de secuencias diferenciadas y verificadas. Los controles faciales se miden por separado |
