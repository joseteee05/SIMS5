# Notas técnicas de desarrollo

## Entorno

El proyecto se construye con Godot 4.7.2 estable y sus plantillas oficiales de exportación para Windows x86-64. El empaquetado usa NSIS 3.11 con soporte para `Target amd64-unicode`. Los scripts de automatización utilizan Bash desde Linux. La batería de pruebas requiere `timeout` y `mktemp`.

En Windows se solicita Direct3D 12 a través de Forward+. Si el dispositivo o controlador lo rechaza, Godot intenta inicializar Vulkan. El menú Inicio ofrece también un acceso que fuerza Vulkan. La calidad depende de la geometría, los materiales, las texturas, la iluminación y las animaciones. La API gráfica determina cómo se ejecutan esas operaciones en la tarjeta.

## Organización

| Módulo en `game/code/` | Responsabilidad |
| --- | --- |
| `main.gd` | Escena principal, cámara, paso del reloj, entrada, meteorología, audio y pruebas de integración |
| `atlas.gd`, `city.gd` | Definición de barrios y solares, generación y visualización de la ciudad activa |
| `studio.gd`, `interior.gd` | Lotes de instancias de geometría, materiales y modelos. Sustitución temporal de fachadas por interiores y catálogo |
| `streets.gd` | Rutas A* sobre celdas de medio metro con obstáculos y pesos según la vía |
| `catalog.gd`, `placement.gd`, `preview.gd` | Identificadores estables de objetos, filtros, proyección desde la cámara, apoyo, límites y previsualización |
| `apartment.gd`, `textiles.gd` | Cerramientos, ventanas, mobiliario y mallas textiles |
| `actor.gd`, `portrait.gd`, `avatar.gd`, `dresser.gd` | Esqueletos, materiales, expresiones, edición sobre una copia de trabajo y retrato en un visor 3D independiente |
| `mobile.gd` | Mensajería diferida por el reloj de simulación, publicaciones y traspasos familiares |
| `cover.gd`, `hills.gd` | Portada con escenas de los seis mundos y generación del terreno de fondo |
| `design.gd`, `icons.gd`, `composition.gd` | Estilos, pictogramas propios y guías de fotografía |
| `data.gd`, `life.gd` | Tablas de actividad, reloj por minutos, hogares, decisiones y transacciones |
| `interface.gd` | Barras de estado, menús y acciones |
| `archive.gd` | Formato de partida versionado con comprobación SHA-256, archivo temporal y respaldo |

Los dos sombreadores de la costa comparten `game/art/coast.gdshaderinc` para coordinar la pendiente con el movimiento del agua. Las fachadas de oficinas combinan un panorama urbano con variación por ventana y encendido según la hora. Los cristales residenciales utilizan un panorama de parque. Las capas de fondo de la ciudad financiera son decorativas.

El árbol incluye los modelos ya exportados. Los scripts de autoría son opcionales para compilar. `tools/vehicle.py` genera la berlina en Blender. `tools/dress.py` requiere los datos de MPFB y MakeHuman extraídos por separado. `tools/score.py` sintetiza las piezas de música. `tools/credits.py` utiliza los metadatos de modelos, panoramas y texturas de Poly Haven. Las fuentes y sus licencias se documentan en [Créditos](CREDITOS.md).

## Compilación interna

Ejecutar desde la raíz del repositorio con las herramientas instaladas.

```bash
bash tools/test.sh
bash tools/build.sh
```

El segundo script importa recursos, exporta el perfil `Windows Desktop` y genera el paquete mediante `installer/interno.nsi`. En el directorio local `build/` deben estar juntos `SIMS5.exe` y `SIMS5.pck`. El instalador local `SIMS5_Setup.exe` incorpora ambos, el icono y las licencias. La instalación se realiza por usuario y el desinstalador omite la carpeta de partidas. Las compilaciones locales quedan fuera de Git.

## Comprobaciones automáticas

`tools/test.sh` aísla los datos de usuario en una carpeta temporal, muestra su ruta, limita el tiempo de cada prueba y revisa los mensajes del motor. El script de simulación sobrescribe intencionadamente la ranura 999 dentro del directorio aislado para validar la recuperación.

