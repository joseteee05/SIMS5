# Comprobaciones de la compilación interna

## La llegada de Sol

En [f5820ea](https://github.com/joseteee05/SIMS5/tree/f5820eae6e541d16f65efe7f9618906ac7ce010a) se comprobó la primera bienvenida de un recién nacido en Greenvale. Las [seis capturas del juego instalado](CAPTURAS.md#la-llegada-de-sol) muestran la espera y el primer contacto. El parto transcurre fuera de plano.

| Prueba | Resultado |
| --- | --- |
| [Regreso y viaje](../tests/birth.gd) | La vuelta respetó la acción manual y la cancelación. Durante un viaje, el bebé nació en la ciudad de destino y regresó con la familia. En otra partida, Clara acabó el trayecto iniciado antes del nacimiento y recogió a Sol en la cuna. |
| [Bienvenida y adopción](../tests/birth.gd) | Se recuperaron la espera y el abrazo después de guardar y cargar. La pausa conservó la postura. Otro adulto no pudo alimentar al bebé a la vez. La bienvenida se completó una sola vez. Un niño adoptado conservó el recuerdo al cumplir seis años. La opción caducó al terminar el tercer día de otro recién nacido. |
| [Movimiento](../tests/birth.gd) | A los siete minutos de la bienvenida, las distancias desde la base del dedo corazón a la cabeza y la cadera fueron de 11,5 y 11,4 cm. Se comprobó la orientación de los dedos y el espacio bajo el móvil de la cuna. Los dedos aún se ven rígidos en el primer plano. La medición es puntual. |
| [Seis días seguidos](../tests/first_week.gd) | Con autonomía, se simularon minuto a minuto los 4.320 minutos del embarazo y otros 4.320 tras el nacimiento. Se guardó y se recuperó la partida durante el segundo trimestre. Clara esperó 118 minutos junto a la cuna. Sol recibió 31 cuidados y pasó a la etapa de bebé. La población pasó de 300 a 301. |

En Linux se amplió la [prueba de cuatro generaciones](https://github.com/joseteee05/SIMS5/blob/57cfb9a44eba64f76606e9758553502f72c056bb/tests/lifespan.gd) sin cambiar el código del juego. Clara recibió a Sol y le enseñó «luna». Sol recibió a Mar y le enseñó la misma palabra. A los seis años, Mar escuchó la historia y ganó 20 puntos de experiencia en Carisma. Sol murió a los 88 años. Tras tres sucesiones y una recarga, Mar conservaba Casa Abril, las dos bienvenidas en el árbol y la historia de la palabra. Se comprobaron los rostros once veces. La prueba conservó la duración de las interacciones familiares y adelantó los intervalos entre ellas. Sigue pendiente una vida completa sin saltos.

[La partida de ejemplo](../Instalador/Nacimiento/LEEME.txt) se creó con [birth_sample.gd](../tools/birth_sample.gd) en un perfil temporal vacío. La preparación adelanta el embarazo y simula el regreso. En un segundo perfil vacío se cargó una copia de `4.save` a doce minutos del nacimiento. Se comprobó que la cámara enfocaba la cuna y después el primer contacto, que Sol se dormía y que el archivo de la ranura seguía en el punto de partida. En Linux se obtuvo `BIRTH_SAMPLE_OK SLOT_4_OK WELCOME_OK` en ambos perfiles.

El instalador interno de Godot 4.7.2 y NSIS usado para las capturas tiene SHA-256 `8526a5759539dafc42c42e952abcd3c4b813d1a84e4a5e3b624c963e75f33b16`. Bajo Wine se compararon el ejecutable y los datos instalados con los originales. Se registraron `BIRTH_PHOTOS_OK`, seis marcas `CITY_OK`, `FIRST_DAY_WIN_OK` y `QA_OK`. Se comprobó la retirada de ambos archivos al desinstalar. Se utilizó OpenGL por software a 1280 × 720 y la pantalla virtual dio un aviso sobre el nivel de blanco SDR. Falta probar el movimiento y el rendimiento en Windows con Direct3D 12 y GPU física.

La [verificación de f5820ea](https://github.com/joseteee05/SIMS5/actions/runs/52970649539) pasó en Linux y en Windows Server 2025 x64. El [registro de Windows](https://github.com/joseteee05/SIMS5/actions/runs/52970649539/job/164005511907) confirma las mismas medidas de las manos, los 118 minutos de espera y los 31 cuidados. Se comprobaron la instalación silenciosa, la apertura sin ventana de los seis mundos y la desinstalación con conservación de los datos de prueba.

## Primeras palabras

La revisión [f278531](https://github.com/joseteee05/SIMS5/tree/f278531d2ef502e1868bfb0abfc10db3c646a772) incluye la [prueba de aprendizaje](../tests/words.gd). Se adelantan las edades para comprobar las consecuencias familiares. La prueba no mide la duración de una vida completa.

| Caso | Resultado |
| --- | --- |
| Partidas anteriores | Los contadores 0, 1, 3, 5 y 39 recuperaron entre cero y cinco palabras distintas. Ninguna partida recibió un nombre de docente ficticio. |
| Lección | Se canceló «luna» y se inició «casa». La pausa mantuvo la tarjeta quieta. Al recargar se conservaron el dibujo y los turnos de cada personaje. Solo «casa» apareció en la ficha. |
| Familia | Clara enseñó «flor» a Sol. Mar aprendió «luna» y después «flor» con Sol. Aumentó en ocho puntos la afinidad mutua entre Clara y Mar. Repetir «flor» mantuvo el mismo valor. |
| Historia | Tras cumplir seis años, Mar interrumpió la primera conversación. Al completarla recibió 20 puntos de experiencia en Carisma. El siguiente relato trató sobre la primera casa del barrio y mantuvo la experiencia anterior. |

La [partida de ejemplo](../Instalador/Ejemplo/LEEME.txt) se creó con [greenvale_sample.gd](../tools/greenvale_sample.gd) en un perfil temporal vacío. Al abrir la ranura 5 en Linux se comprobó que Clara estaba activa, Sol tenía dos años y quedaban cinco palabras por aprender. Se inició «flor» con los botones de la interfaz, se reanudó el reloj, se completó el aprendizaje y se confirmó que al leer el archivo de nuevo seguía disponible la elección de primera palabra. La prueba dio `SAMPLE_OK SLOT_5_OK FIRST_WORD_OK`.

La compilación local con Godot 4.7.2 y NSIS produjo un instalador de 399.088.159 bytes con SHA-256 `9e29ca8e223d1ca73ff5fba01892186bb397058861e90b65cae1c580f18703de`. Se cotejaron los archivos tras instalar en Wine. El ejecutable instalado generó [cinco capturas](CAPTURAS.md#primeras-palabras) con OpenGL por software. El registro dio `WORD_PHOTOS_OK`, seis marcas `CITY_OK` y una `QA_OK`. Se verificó la desinstalación. La pantalla virtual avisó sobre el nivel de blanco SDR. En el primer plano se aprecia una pequeña intersección de un dedo con la tarjeta. Falta evaluar el movimiento y el rendimiento en Windows con GPU física.

La [verificación de f278531](https://github.com/joseteee05/SIMS5/actions/runs/52650037872) pasó en Linux y en Windows Server 2025 x64. La [compilación de Windows de la carpeta Instalador](https://github.com/joseteee05/SIMS5/actions/runs/52650233686/job/162933448704) superó las pruebas de las tarjetas, los rostros, los abrazos, los trayectos y la geometría urbana. Se comprobaron la instalación silenciosa, los archivos instalados, el acceso de compatibilidad, la carga de seis mundos sin ventana y la conservación de una partida de prueba al desinstalar.

El lanzador NSIS de Windows es de 32 bits y comprueba que el sistema sea de 64 bits antes de instalar el juego x64. El [EXE de Windows](../Instalador/README.md) pesa 399.018.652 bytes y su SHA-256 es `a462a6cd6b066f7c8e15971642b0079abf65abe5bc2329aa0eb74b024136f92b`. Se descargaron con autenticación el EXE y los dos ZIP del borrador y se contrastaron el tamaño y la huella de cada uno. La prueba de empaquetado abrió ambos archivos y comprobó el EXE incluido. La compilación de Windows y la usada para tomar las imágenes proceden del mismo código y tienen huellas distintas.

## El rostro a lo largo de cuatro generaciones

Se amplió `tests/lifespan.gd` y se ejecutó en Linux sobre el código del juego [05a8674](https://github.com/joseteee05/SIMS5/tree/05a8674df465de78de79ee705bbccd464d259414). El guion utiliza la familia García de Greenvale y avanza el reloj de forma acelerada. La prueba abarca cuatro generaciones del árbol. Se examinan los modelos de dos de sus miembros, Sol y Mar.

Se hicieron once comprobaciones. Ocho corresponden a Sol al entrar en cada etapa, una a Mar al nacer y dos a las fichas de Sol y Mar reconstruidas después de guardar y cargar la sucesión. Se contrastaron los pesos de los pómulos, la nariz, la boca, el mentón y los ojos con la ficha familiar, descontando el ajuste de cada edad. Se verificaron también los colores de piel, iris y pelo que reciben los materiales. Se comprobó que la ficha conservaba los valores de estatura, complexión y pecas.

El registro produjo `FAMILY_FACES_OK 11 EIGHT_STAGES_OK RELOADED_OK`. Sol vivió 88 años de juego y Mar heredó Casa Abril tras tres transmisiones de la vivienda. El ensayo comprueba los datos que recibe cada malla. La semejanza visual entre generaciones requiere una evaluación adicional en pantalla. El [recorrido de sucesión](#el-legado-de-inés) detalla los saltos de tiempo y cómo repetir la prueba.

## Instalador 05a8674

La [compilación de Windows Server 2025 x64](https://github.com/joseteee05/SIMS5/actions/runs/52482968645/job/162361900498) se generó desde [05a8674](https://github.com/joseteee05/SIMS5/tree/05a8674df465de78de79ee705bbccd464d259414). Se verificaron la instalación silenciosa, la igualdad de los archivos exportados e instalados, el acceso Compatibilidad, seis ciudades sin ventana, las pruebas de audio y la conservación de una partida de prueba y una canción local tras desinstalar. La descarga autenticada del EXE desde la API de GitHub coincidió con los 398.941.256 bytes y el SHA-256 de la compilación. Se comprobó el contenido de los dos ZIP. La [carpeta Instalador](../Instalador/README.md) enlaza al borrador de acceso restringido.

La prueba `tests/child_face.gd` comprueba el recién nacido, el bebé a los tres días y las cinco edades de uno a cinco años. En los siete casos se verifican la escala relativa, el crecimiento de cara y pelo, los cinco rasgos de familia, los gestos de los párpados y de la boca y la correspondencia con el retrato. Las edades se preparan en la prueba. No se contabilizan como modelos independientes.

Se compiló por separado el mismo código con Godot 4.7.2 y NSIS en Linux. El EXE local de 399.009.451 bytes tiene SHA-256 `2f4e186d40f11ee182c8949bdd3f1953a4e524ebc3672c0f5b7704da3b9953ef`. Esta segunda compilación produjo [ocho capturas](CAPTURAS.md#el-rostro-de-sol) bajo Wine con OpenGL por software. El programa de instalación local reprodujo el ejecutable y los datos byte a byte. El recorrido sin ventana dio seis marcas `CITY_OK` y una `QA_OK`. Se comprobó la retirada del ejecutable y el paquete de datos al desinstalar. La pantalla virtual avisó sobre el nivel de blanco SDR. Siguen pendientes la sesión interactiva en Windows con GPU física y la evaluación del rendimiento en Direct3D 12.

## El primer abrazo

La [revisión a3ed31f](https://github.com/joseteee05/SIMS5/tree/a3ed31f9ae7ce2ba0a1646b096bf43594b998e6e) pasó la [batería de Linux y Windows Server 2025 x64](https://github.com/joseteee05/SIMS5/actions/runs/52479619044). El [registro de Windows](https://github.com/joseteee05/SIMS5/actions/runs/52479619044/job/162350682041) incluye la instalación, la comparación de archivos, el recorrido de las seis ciudades sin ventana y la desinstalación. Las [cinco imágenes](CAPTURAS.md#el-primer-abrazo) muestran el paseo y el abrazo de Sol y Clara.

| Prueba de `tests/hug.gd` | Comprobación |
| --- | --- |
| Aprendizaje | Al año, Sol tuvo que practicar los pasos. A los dos años pudo acudir al abrazo directamente. Cuatro recorridos en tres días contaron como tres días distintos. A los seis años se concedieron 35 puntos de experiencia en Deportes. |
| Recorrido | Se comprobaron 1080 posiciones de ida y vuelta. El adulto quedó a 60 cm del punto de llegada, de frente al menor. El juego impidió colocar una silla en la ruta y rechazó un paseo sin salida de la alfombra. |
| Apoyo | Con cinco tallas de uno a cinco años, se midieron 2.014 posiciones del tobillo en fase de apoyo. El desplazamiento máximo en el tramo recto de prueba fue inferior a 0,01 mm. La prueba mide el pivote, con la figura a velocidad constante y sin giros. |
| Interrupciones | Se pausó el reloj, se seleccionó a Sol mientras caminaba y se canceló la acción. El adulto quedó libre. Sol regresó sin recibir el beneficio. Se recargó el trayecto cancelado y, en un segundo paseo, la ida hacia el abrazo. |
| Familia | El biberón de Mar tuvo prioridad sobre el paseo de Sol. Se impidieron dos paseos simultáneos. Inés pudo recibir el abrazo de Mar tras terminar el de Sol. Al viajar en familia se retiró la ruta de la vivienda anterior. |

En Linux, `tests/hug_routes.gd` situó una silla en cuatro puntos de la ruta habitual en cada uno de los 28 solares residenciales. Los 112 desvíos dejaron libre el espacio de la silla y condujeron al mismo punto de encuentro. Se comprobaron los dos sentidos de orientación de la casa. Los solares comparten la distribución interior de prueba y no se contabilizan como 28 modelos de vivienda.

La prueba de apoyo utiliza un tramo recto y cinco tamaños del mismo modelo infantil. Queda por comprobar el deslizamiento en los giros y la interacción con otras personas en movimiento. Los gestos pueden mostrar contactos imperfectos entre las mangas y las manos.

Se generó un instalador local de Windows x64 con Godot 4.7.2 y NSIS. Su SHA-256 fue `25fed9d021e79cc1f49d1d4c9e9fea81a3c20a27ce49f88780b5be5c98890eb9`. La copia instalada bajo Wine coincidió byte por byte con los archivos exportados. OpenGL y Mesa llvmpipe produjeron cinco imágenes de 1280 × 720 y la marca `HUG_PHOTOS_OK`. La pantalla virtual avisó sobre el nivel de blanco SDR. La prueba sin ventana devolvió seis marcas `CITY_OK` y `QA_OK`. Se comprobó que la desinstalación retiró el ejecutable y los datos. Siguen pendientes las sesiones interactivas en Windows con tarjeta gráfica y las mediciones de rendimiento con Direct3D 12. No se publicó la compilación.

## Hasta el tercer cumpleaños

En Linux se ejecutaron dos partidas de `tests/hug_year.gd` con envejecimiento y autonomía activos. La familia de Casa Abril tomó las decisiones de cuidado sin que el guion rellenara las necesidades. La medición de alimentación empezó cuando Sol ya estaba en el hogar. En ambas partidas se guardaron y se volvieron a cargar dos paseos mientras Sol iba hacia la persona que esperaba.

| Partida | Minutos seguidos | Cuidados | Días con abrazo | Mínimo de alimentación sobre 100 | Minutos a cero |
| --- | ---: | ---: | ---: | ---: | ---: |
| Embarazo hasta los tres años | 125.280 | 843 | 19 | 6,40 | 0 |
| Adopción con edad inicial de dos años | 40.320 | 292 | 19 | 12,64 | 0 |

La primera partida cubrió los tres días de embarazo y los 84 días de vida sin alterar el reloj. Los paseos autónomos de Sol empezaron a los dos años. El registro de cuidadores de los paseos incluye a Inés García y Ada García y Clara García. La segunda partida adelantó la edad inicial de Sol tras la adopción y simuló los 28 días siguientes minuto a minuto. Se comprobó que la primera persona en recibir un abrazo figuraba entre los cuidadores. Los días se cuentan una vez aunque se repita la acción.

Para repetir la prueba larga con Godot 4.7.2 en Linux, ejecuta el comando desde la raíz del proyecto con los recursos importados.

```bash
XDG_DATA_HOME="$(mktemp -d)" BRISA_TEST_PROFILE=isolated godot --headless --path game --quit-after 600 --script ../tests/hug_year.gd -- --from-pregnancy
```

La última marca es `HUG_YEAR_OK 125280`. Sin el argumento `--from-pregnancy` se ejecuta la prueba corta. Se trata de dos pruebas de simulación sin ventana, independientes de las comprobaciones del ejecutable instalado. Queda por probar el ciclo vital completo sin saltos.

## Lectura y descanso

La [revisión 6c56952](https://github.com/joseteee05/SIMS5/tree/6c56952e911d7ea0ee09db319921f77794b5b996) pasó las [pruebas de Linux y Windows Server 2025 x64](https://github.com/joseteee05/SIMS5/actions/runs/52414217265). El [trabajo de Windows](https://github.com/joseteee05/SIMS5/actions/runs/52414217265/job/162133522922) incluye la instalación silenciosa, la comprobación de los archivos, el recorrido sin ventana por las seis ciudades y la desinstalación.

| Prueba | Resultado |
| --- | --- |
| Tres generaciones | Clara leyó el cuento a Sol cuatro veces en tres días distintos. La repetición del primer día contó una vez. Al cumplir seis años, Sol recibió 35 puntos de experiencia en Carisma. Al leerle a Mar, la afinidad entre Clara y Mar aumentó en ocho puntos. |
| Interfaz y guardado | Se canceló una lectura sin crear recuerdos. Se pausó el giro de la hoja, se cargó la partida en la segunda escena y se llegó a la tercera. Otra recarga recuperó la siesta. Al despertar, Sol se incorporó y reaparecieron los juguetes. |
| Autonomía | Con poca energía a las 20 h se eligió el cuento. Con hambre, la merienda tuvo prioridad. Al desactivar la autonomía, el adulto esperó al jugador. |
| Manta | Para cada edad de uno a cinco años, se proyectaron más de 6.000 vértices del cuerpo sobre los triángulos de la manta en una postura de descanso. Todos los puntos comprobados quedaron debajo de la tela. |
| Falda | Las 200 posturas cubren dos estilos, cuatro edades (9, 16, 41 y 71 años) y 25 momentos al sentarse y levantarse. Una de las figuras de 41 años estaba en el tercer trimestre de embarazo. En las 1.200 muestras se midió una separación mínima de 0,01896 entre la prenda y el muslo. La desviación máxima en el centro del bajo fue de 0,00901. |

En Linux y Windows Server 2025, `tests/toddler_week.gd` situó a Sol en el primer cumpleaños tras la adopción y dejó correr **10.080 minutos consecutivos** con autonomía y envejecimiento activos. El hogar realizó 69 cuidados y compartió el cuento en seis días distintos. El indicador de alimentación bajó hasta 29,44 sobre 100. Se guardó y se recuperó la partida tres veces. Durante la semana la prueba dejó que el juego eligiese todas las actividades y ajustase las necesidades.

En `tests/bedtime.gd` los cambios de edad se comprueban adelantando el reloj de crecimiento. Se asigna a Sol la edad de 25 años para comprobar la transmisión del cuento a Mar. Las pruebas de familia aún no cubren todos los minutos de una vida.

Las distancias de `tests/skirt.gd` están en el espacio local de la malla. En la postura sentada de referencia, el desnivel vertical del centro del bajo respecto a sus dos vecinos pasó de 0,2513 a 0,0057. Las medidas se refieren a los puntos muestreados de esta prenda. Otras posturas o conjuntos pueden seguir mostrando intersecciones. La manta usa una superficie calculada según la talla y la falda sigue los huesos de los muslos. La manta aún se ve rígida en los costados.

Para las [cinco capturas de la partida](CAPTURAS.md#la-luna-y-el-faro) se generó un instalador de prueba con Godot 4.7.2 y NSIS. Su SHA-256 local fue `a0cdc821f8f4fdc821ecab0c8d344cf61853a219eb464d0bf01851ba3990f096`. El ejecutable de Windows x64 y los datos instalados bajo Wine coincidieron byte por byte con los exportados. OpenGL con Mesa llvmpipe produjo cinco imágenes de 1280 × 720 y la marca `BEDTIME_OK`. La pantalla virtual mostró un aviso sobre el nivel de blanco SDR. La prueba sin ventana devolvió seis marcas `CITY_OK` y `QA_OK`. Tras desinstalar se comprobó la retirada del ejecutable y los datos. Siguen pendientes la partida interactiva en Windows con tarjeta gráfica, Direct3D 12 y las mediciones de rendimiento. La compilación de prueba se mantiene sin publicar.

## Del embarazo al primer cuento

La [prueba del primer cumpleaños](#alimentación-hasta-el-primer-cumpleaños) cubría los 31 primeros días. Para comprobar el cambio de cuidados al pasar de la cuna a la alfombra se amplió el recorrido en Linux hasta los **38 días seguidos de juego**. Sol nació en Casa Abril al tercer día. La familia tomó sus propias decisiones durante los 54.720 minutos. El guion mantuvo la dificultad normal, las necesidades, la edad y el reloj bajo control del simulador.

| Periodo en la misma partida | Cuidados | Mínimo de alimentación sobre 100 |
| --- | ---: | ---: |
| Del nacimiento al primer cumpleaños | 277 | 9,28 |
| Semana posterior al cumpleaños | 68 | 16,00 |

El hogar completó 345 cuidados y leyó el cuento en siete días distintos. Durante la última semana, el guion guardó y recuperó la partida tres veces. El juego conservó la identidad de la primera persona que leyó a Sol y el registro de los días de lectura. El recorrido cubre una familia de Greenvale con una configuración concreta y termina en la primera infancia.

Para reproducir el recorrido desde la raíz del proyecto en Linux, usa el editor de Godot 4.7.2 con los recursos ya importados.

```bash
XDG_DATA_HOME="$(mktemp -d)" BRISA_TEST_PROFILE=isolated godot --headless --path game --quit-after 600 --script ../tests/toddler_week.gd -- --from-pregnancy
```

La última marca es `BIRTH_THROUGH_READING_OK 54720`. Sin el argumento `--from-pregnancy` se ejecuta el recorrido corto por adopción, que adelanta la edad hasta el primer cumpleaños. La prueba larga se ejecutó por separado en Linux. El trabajo de Windows incluye la prueba del primer cumpleaños y la semana de adopción en dos partidas independientes.

## Visitas y cumpleaños

La [revisión d555617](https://github.com/joseteee05/SIMS5/tree/d55561705bbf1a0b088db2ee4480999f7ce06da1) superó las [pruebas de GitHub Actions](https://github.com/joseteee05/SIMS5/actions/runs/52409668997) en Linux y Windows Server 2025 x64. El [registro de Windows](https://github.com/joseteee05/SIMS5/actions/runs/52409668997/job/162118282871) confirma el guardado en las cinco etapas, las plazas, la tradición, las interrupciones y el recorrido de la interfaz con gestos, velas y aplausos. En ese mismo trabajo se probaron la instalación, seis ciudades sin ventana y la desinstalación. La prueba acelerada de sucesión terminó con Mar García como heredera y la de 44.640 minutos continuos volvió a registrar 277 cuidados y cero minutos sin alimento.

El [cumpleaños de Lara](CAPTURAS.md#el-cumpleaños-de-lara) se comprobó en Casa Abril y la visita en sentido contrario, en Casa Jacaranda. La batería local de Linux incluye `tests/visits.gd` y exige todos los marcadores de las pruebas. Estos son los resultados de esa partida.

| Prueba | Resultado |
| --- | --- |
| Ida y vuelta entre hogares | Leo llega a pie y vuelve a menos de un metro de su puerta. La visita de Clara termina con el camino de vuelta en la cola. |
| Guardado | Cinco recargas en una sola reunión, en la calle, el saludo, la entrada, la merienda y la despedida. Un recuerdo por asistente al terminar. |
| Plazas y cancelación | Cuatro personas sentadas en posiciones distintas. Se impiden reservas incompatibles en otra familia del mismo solar, se detecta un mueble en la entrada y se recupera el mobiliario al cancelar. |
| Cumpleaños | Se comprueban los nueve años de Lara, el límite de una celebración, el movimiento de las manos al saludar y aplaudir, la inclinación, las velas y la pausa. |
| Persistencia entre días | Cuatro meriendas en tres días suman tres encuentros por pareja. El vínculo de Clara y Lara gana 21 puntos. El tercer día activa una hora extra de felicidad. |
| Interrupciones | Se protege el turno de trabajo, se bloquea el viaje mientras hay una visita y se libera al grupo si falta un participante o vence el plazo. |

La primera ejecución de las capturas coincidió con la batería de Linux y el entorno de 8 GiB cerró el proceso por falta de memoria. Se repitió la prueba por separado sobre la misma instalación tras retirar los duplicados de la exportación en memoria y limitar a dos los hilos de llvmpipe. Las cinco tomas proceden de esta segunda ejecución.

El instalador interno de Windows x64 se ejecutó en Wine. Su SHA-256 fue `20dc2fb172698f46a399204d2c458d29b8a6f8abea42d726aa9013b23b6d176f`. La copia instalada de `SIMS5.exe` y `SIMS5.pck` coincidió byte a byte con la exportación. La prueba gráfica de cinco capturas terminó con `VISITS_OK`, el recorrido sin ventana cargó las seis ciudades y la desinstalación retiró ambos archivos. Se usó OpenGL con Mesa llvmpipe y resolución de 1280 × 720. Wine avisó de que no podía leer el nivel de blanco SDR del monitor virtual.

Estas pruebas usan el calendario adelantado hasta el cumpleaños y no miden el rendimiento en una tarjeta gráfica. El salón admite cuatro asistentes, carece de esquiva entre personas y puede mostrar intersecciones de ropa con las piernas al sentarse. Faltan la validación interactiva en Windows con Direct3D 12 y el recorrido continuo de una vida completa. El instalador es privado y de prueba.

## Alimentación hasta el primer cumpleaños

La [revisión bbe7dd8](https://github.com/joseteee05/SIMS5/tree/bbe7dd82e7f41545c0176ed128062bde40552660) superó [GitHub Actions en Linux y Windows Server 2025 x64](https://github.com/joseteee05/SIMS5/actions/runs/52352631704). El [registro de Windows](https://github.com/joseteee05/SIMS5/actions/runs/52352631704/job/161923936562) coincide con los resultados locales en las ocho etapas, las 600 sucesiones y los 44.640 minutos del primer cumpleaños. El resultado fue `FIRST_BIRTHDAY_OK 44640 CARE 277 LOW 9.28000000000001 ZERO 0` en ambos equipos. El trabajo de Windows compiló e instaló el juego, recorrió las seis ciudades sin ventana y comprobó la desinstalación. No se distribuyeron binarios. Quedan pendientes la partida interactiva en Windows, la tarjeta gráfica y Direct3D 12.

`tests/first_birthday.gd` inicia un embarazo en Casa Abril al controlar a Clara. Deja actuar a los residentes con autonomía, envejecimiento y dificultad normal. Recorre los tres días de embarazo y los 28 días del primer año sin saltar minutos ni rellenar las necesidades desde la prueba. Se guarda y recupera la partida al terminar los días 1, 6, 17, 25 y 31. En ambas ejecuciones Sol llegó a la primera infancia y pudo practicar los pasos tras la última recarga.

| Medida en la misma partida inicial | [Revisión 6e147a2](https://github.com/joseteee05/SIMS5/tree/6e147a277cc420a17b7e675b47c12d57019e946a) | Con aviso anticipado |
| --- | ---: | ---: |
| Minutos simulados | 44.640 | 44.640 |
| Cuidados autónomos completados | 261 | 277 |
| Mínimo del indicador de alimentación | 0 % | 9,28 % |
| Minutos con la alimentación a cero | 57 | 0 |
| Partidas recuperadas correctamente | 5 de 5 | 5 de 5 |

La prueba de seis días había terminado antes del primer fallo. En el recorrido largo, al final del día 17 se habían acumulado 17 minutos con alimentación a cero. La respuesta anticipada y la posibilidad de despertar a un adulto que dormía por su cuenta eliminaron esos intervalos en esta partida. Este resultado corresponde a los García en dificultad normal. Quedan por estudiar hogares con un solo adulto y las situaciones de varios menores a largo plazo.

`tests/care_priority.gd` cubre el inicio de la toma, la protección de órdenes manuales y colas con varias acciones, y el respeto al interruptor de autonomía. La batería de Linux ejecuta la prueba corta. Para repetir la comparación larga sobre el código actual se puede usar un perfil temporal vacío.

```bash
XDG_DATA_HOME="$(mktemp -d)" BRISA_TEST_PROFILE=isolated godot --headless --path game --quit-after 3 --script ../tests/first_birthday.gd
```

El control de Windows busca la marca `FIRST_BIRTHDAY_OK 44640` con `ZERO 0` al final de la línea. Las capturas de las secciones siguientes proceden de las revisiones en las que se introdujeron esas escenas.

### Adopciones en las tres dificultades

`tests/care_difficulty.gd` empieza en el hogar inicial de Greenvale con dos adultos y adopta a uno o dos recién nacidos. Cada prueba dura seis días completos, con autonomía y sin adelantar el reloj. Se mide el mínimo del indicador de alimentación entre los menores y cada uno de los minutos con el indicador vacío. El número de cuidados incluye todas las actividades de crianza completadas, también las de higiene, juego y descanso.

| Dificultad | Bebés | Cuidados por menor | Alimentación mínima | Minutos a cero |
| --- | ---: | --- | ---: | ---: |
| Relajado | 1 | 40 | 32,30 % | 0 |
| Relajado | 2 | 41 y 40 | 30,11 % | 0 |
| Normal | 1 | 60 | 27,76 % | 0 |
| Normal | 2 | 60 y 60 | 27,76 % | 0 |
| Difícil | 1 | 81 | 20,03 % | 0 |
| Difícil | 2 | 82 y 81 | 15,33 % | 0 |

Para repetir la prueba en Linux, ejecuta el comando siguiente. La salida completa contiene seis líneas con `EMPTY_MIN 0` y la marca final `CASES_OK 6`. Los resultados de la tabla proceden de una única partida inicial por configuración con el código de `bbe7dd8`.

```bash
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path game --quit-after 3 --script ../tests/care_difficulty.gd
```

## El legado de Inés

La [guía de juego](CONTROLES.md#testamento-y-despedida) describe cómo elegir heredero, reunir a la familia y evocar a un familiar de noche. Las [cuatro capturas](CAPTURAS.md#el-legado-de-inés) corresponden a una prueba visual distinta de la simulación larga.

### Una vida en Casa Abril

`tests/lifespan.gd` se ejecuta en una partida nueva. El reloj avanza hasta el nacimiento de Sol y luego recorre cada medianoche, saltando minutos rutinarios entre los cambios de día y de etapa. Las llamadas, el desplazamiento para casarse y los cumpleaños se procesan con la lógica del juego. En la primera ejecución se intentó elegir pareja en un minuto en que todos los candidatos estaban ocupados. La prueba ahora espera hasta que haya una persona disponible y usa llamadas para establecer la relación.

| Hito | Resultado observado |
| --- | --- |
| Infancia | Sol García nació en casa de Clara y pasó por recién nacido, bebé, primera infancia, infantil y adolescente. El control directo estuvo disponible a partir de los seis años. |
| Descendencia | A los 25 años, durante la etapa de joven adulto, Sol formó pareja y tuvo a Mar. Los colores de pelo, ojos y piel provenían de los progenitores. Se comprobaron los cinco parámetros faciales entre los valores de ambos. |
| Edad adulta y vejez | Sol atravesó las etapas de adulto y anciano. Falleció a los 88 años. El contador de días transcurridos marcaba 2.467. |
| Vivienda | La titularidad de Casa Abril pasó de Inés a Clara, de Clara a Sol y de Sol a Mar. Se comprobó el solar, la persona activa y la conservación de los ascendientes después de guardar y cargar. Los 100 hogares tenían titular vivo y sus miembros seguían en su hogar. |

El resultado esperado es `EIGHT_STAGES_OK GENETICS_OK DEEDS_OK 3 AGE 88 DAYS 2467 HEIR Mar García`. El ensayo valida las reglas en los instantes indicados. Queda pendiente simular todos los minutos de una vida, observar la economía a largo plazo y completar ese recorrido de forma interactiva en Windows.

### Casos de sucesión y animación

`tests/legacy.gd` comprueba la elección y revocación del testamento, la congelación de la edad, la huella de la pérdida en el ánimo, el alquiler y los gastos diarios sin duplicar el saldo. Si fallece un heredero antes de recibir la casa se anula la designación. También se ensayan la tutela de un bebé, la llegada de un nuevo residente cuando no quedan convivientes, el fin de las respuestas de móvil, el viaje que cancela una reunión y un nacimiento después de fallecer uno de los progenitores.

En la ceremonia se comprueban tres asistentes, la cancelación, la recuperación de la partida a mitad del acto y el cambio en afinidad. La prueba de interfaz recorre los botones del hogar y el árbol, verifica la pausa de la animación, las cinco velas y la aparición nocturna. Cancelar la visita deja disponible otra evocación. El personaje fallecido conserva su sitio en el árbol y queda fuera de los residentes controlables.

La batería completa de Linux `bash tools/test.sh` terminó con código 0 e incluye ambas pruebas. Para ejecutarlas por separado tras importar el proyecto con Godot 4.7.2 en Linux se puede usar un perfil temporal vacío.

```bash
XDG_DATA_HOME="$(mktemp -d)" BRISA_TEST_PROFILE=isolated godot --headless --path game --quit-after 600 --script ../tests/legacy.gd
XDG_DATA_HOME="$(mktemp -d)" BRISA_TEST_PROFILE=isolated godot --headless --path game --quit-after 3 --script ../tests/lifespan.gd
```

### Seis mapas de inicio

`tests/succession_worlds.gd` fuerza el último cumpleaños de los 100 titulares a la misma medianoche y designa de antemano al segundo residente de cada hogar. El ensayo se repite una vez por cada mapa de inicio. Después de guardar y cargar se comparan la persona titular, la persona activa, el saldo tras los gastos, el mundo, el solar y el historial de cada casa. Se obtuvieron las seis marcas `ESTATES_MAP_OK` y `ESTATES_TOTAL_OK 600`. Son 600 casos de prueba sobre la misma distribución base de hogares.

```bash
XDG_DATA_HOME="$(mktemp -d)" BRISA_TEST_PROFILE=isolated godot --headless --path game --quit-after 3 --script ../tests/succession_worlds.gd
```

### Instalación de la revisión con legado

La [revisión 6e147a2](https://github.com/joseteee05/SIMS5/tree/6e147a277cc420a17b7e675b47c12d57019e946a) superó [GitHub Actions en Linux y Windows Server 2025 x64](https://github.com/joseteee05/SIMS5/actions/runs/52351739860). En Windows se incluyeron el recorrido de las ocho etapas, los casos de sucesión, la instalación y las seis ciudades sin ventana. Para obtener las capturas se generó un instalador local con Godot 4.7.2 y NSIS y se probó en Wine. Su SHA-256 fue `af4e37d57a6fb642c967e747cd363bf0b19cc596008828de84c26486d8904e95`. El ejecutable de Windows x64 y los datos coincidieron con los exportados. En la instalación se capturaron cuatro imágenes de 1280 × 720 con OpenGL y llvmpipe. Apareció un aviso sobre el nivel de blanco SDR. El recorrido visual terminó con `LEGACY_OK`, `CLOSE_READY` y `SYNC_OK`. La prueba sin ventana devolvió seis marcas `CITY_OK`, `FIRST_DAY_WIN_OK` y `QA_OK`. Se desinstaló el juego y se verificó la retirada del ejecutable y sus datos. Esta prueba en software deja pendientes la GPU, Direct3D 12 y el rendimiento en Windows.

## Crianza en Greenvale

La prueba de crianza usa Godot 4.7.2 y la [revisión bb4be04](https://github.com/joseteee05/SIMS5/tree/bb4be04c8140391ff22b0c9cb57a26de175cebb9). [GitHub Actions](https://github.com/joseteee05/SIMS5/actions/runs/52349185283) superó los trabajos de Linux y Windows Server 2025 x64. En Windows se ejecutaron también las pruebas de crianza, los seis días de simulación, la exportación, la instalación, el recorrido sin ventana por las seis ciudades y la desinstalación. El [recorrido interactivo](CONTROLES.md#ampliar-la-familia-y-cuidar-a-un-bebé) empieza en Casa Abril.

| Prueba | Comprobación |
| --- | --- |
| Gestación y nacimiento | Se guardó la partida durante el embarazo y se recuperó la fecha prevista. Al nacer, el bebé apareció una vez en la familia. Sus rasgos continuos estaban entre los de ambos progenitores. |
| Adopción y viaje | Se adoptó con una sola persona adulta. Dos menores ocuparon posiciones distintas. Un cuidado realizado en otra ciudad persistió al volver a casa. |
| Crianza | Se comprobó el bloqueo de dos cuidadores a la vez, la carga con un cuidado empezado, la primera carcajada, la primera palabra, los pasos, el sueño y el paso al control directo a los seis años. Esta prueba acerca el reloj a cada cambio de etapa. |
| Animación | Se comprobó el movimiento del móvil, la subida a los brazos, la posición al pausar, el regreso a la cuna al cancelar y una distancia inferior a 1 mm entre el anclaje del biberón y el de la boca. |
| Ropa y pelo | Se probaron tres trimestres en 13 entradas de vestuario de los dos cuerpos. Los 39 ajustes conservan los huesos y dejan intacta la malla de origen. Se comprobaron los pesos de las puntas de la trenza en los cuatro modelos base. |
| Mascotas | La batería detectó que un juego con la mascota podía procesarse como cuidado de un bebé. Tras separar los campos se repitió la prueba con las seis especies y se añadió una casa con bebé y mascota. Cada acción modifica únicamente el vínculo o el cuidado previsto. |

La batería de Linux `bash tools/test.sh` terminó con código 0, incluida la prueba de crianza en un perfil aislado. La prueba prolongada se ejecuta por separado en Linux. Requiere un perfil temporal vacío para el guardado de prueba.

```bash
XDG_DATA_HOME="$(mktemp -d)" BRISA_TEST_PROFILE=isolated godot --headless --path game --quit-after 2 --script ../tests/first_week.gd
```

En la revisión `bb4be04` se simularon seis días completos, minuto a minuto y con autonomía. Durante los primeros 4.320 minutos se comprobó el trimestre en cada paso y se guardó y recuperó la partida. Sol nació en el minuto previsto. En los 4.320 minutos siguientes los adultos completaron 28 cuidados. La transición de recién nacido a bebé dejó 301 residentes en la partida. En esa revisión se obtuvieron `TERM_OK 4320 AUTONOMY_ON SAVE_OK` y `BABY_OK 4320 CARE_COUNT 28 MEMBERS 301`.

### Instalación y capturas de crianza

La exportación de Windows x64 se empaquetó con NSIS y se instaló en silencio bajo Wine. El ejecutable y los datos instalados coincidieron byte por byte con los exportados. La suma SHA-256 del instalador temporal fue `85942f8839ae23accdd7aebf4f2637f23a038588fac0c9febad956f8ec0f9e57`. Esta compilación interna queda fuera de las descargas públicas.

El juego instalado produjo [siete PNG de 1280 × 720](CAPTURAS.md#crianza-en-greenvale) y devolvió `NURSERY_OK`, `CLOSE_READY` y `SYNC_OK`. Se utilizó OpenGL de Mesa por software con llvmpipe. Wine indicó que no pudo consultar el nivel de blanco SDR. Una segunda ejecución sin ventana completó las seis ciudades, `FIRST_DAY_WIN_OK` y `QA_OK`. Tras desinstalar se comprobó la retirada del ejecutable y los datos. Falta medir el rendimiento y comprobar Direct3D 12 en un PC con Windows y tarjeta gráfica.

## Tres generaciones en Greenvale

La prueba de esta familia se hizo con Godot 4.7.2. La compilación de desarrollo es posterior a `514acff`. La revisión anterior del instalador conserva su contenido original.

| Comprobación | Resultado observado |
| --- | --- |
| Cumpleaños | Se verificaron los cambios al cumplir 13, 18, 35 y 67 años, el aviso para actualizar el modelo, la jubilación y el bloqueo de los cumpleaños al desactivar el envejecimiento. |
| Parentesco | Ada y Lara tienen dos progenitores y una abuela registrada. Los rasgos continuos están dentro del intervalo de los padres. Se comprobó el bloqueo de vínculos románticos entre parientes de hogares distintos. |
| Relato | Se guardó la partida a mitad del relato y se cargó de nuevo. Los dos diarios y los dos valores de afinidad cambiaron al terminar. Cancelar la segunda historia dejó un solo relato completado. |
| Marcha | Se cruzaron cuatro modelos con 8, 15, 26, 43 y 71 años. En el tramo recto de apoyo completo el tobillo izquierdo se desplazó menos de 1,2 cm y en el balanceo subió más de 4,6 cm respecto al apoyo. |
| Escena | Se probaron el botón de relato, la inclinación de las miradas, el movimiento de la mano, la pausa y la cancelación al caminar. El coche que tapaba al personaje volvió a verse al dejar el seguimiento. |

La ejecución completa de `bash tools/test.sh` en Linux terminó con código 0, incluidos `tests/generations.gd` en perfil aislado, las seis ciudades, los controles y la prueba de empaquetado. Se repitió la batería por separado tras agotar el espacio temporal durante una instalación concurrente y actualizar el guion de pruebas durante otra ejecución. Los cumpleaños se comprueban en el límite de cada etapa. Falta probar en una misma partida una vida completa desde el nacimiento hasta la sucesión.

### Ejecutable de prueba instalado

Se exportó para Windows x64 y se instaló el paquete NSIS bajo Wine. El ejecutable y el archivo de datos instalados coincidieron byte por byte con los exportados. La suma SHA-256 del instalador local de prueba fue `58590d32fe62b538fe4ab289ca38403b7ab6e4d2b22efc9284b2e2dcf372dcec`.

El ejecutable instalado generó [cuatro PNG de 1280 × 720](CAPTURAS.md#tres-generaciones-en-greenvale) y finalizó con `GENERATIONS_OK` y `SYNC_OK`. Se utilizó OpenGL de Mesa por software. El registro señaló la recompilación de un sombreador en caché y un aviso de Wine sobre el nivel de blanco SDR. La prueba sin ventana emitió seis marcas `CITY_OK`, `FIRST_DAY_WIN_OK` y `QA_OK`. Tras la desinstalación se verificó la retirada del ejecutable y de los datos. Quedan pendientes la prueba en Windows nativo y la revisión en una tarjeta gráfica con Direct3D 12.

## Revisión 514acff en Windows

[GitHub Actions](https://github.com/joseteee05/SIMS5/actions/runs/52249245149) compiló la [revisión 514acff](https://github.com/joseteee05/SIMS5/tree/514acff396b806e62818b83b6133546fe9c08edf) en Windows Server 2025 x64. El borrador de GitHub contiene el instalador sin firma digital, la suma del instalador y un ZIP. Para instalar desde el ZIP, usa **Extraer todo** y abre el EXE. Guarda antes una copia de las partidas.

| Archivo | SHA-256 |
| --- | --- |
| `SIMS5_Setup_Windows_514acff.exe` (379,1 MiB) | `a44eb6551a96a75352c2e769ef5d23547f37dd019918f60d56f86121acd1f40b` |
| `SIMS5_514acff.zip` | `65d1408dea8d681427f1c303cd3c3597ab69e647e239fe590800d97557c31ec3` |

La instalación silenciosa conservó el ejecutable y los datos exportados sin cambios. Se comprobó el acceso de compatibilidad. El juego instalado superó las pruebas sin ventana de las seis ciudades, el hogar, el armario, el invierno, la cámara, la cocina, las mascotas y la radio. La desinstalación conservó la pista personal y el marcador de partidas. Se extrajo el ZIP en Windows y se compararon los archivos. También se descargó el ZIP desde el borrador y se verificaron las huellas, la integridad del instalador y las descargas reanudables del servidor de prueba.

### Taxi y cierre del juego

Antes de exportar, se probaron 780 combinaciones de origen y destino en la red compartida de calles. Se verificaron cobros y saldos en las seis ciudades. La prueba de interfaz cubrió la cancelación sin cargo, el giro de las ruedas, la pausa, el guardado y la carga durante el viaje y la llegada al destino. En Linux se ejecutó `bash tools/test.sh` con código 0.

Al cerrar el juego se detiene el envío de fotogramas y se sincroniza el renderizado. En Linux con Mesa llvmpipe y `GALLIVM_PERF=nopt`, el ensayo de la calle a 560 × 315 y el de tormenta y niebla a 960 × 540 terminaron con código 0 usando Vulkan. Las [capturas del taxi](CAPTURAS.md#taxi-en-metropolis-bay) a 1440 × 810 se tomaron con OpenGL. Falta validar la salida gráfica, el cierre y el rendimiento en una GPU de Windows con Direct3D 12 o Vulkan, la salida de audio física, las actualizaciones y las partidas largas.

## Revisión 0b3c18e en Windows

[GitHub Actions](https://github.com/joseteee05/SIMS5/actions/runs/52246008253) probó las mallas de la [revisión 0b3c18e](https://github.com/joseteee05/SIMS5/tree/0b3c18ec0e1f72f9aeb4a20388ffcf9cde365de3) y exportó el juego en Windows Server 2025 x64. El instalador de prueba permanece en un borrador de GitHub con acceso restringido.

- Archivo sin firma digital `SIMS5_Setup_Windows_0b3c18e.exe` de 378,4 MiB
- SHA-256 `1899cafe5b4ee09f73324635b42fd73070e281446d3654f4fc1ede2236ec528f`

La instalación silenciosa coincidió con el ejecutable y los datos exportados. Se comprobó el destino del acceso de compatibilidad. El juego instalado superó las pruebas sin ventana de las seis ciudades, el hogar, el armario, el invierno, la cámara, la cocina, las mascotas y la radio. La desinstalación conservó la pista personal y el archivo de control de las partidas. Se verificaron la huella de la descarga y la integridad del instalador y el ZIP.

Quedan pendientes la prueba gráfica en Direct3D 12 y Vulkan con una GPU de Windows, la escucha con salida de sonido física, las actualizaciones y las partidas largas. En Linux se ejecutó `bash tools/test.sh` con código 0.

## Geometría de la calle

Se midió el segundo fotograma de Metropolis Bay a las 21:38 del día 1 con el mismo encuadre, lluvia, calidad alta y ventana de 960 × 540. Godot 4.7.2 registró las primitivas de la cámara principal y de la cámara reflejada. Los totales incluyen las sombras de las dos vistas. La referencia es la revisión `d881039`.

| Configuración | Vista principal | Reflejo | Sombras | Total |
| --- | ---: | ---: | ---: | ---: |
| OpenGL anterior | 1.963.975 | 1.577.718 | 8.597.538 | 12.139.231 |
| Vulkan anterior | 1.963.975 | 1.577.718 | 8.603.056 | 12.144.749 |
| OpenGL con los cambios | 718.496 | 352.886 | 0 | 1.071.382 |
| Vulkan con los cambios | 718.496 | 352.886 | 0 | 1.071.382 |

La geometría visible en ambas vistas disminuyó un 69,7 %. Al incluir las sombras, la reducción en esta toma llegó al 91,2 %. La tormenta deja la luz de la luna por debajo del umbral de las sombras direccionales. A mediodía vuelven a activarse. Los porcentajes miden primitivas de una escena concreta. La velocidad de fotogramas en Windows sigue sin medirse.

La [comparativa](CAPTURAS.md#tormenta-en-metropolis-bay) procede de Linux con Mesa llvmpipe 25.0.7. En Vulkan se usó `GALLIVM_PERF=nopt` para reducir el trabajo del compilador de sombreadores por software. El ajuste solo se aplicó al ensayo. OpenGL terminó con código 0, con el aviso de que el controlador no admite cambiar la sincronización vertical. En la primera prueba Vulkan con `--disable-vsync` se guardó la imagen y se registró `SYNC_OK`, pero el proceso quedó esperando y se interrumpió con código 143. Se repitió la escena con la sincronización vertical predeterminada. Se obtuvieron los mismos recuentos, pero el proceso siguió abierto tras `SYNC_OK` y alcanzó el límite de 310 segundos con código 124.

Las hojas del árbol pequeño pasan de 46.545 a 10.228 y 4.985 triángulos con la distancia. En el árbol de las islas pasan de 39.221 a 7.582 y 2.966. La prueba `scenery.gd` encontró 50 grupos de flores en Metropolis Bay. También comprobó el cambio de visibilidad al entrar en una vivienda, los niveles de detalle y la desactivación de sombras en calidad baja.

## Revisión 27428ca en Windows

[GitHub Actions](https://github.com/joseteee05/SIMS5/actions/runs/52178227771) compiló la [revisión 27428ca](https://github.com/joseteee05/SIMS5/tree/27428ca15b2b6c92cf3f67320cf67f662929962d) en Windows Server 2025 x64. La prueba instaló el paquete de manera silenciosa, cotejó los datos y el ejecutable, comprobó el acceso de compatibilidad y arrancó el juego sin ventana. Tras recorrer las seis ciudades, eligió **Pinewood → Invierno** desde la pantalla de nueva partida, confirmó el personaje y comprobó el calendario, el conjunto, la presencia de la bufanda y la previsión de nieve.

Se verificaron el recetario, las mascotas, el mobiliario y la radio con la pista de prueba local. La desinstalación conservó la pista personal y el archivo de control de las partidas. Los binarios quedan en un borrador de acceso restringido.

- Archivo interno `SIMS5_Setup_Windows_27428ca.exe` de 378,8 MiB
- SHA-256 `106eca87bc9dc7ffdcff486107c59f52651095bb91fbf95c85f342c04ea0500e`

La descarga desde el servidor privado coincidió byte a byte con el ejecutable del borrador de GitHub. Se verificaron los once archivos del instalador, la integridad del ZIP de respaldo y las peticiones parciales de ambos formatos.

La comprobación de Windows se hizo sin pantalla ni salida de audio física. La [serie del primer día](CAPTURAS.md#primer-día-de-invierno) se tomó en Linux con Godot 4.7.2 y OpenGL por software. El proveedor de vídeo recompiló un sombreador que no pudo recuperar de la caché. Los recorridos de OpenGL concluyeron con código 0. Quedan por probar Direct3D 12, los tiempos de fotograma en equipos reales y las sesiones prolongadas de Windows.

## Materiales de nieve y escena completa

En Linux con Mesa llvmpipe, la prueba aislada `tests/snow_materials.gd` terminó con código 0 en ambos renderizadores. Se promedió la luminancia de 400 muestras por material a 320 × 180.

| Renderizador | Asfalto, seco → nevado | Hierba, seca → nevada |
| --- | --- | --- |
| OpenGL, Compatibilidad | 0,396 → 0,659 | 0,544 → 0,633 |
| Vulkan, Forward+ | 0,404 → 0,680 | 0,557 → 0,652 |

El recorrido completo de tormenta y niebla de `tools/weather_forward.gd` con Vulkan por software a 960 × 540 agotó los 400 segundos sin guardar la primera imagen. Terminó con código 124. En la revisión 514acff el recorrido se completó con Vulkan por software. Falta repetirlo en una GPU física. La prueba de dos materiales solo comprueba que la cobertura modifica el color de las dos superficies.

## Tiempo y estaciones

Las comprobaciones de inicio recorren las 24 combinaciones de mundo y estación. Incluyen el cambio de estación, la recuperación de la fecha desde una partida guardada y la lectura del formato anterior. En la interfaz se prueba la cancelación, el paso por el editor y la coincidencia del pronóstico al comenzar en Pinewood.

La prueba `tests/weather.gd` comprueba 7.056 franjas de cuatro horas. Cubre seis ciudades durante un año de cada duración admitida, nueve condiciones, secado, exposición, refugio, viaje y recuperación de la previsión. `tests/controls.gd` abre el pronóstico, consulta las seis ciudades sin avanzar el reloj y comprueba la desconexión del reflejo plano al bajar la calidad. El recorrido gráfico produjo siete capturas con OpenGL por software. Falta probar estos cambios en Windows con aceleración gráfica. El instalador bf8203e corresponde a la revisión anterior.

La [compilación afc61ef](https://github.com/joseteee05/SIMS5/actions/runs/52177030729) superó las pruebas sin ventana de Windows y el recorrido de OpenGL por software en Linux. En Pinewood se registraron 0 mm antes de nevar, 10,4 mm a los 55 minutos, 55,9 mm a las tres horas y 39 minutos y 0 mm al terminar el recorrido. Los scripts de captura son `tools/snowfall.gd` y `tools/winter.gd`. Las pruebas de ropa verifican el anclaje de la bufanda, los cuatro modelos y la conservación de los conjuntos.

## Verificación de la revisión b01b20c en Windows

[Windows Server 2025 x64](https://github.com/joseteee05/SIMS5/actions/runs/52175593145) completó las pruebas de clima, armario y controles. Se exportó el juego, se creó el instalador con NSIS y se compararon los archivos instalados. Las pruebas sin ventana comprobaron las seis ciudades, el editor y la radio. Al desinstalar se conservaron el archivo de control de las partidas y el audio personal. Esta ejecución no publicó binarios ni midió el rendimiento gráfico. El flujo `verificar-juego.yml` se puede repetir desde GitHub Actions sobre la rama principal.

## Revisión bf8203e en Windows

El [trabajo de Windows Server 2025 x64](https://github.com/joseteee05/SIMS5/actions/runs/52134461746) instaló la [revisión bf8203e](https://github.com/joseteee05/SIMS5/tree/bf8203e6131e16de11c314570a084848849cc69d) y comparó los archivos instalados. Las pruebas incluyeron el acceso de compatibilidad, la carga de las seis ciudades, la edición de rostro, el armario y el selector de radio. Se probaron también la cocina, las mascotas, el mobiliario y la cámara.

Para comprobar una canción local se copió la pieza original Azotea en el perfil temporal con el nombre de prueba `radio_jazz_lounge__Noche azul.ogg`. El juego abrió Radio, volvió a leer los archivos y comprobó el avance de reproducción de esa pista desde la carpeta personal. La desinstalación preservó la huella de la canción y el archivo de prueba de las partidas. La prueba se ejecutó sin ventana y con salida de sonido simulada. Quedan pendientes la escucha y el rendimiento en un equipo con GPU física.

El instalador interno `SIMS5_Setup_Windows_bf8203e.exe` pesa 396 820 999 bytes. Su SHA-256 es `b8f4c6ebbfddebc65db81273c6ae8534fecbfbdf7d07358fcb5471d9a4feb1a8`. La copia descargada coincide con la [huella del borrador](prueba-bf8203e/SHA256-Windows.txt). La [guía](prueba-bf8203e/Guia.txt) acompaña al instalador en el ZIP privado. El instalador carece de firma digital.

## Música y radio en Linux

La batería `bash tools/test.sh` comprobó la rotación, la mezcla de dos pistas, los duplicados, los archivos truncados, el cambio de emisora y la lectura de la carpeta personal. El ensayo de exportación aislado incluyó dos pistas del proyecto y excluyó una del perfil privado. Un clic sobre el altavoz de un local permitió escuchar música y bailar. La [captura del selector](capturas/92-Radio.png) corresponde al motor en Linux con OpenGL por software.

## Editor y armario en Linux

La batería `bash tools/test.sh` incluye la compatibilidad con los modelos de 53 huesos, las mallas del vestuario, la recuperación de conjuntos, el arrastre de cinco rasgos, la cancelación del editor y las transiciones de asiento y cama. El recorrido `tools/looks.gd` acabó con `WARDROBE_SCENE_OK` y `SYNC_OK` en OpenGL por software. El instalador 0bfea17 es anterior a estos cambios.

## Revisión 0bfea17 en Windows

El [ensayo de Windows Server 2025 x64](https://github.com/joseteee05/SIMS5/actions/runs/51982229913) compiló el [código de esta revisión](https://github.com/joseteee05/SIMS5/tree/0bfea17fd111c8a44caed7d3422d5d7302fa7f70). Ejecutó el instalador en modo silencioso, comparó los archivos instalados, comprobó el acceso de compatibilidad y arrancó el juego sin ventana. Se exigieron los marcadores de las seis ciudades, mobiliario, cámara, editor, mascotas y cocina. Al desinstalar se conservaron los datos de prueba del perfil.

El instalador interno `SIMS5_Setup_Windows_0bfea17.exe` pesa 384 788 703 bytes y su SHA-256 es `685d5f94392f9a23ff9a60e47cf35171696057b1b964bb7e81ea7535ceeda910`. La copia descargada coincide con la huella registrada en GitHub. Permanece en un borrador de acceso restringido, sin firma digital. Falta validar Direct3D 12 en un equipo Windows con GPU física.

Se contrastaron la [huella del instalador](prueba-0bfea17/SHA256-Windows.txt) y el archivo incluido en el ZIP junto con la [guía](prueba-0bfea17/Guia.txt). El ejecutable y los datos extraídos del instalador produjeron [cuatro imágenes](CAPTURAS.md#ejecutable-de-windows-0bfea17) con Wine, Mesa y OpenGL por software. El controlador de la pantalla virtual no pudo consultar el nivel de blanco SDR. El recorrido terminó con las cuatro confirmaciones de captura y `SYNC_OK`. Se utilizó un controlador de audio sin salida.

## Pruebas de interior

- `tests/domestic.gd` ejercita diez tipos de mueble en las seis ciudades, selección de piezas giradas, reserva simultánea, rechazo de una plaza ya ocupada, corte de paso, rodeo de un tabique, protección durante la construcción y recuperación desde una partida a mitad del recorrido. Revisa las articulaciones de cuatro modelos a dos escalas de edad.
- El modo `--qa` hace clic en el suelo, una cama y un escritorio. Comprueba los dos lados ocupados y después vacíos, la separación de cuerpos, el encendido del portátil y su apagado al cancelar. Emite `FURNITURE_INTERACTION_OK` tras superar esas comprobaciones.
- El modo `--living` captura la escena en tiempo real para revisar las siluetas y la posición de las manos. Una imagen estática no permite medir la fluidez de las transiciones ni el rendimiento de Direct3D 12.

## Alcance

La simulación, los archivos y los escenarios se comprobaron con Godot 4.7.2. Se ejecutó `bash tools/test.sh` tanto en el directorio de trabajo como en una copia de los archivos de Git con los recursos importados localmente. Las dos ejecuciones terminaron con `SIM OK`, `NEEDS_OK` y `QA_OK` sin mensajes de error del motor. El detalle de lo que comprueba cada prueba figura en las [notas técnicas](TECNICA.md).

La primera importación de la copia detectó dos campos de metadatos HDR que Godot ignora. Se conservaron como comentarios. Se verificó que los bytes de la textura procesada por el motor coincidieran con los de la compilación ya probada.

## Instalador 9e9aeab

La [ejecución en Windows Server 2025](https://github.com/joseteee05/SIMS5/actions/runs/51893551876) compiló la [revisión 9e9aeab](https://github.com/joseteee05/SIMS5/tree/9e9aeab52738a08730c8d8030a73518d4675f311) y verificó la instalación silenciosa, los archivos, el acceso Compatibilidad, seis ciudades, cámara, editor, recetario y adopción sin ventana. La desinstalación retiró el acceso y conservó el marcador en partidas. El archivo `SIMS5_Setup_Windows_9e9aeab.exe` ocupa 384 759 216 bytes. Consulta la [huella SHA-256](prueba-9e9aeab/SHA256-Windows.txt) y la [guía de instalación](prueba-9e9aeab/Guia.txt).

Tras descargar el instalador y comprobar su huella se extrajeron `SIMS5.exe` y `SIMS5.pck`. El recorrido `--daily` bajo Wine de 64 bits, OpenGL 4.5 y Mesa por software produjo [tres imágenes](CAPTURAS.md) y registró `COOKING_SCENE_OK`, `CLOSE_READY` y `SYNC_OK`. El proceso terminó con código 0. Wine informó de que no pudo leer el nivel de blanco SDR. Durante este recorrido se usó audio simulado. Falta validar la salida gráfica y de sonido en equipos físicos con Windows.

## Instalador dc5655c

El [flujo de Windows Server 2025](https://github.com/joseteee05/SIMS5/actions/runs/51892481328) completó la compilación, instalación, comparación de los archivos instalados, revisión del acceso Compatibilidad y ejecución sin ventana de los seis mundos, recetario, adopción, cámara y editor. Al desinstalar se retiró el acceso y se conservó el marcador en partidas. Se verificaron la [huella del instalador](prueba-dc5655c/SHA256-Windows.txt) y la [guía de instalación](prueba-dc5655c/Guia.txt).

Bajo Wine el ejecutable arrancó en el menú normal al intentar utilizar un guion externo. Se probaron con ratón y teclado la partida nueva, la confirmación del personaje, el recetario y el viaje a la cocina. Se observó una advertencia de Wine sobre el nivel de blanco SDR. La prueba terminó por límite de tiempo y no acredita el cierre del juego. A 12× el tiempo de cocina incluía la entrada en casa y la cámara atravesaba ramas y paredes.

## Regresión de cámara y cocina

La prueba `tests/controls.gd` utiliza un perfil aislado. Comprueba el giro de objetos, el recetario, la cámara situada entre una pared y su objetivo, el ocultamiento y la recuperación de árboles, el regreso desde el modo foto y los ajustes de volumen y calidad. Para cada velocidad de juego, la receta de cinco minutos debe mantener toda su duración durante la entrada en casa, mostrar utensilios en la posición de uso y terminar con una ración en la nevera.

## Instalador 5f786fd

El archivo de prueba `SIMS5_Setup.exe` ocupa 384 619 795 bytes. Hay una [guía de instalación](prueba-5f786fd/Guia.txt) y una [huella SHA-256](prueba-5f786fd/SHA256.txt). El instalador carece de firma digital.

Se verificaron dos instalaciones silenciosas con Wine de 64 bits, una en una carpeta elegida y otra en la ruta predeterminada. Se compararon el ejecutable y los datos con los archivos exportados. Se encontraron los accesos del escritorio y del menú Inicio, incluido el acceso Vulkan. Tras desinstalar la primera copia, el archivo de control seguía en la carpeta de partidas.

El ejecutable instalado pasó las comprobaciones de las seis ciudades y del mezclador con audio simulado. Los dos arranques breves terminaron correctamente. El primer intento del recorrido gráfico de interfaz se interrumpió al ejecutar otras pruebas en paralelo. Se repitió en solitario con Vulkan por software. Produjo [nueve capturas](CAPTURAS.md#interfaz-de-la-compilación-5f786fd) y registró `CLOSE_REQUEST`, `CLOSE_READY` y `SYNC_OK`, pero el proceso permaneció abierto. Se agotó el límite de 500 segundos y se detuvo con código 124. Sigue pendiente el diagnóstico del cierre.

## Resultados acumulados

| Verificación | Resultado |
| --- | --- |
| Navegación exterior | Se encontró camino en 2.280 pares ordenados de puertas y en las dos rutas de playa |
| Sistemas de simulación | Pasaron las comprobaciones de 30 profesiones, 20 negocios, 13 titulaciones, 23 habilidades, 6 especies de mascota, relaciones y necesidades |
| Recuperación de partida | Se pudo cargar el respaldo después de truncar el archivo de prueba |
| Integración de la escena | Se generaron las seis ciudades y se comprobaron la compra, el reembolso y la repetición de una colocación en cada una |
| Mobiliario | Se verificaron 48 artículos, límites, superficies de apoyo, solapamientos, rotación y operaciones de compra y devolución |
| Cuatro modelos | Se comprobaron nueve controles de forma por modelo, parpadeo y asignación del iris y la córnea transparente |
| Editor y cámara | Se probaron la edición y cancelación, la confirmación de los cambios y la recuperación de la cámara después de hacer ajustes |
| Móvil | Se comprobaron los límites del ahorro, la respuesta tras recargar, el efecto diario sobre relaciones y la reacción única a cada publicación |
| Audio | FFmpeg decodificó los tres temas instrumentales cortos y el clic en formato Vorbis estéreo. El mezclador inició y avanzó en los tres temas y reprodujo el clic con salida de audio simulada en Linux y en el ejecutable instalado |
| Instalador x64 | Se instaló en modo silencioso en un prefijo de Wine. Se compararon el ejecutable y el paquete instalados byte a byte con los exportados |
| Ejecutable instalado | El modo de pruebas sin ventana pasó en las seis ciudades. El recorrido gráfico produjo cuatro PNG de 1440 × 810 y terminó con código 0 con `--disable-vsync -- --tour`. En otra instalación, `--home` produjo seis PNG de la vivienda y la decoración |
| Desinstalación | Se retiraron el ejecutable y el paquete. Sobrevivió un archivo de control colocado en la carpeta de partidas |

## Cierre y compatibilidad

Tras liberar cachés de materiales y sincronizar el renderizado al salir, las dos pruebas que antes se bloqueaban en Wine terminaron con código 0. Se comprobó el arranque normal con `--quit-after 3` y la selección explícita de Vulkan con `--quit-after 6`. La prueba de instalación de la vivienda también completó la desinstalación.

## Cierre de la serie de rostros

En Linux con el renderizador Vulkan por software se capturaron las cuatro vistas de `--faces` con `--disable-vsync`. En una ejecución se registraron `CLOSE_REQUEST`, `CLOSE_READY` y `SYNC_OK` y el proceso siguió esperando tras la sincronización. Se terminó el proceso de prueba y se abrió una investigación independiente de los dos arranques breves del ejecutable instalado. La existencia de los PNG solo acredita los fotogramas capturados.

## Recetario, animales y ajustes

La batería de `tools/test.sh` incluye 150 preparaciones con comprobación del coste, compra, cancelación, calidad, caducidad y carga de una partida en curso. También simula cuidados y consultas para las seis especies y el nacimiento de una cría con una plaza reservada. Se comprueba que las preferencias admiten valores válidos y descartan niveles fuera de rango. El ensayo de integración abre los paneles de cocina, dirige al personaje hasta los fogones y adopta una mascota.

Las pruebas de capturas con OpenGL por software en Linux terminaron con cierre normal. Durante estas pruebas se corrigieron el encuadre de la mascota y la posición del brazo al cocinar. El modo Compatibilidad desactiva el desenfoque de lente.

En el [ensayo de Windows de la revisión 4f90392](https://github.com/joseteee05/SIMS5/actions/runs/51444766809), el instalador se ejecutó en Windows Server 2025 y se verificaron los archivos, las seis ciudades sin ventana y la desinstalación con un marcador en partidas.

## Pendiente

El equipo de pruebas gráficas es Linux con Wine y Mesa llvmpipe. Direct3D 12 rechazó la inicialización al no encontrar un modelo de sombreado compatible entre 6.0 y 6.6. Se activó Vulkan por software. Las imágenes de la [galería](CAPTURAS.md) permiten revisar la escena con ese renderizador. Queda por comprobar Direct3D 12 en Windows con aceleración por hardware.

Falta probar el cierre desde la interfaz, el movimiento manual, el audio por altavoces y el rendimiento en Windows nativo. Ninguna de estas comprobaciones certifica la versión 1.0.