| Prueba | Alcance |
| --- | --- |
| `tests/life.gd` | 2.280 rutas entre pares ordenados de solares distintos en las seis ciudades y dos trayectos a la playa. Conversación, estudios, actividad empresarial, vacaciones de grupo y recuperación de un archivo truncado |
| `tests/systems.gd` | Horarios, pagos y doble turno en 30 profesiones, operaciones de 20 negocios, 13 titulaciones y 23 habilidades. Pareja, matrimonio, divorcio, necesidades, adopción, alimentación y saldo insuficiente para las 6 especies |
| `tests/content.gd` | Inventario de definiciones, habitantes, direcciones y duración de la música |
| `tests/wardrobe.gd` | Mallas, esqueletos, persistencia de los conjuntos y calzado |
| `tests/music.gd` | Prefijos, deduplicación, archivos dañados, mezcla, cambios de contexto y fin de pista |
| `tools/test-music-pack.sh` | Exportación aislada al perfil de Windows. Comprueba los dos temas empaquetados y la exclusión del perfil personal |
| `tests/faces.gd` | Nueve controles de forma en los cuatro modelos, córnea transparente, iris, parpadeo y conversación |
| `tests/mobile.gd` | Transferencias y límites, respuesta pendiente al recargar la partida, relaciones y reacciones a publicaciones |
| `tests/furniture.gd` | Instanciación del catálogo completo, filtrado, anclajes, límites y solapamientos |
| `-- --audio-check` | Verificación de reproducción y avance de las tres pistas, clic y liberación de audio con salida simulada |
| `-- --qa` | Construcción de las seis escenas, visita programática a 120 solares, apertura de paneles, confirmación y cancelación del editor, restauración de cámara, colocación de una jardinera, comprobación del cobro, reembolso y repetición |

Una parte de las pruebas llama directamente al método que termina la actividad. Permite comprobar los cambios de estado y el presupuesto sin esperar una jornada completa. El recorrido de una interfaz por un jugador y la validación visual requieren pruebas adicionales.

Para repetir las capturas con una pantalla gráfica disponible se puede ejecutar lo siguiente.

```bash
mkdir -p build/capturas
BRISA_CAPTURE="$PWD/build/capturas" godot --path game --audio-driver Dummy -- --tour
```

La opción `--ui` recorre la interfaz, el editor, la cámara y dos ciudades de portada. La opción `--faces` toma dos vistas de los rasgos del personaje y otras dos en la calle. La opción `--shot` añade el barrio, la vivienda, el catálogo y el editor. Estos modos de prueba fijan el encuadre y el reloj y capturan el búfer de imagen del juego con su interfaz. Las fotos manuales con F12 ocultan la interfaz.


Para repetir las comprobaciones del instalador en Linux, usar `bash tools/check-wine.sh --home` tras compilar. Se requiere una pantalla gráfica, Wine de 64 bits, un prefijo de pruebas independiente ya inicializado en `WINEPREFIX` y un controlador Vulkan. Se instala y desinstala el paquete de prueba, se comparan los archivos instalados y se comprueba la conservación de un marcador en partidas. El directorio con los registros y PNG se imprime al arrancar. La opción de juego `-- --home` fija seis encuadres interiores para la revisión gráfica.


El mismo script de Wine admite `--ui` o `--faces` para cambiar la serie de capturas. Cada prueba tiene por defecto un límite de 245 segundos, configurable con `BRISA_CHECK_TIMEOUT`. En equipos sin aceleración, la compilación inicial de sombreadores y la captura de varios encuadres pueden tardar minutos.

## Modelos y expresiones

Los datos de referencia de MPFB del generador corresponden a la revisión [30c159e](https://github.com/makehumancommunity/mpfb2/tree/30c159e4632ce72a6c0c6ec9650987cf432608cc/src/mpfb/data). El script `tools/dress.py` lee la geometría y los pesos de esqueleto, los archivos de forma `.target.gz` y los componentes de MakeHuman. Los desplazamientos de cada vértice del rostro se trasladan a las cejas, los párpados y los ojos, según sus pesos de ajuste. El generador calcula también las normales de cada forma. Las dos bibliotecas de ropa comparten los 53 huesos de los modelos. El personaje monta las mallas del peinado, conjunto y zapatos por separado. Los índices de cada ocasión se guardan junto al tinte y el tipo de cuerpo. Los guardados anteriores usan el aspecto de partida de su modelo. Las mallas ya vienen preparadas en el repositorio.

Para capturar el editor y el cambio en la calle, usa una carpeta de salida vacía y ejecuta `BRISA_CAPTURE=/ruta/capturas godot --path game --script ../tools/looks.gd`.

Las cinco dimensiones de edición son pómulos, nariz, labios, mandíbula y ojos. Las cuatro formas de animación se combinan con esas dimensiones para sonrisa, parpadeo, cejas y habla. Durante el relato familiar, la orientación del torso, el cuello y la cabeza responde a la posición y estatura del interlocutor. Quedan pendientes la captura facial y la sincronización fonética.

## Tres generaciones en Greenvale

`family.gd` usa los identificadores de progenitores para buscar ascendientes, descendientes y antepasados comunes entre hogares. La partida nueva de Greenvale crea los vínculos de los García. Una semilla por hija determina el color del pelo, la piel y los ojos, y la mezcla de los cinco rasgos faciales, la altura, la complexión y las pecas. `family_panel.gd` representa la rama seleccionada con retratos. Cada participante en un relato conserva una tarea enlazada con la del otro. Al terminar el relato se registran ambos recuerdos.

`age.gd` ajusta las proporciones, el color del pelo, las líneas de expresión y la velocidad. `life.gd` aplica el mismo recorrido al avance de un minuto y a la interpolación entre minutos. En seco, con marcha normal y sin ajuste por edad, son 0,96 m por minuto simulado, equivalentes a 1,44 m por segundo real a velocidad normal.

`stride.gd` mide las piernas en reposo y calcula los ángulos de cadera, rodilla y tobillo según la distancia recorrida. `grounding.gd` aproxima la altura de la calle a partir de la geometría del barrio. La sombra de cada pie pierde intensidad según sube el tobillo. La prueba de apoyo mide un tramo recto. Siguen pendientes los giros cerrados, los desniveles complejos y las transiciones con mobiliario.

Para repetir las tomas de la galería desde la carpeta del ejecutable instalado, abre PowerShell con un perfil de prueba. La secuencia de `generation_photos.gd` usa la cámara y el reloj del juego.

```powershell
$env:BRISA_CAPTURE = Join-Path $env:TEMP ("greenvale-" + [guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $env:BRISA_CAPTURE
Start-Process -FilePath .\SIMS5.exe -ArgumentList '--rendering-method gl_compatibility --rendering-driver opengl3 --audio-driver Dummy --resolution 1280x720 -- --generations' -Wait
Get-ChildItem -Path $env:BRISA_CAPTURE -Filter *.png
Remove-Item Env:BRISA_CAPTURE
```

## Visitas y cumpleaños

`visits.gd` guarda cada reunión bajo el identificador de su hogar anfitrión. `domestic.gd` contrasta también ciudad y solar para evitar que dos hogares que comparten una dirección reserven el mismo asiento. Se comprueba el paso desde la puerta a cada plaza antes de poner a nadie en camino. Se respeta una tarea autónoma previa, se protege la cola manual y se interrumpe la reunión si falta una tarea, fallece un asistente o la espera supera doce horas. La cancelación libera las plazas y envía a los visitantes de vuelta a su casa.

`visit_panel.gd` muestra los invitados disponibles. `visit_view.gd` reconstruye el saludo, la mesa, los gestos y las velas a partir de la etapa, el minuto guardado y la fracción del reloj. Los turnos de conversación duran cuatro minutos simulados. Las velas se apagan en el minuto 14 de la merienda. Tras 36 minutos se escriben los recuerdos y se inicia la salida. Los datos de cada pareja se actualizan como máximo una vez al día. La marca del cumpleaños se conserva para impedir una segunda celebración.

Para reproducir las cinco tomas del [cumpleaños de Lara](CAPTURAS.md#el-cumpleaños-de-lara), usa el comando de la sección anterior con `--visits` en lugar de `--generations`. Utiliza un perfil de prueba aislado, ya que el cambio de día escribe el autoguardado. La prueba adelanta el reloj hasta el cumpleaños y después hasta la tarde. Desde la invitación, el desplazamiento y la merienda transcurren al ritmo de la simulación. El resultado correcto termina con `VISITS_OK`.

## La llegada de Sol

`birth.gd` guarda la decisión de volver a casa en el embarazo y utiliza la ruta exterior del hogar y la navegación interior hasta la cuna. En las dos últimas horas se comprueba si el personaje ya está libre y en su ciudad. Al reservar el trayecto se consume la solicitud para que una cancelación sea definitiva. La fecha de nacimiento permanece en el plan y en la tarea de espera. A su vencimiento, la tarea se transforma en un cuidado de 24 minutos y conserva la ruta restante.

`birth_pose.gd` compone la respiración, la posición de las manos y el balanceo a partir del reloj. La cuna vacía tiene su propio nodo y no participa en el recuento de habitantes. Al nacer se crea la figura infantil, se retira la cuna de espera y se usa la nueva cuna en la misma ubicación. La manta de `textiles.gd` tiene un dobladillo diagonal y cubre las piernas durante la bienvenida. Se guarda la hora a la que debe retirarse. El diario, la afinidad y el campo `first_arms` se actualizan al completar el cuidado.

Para repetir las tomas de [la llegada](CAPTURAS.md#la-llegada-de-sol), usa el [comando de Greenvale](#tres-generaciones-en-greenvale) con `--birth` en lugar de `--generations` y un perfil aislado. El guion adelanta el calendario hasta el cambio de cada trimestre y hasta dos horas y un minuto antes del nacimiento. Activa el plan de regreso mediante la interfaz, acelera la espera y vuelve a velocidad normal para el primer contacto. Al terminar se registra `BIRTH_PHOTOS_OK`.

## Primeras palabras

`first_words.gd` lee la lista ordenada `vocabulary`. Si solo existe el contador antiguo `words`, recupera hasta cinco elementos por el orden de las antiguas lecciones. El campo `word_teacher` solo se crea cuando se conoce al adulto. La tarea reserva una tarjeta antes de iniciar la marcha. Solo al terminar se actualizan el vocabulario y el recuerdo. La enseñanza automática elige la siguiente palabra desconocida y, al completar las cinco, rota el repaso por día.

`word_lesson.gd` aplica el progreso de la acción de 17 minutos a las muñecas, la tarjeta y los turnos de pronunciación. «Flor» tiene un solo pulso y las demás palabras tienen dos. Se reutilizan las ilustraciones de `game/art/words/` en la interfaz y en la tarjeta de doble cara. `family.gd` permite completar el relato de la palabra familiar una sola vez por descendiente mediante `word_story`. La cancelación deja la recompensa pendiente. El relato conserva el turno de la siguiente historia ordinaria.

Para repetir las [cinco capturas](CAPTURAS.md#primeras-palabras), usa un perfil de prueba aislado y el [comando de Greenvale](#tres-generaciones-en-greenvale) con `--words` en lugar de `--generations`. El guion adopta a Sol y adelanta su edad a dos años. Pulsa **Enseñar palabras**, elige **Flor**, deja que avance el reloj y abre el árbol familiar. El registro termina la secuencia con `WORD_PHOTOS_OK`.

Para generar otra partida de ejemplo en Linux, ejecuta el siguiente comando desde la raíz del proyecto ya importado. Se necesita un perfil de pruebas nuevo. El guion sale si encuentra una carpeta de partidas. Solo guarda el punto inicial. Después carga la ranura desde la interfaz, enseña «flor» y verifica que el archivo inicial permanece sin palabras aprendidas.

```bash
XDG_DATA_HOME="$(mktemp -d)" BRISA_TEST_PROFILE=isolated godot --headless --path game --quit-after 600 --script ../tools/greenvale_sample.gd
```

El registro `SAMPLE_OK SLOT_5_OK FIRST_WORD_OK` indica la ruta de la copia generada. El título y el estado de la sesión permiten reconocerla. La marca de tiempo de cada archivo depende del momento de generación.

## El primer abrazo

`toddler_walk.gd` busca una zona de encuentro y valida dos recorridos. El adulto usa la navegación habitual. Para el pequeño se excluye su propia alfombra del conjunto de obstáculos y se añaden 10 cm de margen alrededor del resto. El trazado se acorta solo donde hay paso libre. La aproximación final deja al pequeño frente al adulto. La colocación de muebles respeta el camino reservado, incluso durante la vuelta tras una cancelación.

`hug_pose.gd` calcula la longitud de los pasos según la talla y la distancia recorrida. Durante el apoyo, el pie retrocede en coordenadas del cuerpo a la velocidad a la que avanza la figura. La flexión de muslo y rodilla dirige el tobillo hacia ese punto. Al levantarse el pie se añade un arco. El adulto se agacha, gira el cuello y dirige las manos hacia la espalda del pequeño.

El trayecto queda en la tarea de quien recibe el abrazo. Al cancelar, la vuelta se guarda en la ficha del menor. El reloj de la partida determina la posición y el giro. Al cumplir seis años o viajar en grupo se descartan los trayectos infantiles pendientes.

Para reproducir las [ocho capturas de Sol](CAPTURAS.md#el-rostro-de-sol), usa el procedimiento de Greenvale con `--hug` en lugar de `--generations`, en un perfil de prueba aislado. La prueba adopta a Sol y encuadra la cuna por la mañana, al llegar y al tercer día. Después adelanta la edad a dos años y vuelve a la tarde. Llama a la misma acción de crianza que usa el jugador, ajusta la cámara y oculta los controles. El recorrido comprueba el regreso y concluye con `HUG_PHOTOS_OK`. Las [cinco imágenes anteriores](CAPTURAS.md#el-primer-abrazo) proceden de la revisión `a3ed31f`.

## Lectura y descanso

`nursery.gd` añade la lectura a las acciones de primera infancia. El progreso visual depende de los minutos pendientes y la fracción del reloj. La primera persona que lee y los días de lectura se guardan en la ficha del menor al completar la acción. En una partida antigua se crean con la primera lectura. La pausa y la carga no vuelven a otorgar los beneficios.

`storybook.gd` monta tres escenas sobre dos tapas y dos hojas articuladas por el lomo. `bedtime.gd` calcula la flexión del adulto a partir de los pies y dirige los brazos hacia las esquinas del libro. La figura infantil pasa a la postura de descanso sobre una almohada y bajo una manta generada por `textiles.gd`.

`skirt.gd` ajusta los pesos de la falda en la postura de reposo de la malla, antes del ajuste de embarazo. La cintura conserva los pesos de origen. Cerca del bajo, la línea central sigue ambos muslos y cada lateral sigue la pierna correspondiente. El ajuste se guarda en la caché del armario.

Para obtener las [cinco capturas](CAPTURAS.md#la-luna-y-el-faro) usa el procedimiento de la sección de Greenvale con `--bedtime` en lugar de `--generations`, en un perfil de prueba aislado. La prueba reproduce el cumpleaños, espera la salida del grupo y simula la adopción. Adelanta la edad de Sol a dos años y el reloj a la tarde. Tras la lectura, Clara se aleja a pie para dejar visible la alfombra. La secuencia correcta termina en `BEDTIME_OK`.

## Embarazo y crianza

`nursery.gd` lleva las solicitudes de embarazo por hogar en `expected`. El estado conserva nombre, progenitores, semilla, ubicación de la cuna y minuto previsto para el nacimiento. `maternity.gd` adapta la ropa y la geometría visible del torso en coordenadas de reposo sobre una copia de la malla. El ajuste conserva los huesos y sus pesos y se retira al nacer el bebé.

Al llegar por nacimiento o adopción, el menor recibe el siguiente identificador en `people`. Su hogar incorpora el identificador a `members`. Las partidas anteriores pueden omitir tanto `expected` como `little_ones`. Los cumpleaños ordinarios excluyen a los menores registrados en `little_ones`. Estos acumulan minutos de crecimiento solo con el envejecimiento activo. A los seis años salen de la lista, reciben una fecha de cumpleaños ordinaria y pasan al sistema de actores de la calle.

La cabeza de `infant.gd` usa una malla de MPFB y MakeHuman con dos formas de crecimiento. La transición se aplica también a los párpados, las cejas, los ojos y el pelo. El gorro cubre la cabeza durante los tres primeros días. Después se ve el pelo fino, cuyo color se calcula en la superficie de la piel. Al año aparece el corte con raya lateral. Entre uno y cinco años la escala de la cabeza respecto al cuerpo pasa de 0,815 a 0,671. Al cerrar los ojos se desplazan los párpados. Las expresiones y los cinco rasgos de familia usan la misma malla en la partida y en el retrato.

Para regenerar `game/art/people/infant.gltf` y su archivo binario, ejecuta `tools/dress.py` con la ruta de destino habitual y `--infant`. El paquete de autoría necesita además los cuatro archivos del directorio `macrodetails` de MPFB que combinan `caucasian`, `female` o `male` y `baby` o `child`. Los recursos exportados ya están incluidos en el juego.

`infant.gd` articula brazos y piernas. `nursery_view.gd` crea la cuna, el móvil, el biberón y la zona de juego. El brazo del móvil gira para dejar paso al bebé. La animación de acunar interpola entre el colchón y los brazos del adulto. El biberón se ancla a la boca del bebé. La animación de primeros pasos se limita a la alfombra.

El cuidador usa la ruta de calle hasta la vivienda y la cuadrícula interior de `domestic.gd`. Su primera tarea reserva al menor hasta terminar o cancelar. El campo `care_child` guarda su identificador y es independiente del índice de actividad `care` que usan las mascotas. Los cambios de necesidades, afinidad y recuerdos se aplican al finalizar. Los viajes de grupo reservan una ubicación compatible en una de las viviendas del destino. La partida conserva el domicilio original.

Para reproducir la serie de crianza, en el comando de capturas anterior cambia `--generations` por `--nursery`. El guion de prueba de `nursery_photos.gd` adelanta el reloj a los hitos de la partida, elige el encuadre y utiliza la simulación para resolver el nacimiento, el cuidado y los cambios de etapa.

El planificador marca las tareas que inicia con `automatic`. Cuando el indicador de alimentación de un menor llega al 50 %, un adulto disponible puede iniciar el biberón o la merienda. Si el nivel baja al 33 % y nadie está libre, el juego intenta despertar al adulto con más energía de entre quienes solo tienen una acción de descanso automático. El cambio se revierte si no hay ruta válida. El sistema respeta las órdenes manuales y la opción de desactivar la autonomía del hogar.

## Sucesión y despedida

`legacy.gd` se ejecuta en cada cumpleaños con envejecimiento activo. La edad de fallecimiento se deriva del identificador estable y varía entre 85 y 96 años. La primera persona de un hogar antiguo es su titular inicial. El campo `holder` toma prioridad tras una sucesión. El campo opcional `heir` registra el testamento. La transmisión registra en `succession` la fecha, los identificadores, la vivienda y el saldo. El dinero sigue en la cuenta compartida. Los fallecidos salen de `members`, conservan su índice en `people` y mantienen las relaciones de ascendencia.

Si solo quedan menores, el juego añade una persona cuidadora y guarda el identificador en `guardian`. Si el hogar se queda vacío, se registran el cierre, el inventario, las empresas y los alquileres anteriores. Un nuevo residente entra con 3.800 € de presupuesto inicial. Los muebles instalados y las mascotas permanecen en la dirección. Este caso aún simplifica la sucesión entre domicilios.

`vigils` guarda la convocatoria, el anfitrión, el grupo, sus desplazamientos a la entrada y el minuto de inicio de la despedida. Las rutas permanecen en la cola de cada participante. El grupo espera hasta 180 minutos para reunirse. Cancelar antes del final libera las tareas sin generar el recuerdo del funeral. `memorial.gd` compone el retrato, las flores y la luz de las velas en la calle. La aparición usa el esqueleto y el vestuario del familiar con cobertura gradual en `echo.gdshader`. La figura es visual y queda separada de los residentes activos.

El argumento de captura `--legacy` sustituye a `--nursery` en la prueba de Windows. El guion acerca la fecha al último cumpleaños de Inés y cambia la hora para fotografiar la ceremonia y la aparición en una única sesión.

## Materiales del personaje y escaparates

El generador de modelos añade 26 mechones de sección elíptica con extremos afinados al peinado largo. Al cargar el armario, las raíces siguen la cabeza y las puntas largas reparten su peso entre la cabeza y la espalda. El ajuste también se aplica a la trenza y a la coleta. No se simulan colisiones de cada mechón. Las caras comparten un atlas de textura para el color de la piel y los matices de mejillas y labios. La escena usa dispersión subsuperficial y el retrato del panel tiene una variante compatible con fondo transparente. El iris se calcula sobre la malla de cada ojo. La camiseta de punto tiene una paleta propia. Las capas de los escaparates simulan profundidad al moverse frente al cristal.

La chaqueta se adapta a los dos esqueletos base mediante `tools/dress.py`. La bufanda de `scarf.gd` se genera con dos vueltas de tejido y se ancla a la parte superior de la columna. Sigue los huesos del torso sin simular la colisión del tejido con el pelo.

## Estación inicial y calendario

`life.gd` guarda la estación inicial y desplaza solo el calendario meteorológico. Cada partida empieza en el día 1. El primer turno, las fechas de cumpleaños, los eventos y los plazos del hogar se rigen por el reloj de la partida. Los archivos anteriores sin el campo `start_season` mantienen el inicio en primavera. En la selección de mundo, la previsión se calcula con el mismo reloj y los mismos siete días de estación que la partida nueva. El selector no consume tiempo en la partida en curso.

## Ciclo solar, nubes y precipitación

`climate.gd` calcula el tiempo de cada mundo a partir de la fecha y la duración de las estaciones sin alterar el generador de la población. La previsión, los viajes y la simulación comparten ese cálculo. `atmosphere.gd` controla el cielo, la iluminación y las partículas. El cielo combina una panorámica HDR con ruido continuo en otra capa. El movimiento de las nubes sigue el reloj de la simulación. La niebla volumétrica se limita al modo Forward+ en calidad alta durante la bruma o el crepúsculo.

`snow.gd` integra las últimas 48 horas de precipitación, viento, temperatura y luz por intervalos horarios. Calcula un espesor medio por ciudad de hasta 16 cm. El pavimento y las cubiertas inclinadas mezclan las texturas de nieve por posición en el mundo. Las marcas de rueda siguen la geometría de los carriles y no registran cada vehículo.

Con suelo mojado, la calidad alta activa una cámara reflejada respecto a un plano horizontal medio. No se incluyen las capas del suelo, el agua, la lluvia ni la interfaz. El tamaño se limita a media resolución y un máximo de 880 píxeles de ancho. Con cámara inmóvil la actualización se espacia a intervalos de 85 ms. El plano aproxima la diferencia de altura entre aceras y calzada. Los materiales usan humedad y rugosidad en los tres perfiles.

Para repetir la serie, crea una carpeta vacía y ejecuta `BRISA_CAPTURE=/ruta/capturas godot --path game --rendering-method gl_compatibility --rendering-driver opengl3 --audio-driver Dummy --script ../tools/weather.gd`.

## Taxi Estela

El modelo exportado se incluye en el repositorio. Para regenerarlo desde la raíz con Blender 4.3.2 y para reproducir la toma con una sesión gráfica de Godot, usa los comandos siguientes.

```bash
blender -b -t 1 --factory-startup --python-exit-code 1 --python tools/taxi.py -- "$PWD/game/art/props/taxi.glb"
godot --headless --path game --import
mkdir -p "$PWD/capturas-taxi"
BRISA_CAPTURE="$PWD/capturas-taxi" godot --path game --rendering-method gl_compatibility --rendering-driver opengl3 --resolution 1440x810 --script ../tools/taxi.gd
```

El grafo de calles de `game/code/taxi.gd` distingue sentidos y redondea las esquinas con curvas de Bézier. El trayecto guarda las posiciones, la distancia recorrida, la fase y el precio en la cola de acciones. La tarifa en euros es 4 más el resultado de multiplicar los metros por 0,135 y redondear hacia arriba. La prueba `tests/taxi.gd` forma parte de `bash tools/test.sh`.

## Geometría urbana

El importador de los dos árboles en `game/addons/canopy/import.gd` agrupa los triángulos conectados de cada hoja. En las copas distantes conserva la hoja de mayor área de cada celda y adapta su tamaño. El tronco mantiene sus niveles de detalle de Godot. Las flores de `flower_bed.gd` se agrupan en mallas locales de 336 triángulos. La cámara del reflejo excluye las flores pequeñas y reduce el detalle de las mallas lejanas.

Cada edificio opaco lleva una caja de oclusión dentro de los muros. Al entrar en un solar la caja se oculta junto a la fachada. En las ciudades interiores se omite la superficie del mar. Las sombras direccionales se atenúan con la energía de la fuente y se desactivan por debajo de 0,055. El perfil bajo las mantiene apagadas.

`tests/scenery.gd` comprueba la integridad de los índices de cada copa, la oclusión al entrar y salir, los grupos de flores, la resolución del reflejo y el cambio de sombras. Para repetir la medición gráfica en Linux con pantalla, ejecuta desde la raíz con un perfil temporal. Sustituye `forward_plus` y `vulkan` por `gl_compatibility` y `opengl3` para repetirla en OpenGL en una carpeta nueva.

```bash
prueba="$(mktemp -d)"
XDG_DATA_HOME="$prueba" BRISA_CAPTURE="$prueba" godot --path game --rendering-method forward_plus --rendering-driver vulkan --audio-driver Dummy --resolution 960x540 --script ../tools/render_budget.gd
```

Cada línea `FRAME` indica las llamadas de dibujo y primitivas visibles, seguidas de las llamadas y primitivas de sombras de cada vista. `STREET_OK` confirma la lectura del PNG y los dos recuentos visibles. El resultado del proceso se debe comprobar aparte.

## Pruebas visuales de las estaciones

En Linux con sesión gráfica, ejecuta cada recorrido con una carpeta vacía de salida. `first_day.gd` pulsa los botones del selector inicial. `snowfall.gd` mantiene la cámara fija y avanza el reloj. El recorrido `weather_forward.gd` requiere Forward+ y Vulkan. La prueba aislada de materiales muestrea dos áreas de 400 píxeles antes y después de cubrir de nieve el asfalto y el césped.

```bash
BRISA_CAPTURE=/ruta/dia-uno godot --path game --rendering-method gl_compatibility --rendering-driver opengl3 --audio-driver Dummy --script ../tools/first_day.gd
BRISA_CAPTURE=/ruta/nevada godot --path game --rendering-method gl_compatibility --rendering-driver opengl3 --audio-driver Dummy --script ../tools/snowfall.gd
BRISA_CAPTURE=/ruta/forward godot --path game --rendering-method forward_plus --rendering-driver vulkan --audio-driver Dummy --disable-vsync --resolution 960x540 --script ../tools/weather_forward.gd
godot --path game --rendering-method gl_compatibility --rendering-driver opengl3 --audio-driver Dummy --disable-vsync --resolution 320x180 --script ../tests/snow_materials.gd
godot --path game --rendering-method forward_plus --rendering-driver vulkan --audio-driver Dummy --disable-vsync --resolution 320x180 --script ../tests/snow_materials.gd
```

## Biblioteca musical

En el editor se leen los archivos del primer nivel de `musica/`. En exportación, el complemento `game/addons/original_music` comprueba el formato, descodifica cada candidato e incorpora los archivos válidos al paquete con la extensión interna `.track`. El perfil personal queda fuera del proceso de exportación. La opción **Actualizar** vuelve a leer el catálogo y comprueba duplicados por SHA-256. Una misma pieza puede pertenecer a varias listas, con una sola entrada en **Mis temas**.

El reproductor alterna dos canales con un fundido de potencia constante de hasta 1,2 segundos. Al cambiar de contexto conserva el tema si está en ambas listas. Cada emisora vacía queda deshabilitada. El sonido es global. Las pruebas usan salida simulada. Para reproducir la captura 92, crea la carpeta de destino y usa `BRISA_CAPTURE=/ruta/capturas godot --path game --audio-driver Dummy --script ../tools/radio.gd`.

## Verificación en Windows

El flujo de GitHub Actions de Windows comprueba las huellas de Godot y las plantillas, importa y exporta la revisión indicada y genera el paquete con NSIS 3.11. Cuando el paquete NSIS de Windows solo contiene el lanzador x86, el flujo utiliza ese lanzador para instalar el juego x64. La comprobación de sistema de 64 bits sigue activa. El flujo compara los archivos instalados, ejecuta las pruebas de seis ciudades sin ventana y comprueba la desinstalación y la conservación de un marcador en partidas. Solo se adjuntan los archivos a un borrador identificado por revisión, etiqueta e identificador.

Para comprobar el botón Salir con Godot de escritorio y el paquete exportado en Linux, desde la raíz del proyecto se puede ejecutar lo siguiente.

```bash
timeout 240 godot --main-pack build/SIMS5.pck --script "$PWD/tests/menu_exit.gd" --audio-driver Dummy --resolution 960x540 --rendering-driver vulkan
```

La prueba busca el botón visible y habilitado, emite su señal y espera un cierre normal con código 0. No inyecta un clic de ratón en Windows.

## Compatibilidad gráfica y simulación del hogar

El acceso Compatibilidad de Windows inicia el ejecutable con `--rendering-method gl_compatibility --rendering-driver opengl3`. Este modo reduce la intensidad de la luz solar y prescinde de dispersión subsuperficial, oclusión ambiental en pantalla, reflejos en pantalla y desenfoque de lente. En equipos compatibles se conserva Forward+ como opción predeterminada.

El recetario de `kitchen.gd` usa índices persistentes. Para conservar partidas hay que añadir las recetas al final de la lista o migrar sus identificadores. Los ingredientes, la nevera y las recetas aprendidas pertenecen al hogar. Las tareas de cocina registran la ubicación, la orientación y el solar de los fogones cuando se seleccionan desde la interfaz.

Las identificaciones de animales son locales al hogar. `pets.gd` inicializa los campos ausentes en partidas antiguas. Las necesidades se actualizan por hora. La escena genera las mallas en `companion.gd`, con patrones de pelaje en coordenadas locales, seguimiento del personaje, parpadeos y movimiento de extremidades. Los animales se recolocan cuando la distancia al propietario supera siete metros. Pueden atravesar obstáculos.

## Recorrido de cámara y fogones

Con la variable de entorno `BRISA_CAPTURE` apuntando a una carpeta de pruebas existente, ejecuta `godot --path game --rendering-method gl_compatibility --rendering-driver opengl3 --audio-driver Dummy -- --daily`. El juego guarda dos vistas de Greenvale y una de la cocina a velocidad máxima. La prueba espera que el actor llegue al punto correcto, muestre el utensilio y deje raciones. Emite `COOKING_SCENE_OK` y solicita el cierre. Los ensayos de integración y velocidad se pueden ejecutar sin pantalla con `bash tools/test.sh`.

## Recorridos e interacciones en interiores

El simulador conserva la posición del mundo exterior y calcula los pasos de la habitación en una segunda malla de 10 cm. La orientación del solar transforma los puntos del recorrido. El planificador bloquea el contorno del mobiliario de suelo con 15 cm de margen y descarta diagonales que atraviesen una esquina. Cada acción conserva su recorrido, el tiempo de aproximación y la plaza. Los guardados antiguos que carecen de esos campos mantienen la ruta exterior.

Las reservas se leen de las colas del hogar. El índice de plaza, el tipo, la posición y el solar identifican un asiento o lado de cama. Las reservas se liberan al cancelar o terminar la orden, sin otro registro persistente. El cálculo de pose adapta las piernas y los brazos a la longitud de los huesos. La pantalla del portátil refleja el porcentaje de la tarea de estudio. El edredón selecciona una de cuatro superficies según la ocupación.

Para reproducir la serie de cuatro capturas, ejecuta desde la raíz en una sesión gráfica de Linux con Godot 4.7.2 y un directorio de salida vacío.

```bash
mkdir -p capturas-hogar
BRISA_CAPTURE="$PWD/capturas-hogar" godot --path game --rendering-method gl_compatibility --rendering-driver opengl3 --audio-driver Dummy -- --living
```

El recorrido desactiva la autonomía y usa un hogar de prueba con dos personas. Coloca al segundo miembro en la entrada, da órdenes mediante el simulador, avanza el reloj y captura la imagen del juego con la interfaz visible. No utiliza partidas guardadas.
