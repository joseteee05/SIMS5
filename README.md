# SIMS 5 · nombre provisional

Simulador independiente de vida en 3D para Windows x64, en desarrollo interno. El proyecto es original y carece de afiliación con Electronic Arts o Maxis. La versión 1.0 sigue pendiente. Las partidas se guardan en el equipo de cada jugador.

**[Descargar el instalador para Windows x64](Instalador/README.md)** · [Primeras palabras en Greenvale](docs/CAPTURAS.md#primeras-palabras) · Prueba interna `f278531` con acceso restringido.

El programa usa Godot 4.7.2 con Forward+. En Windows se solicita Direct3D 12 con Vulkan como alternativa. El menú Inicio ofrece también **Compatibilidad** con OpenGL.

En una partida nueva de **Greenvale**, abre **Hogar → Conocer a los García**. Puedes [contarle una historia a Lara](docs/CONTROLES.md#tres-generaciones-en-greenvale) y ver cómo queda en el diario de las dos. Consulta las [cuatro capturas del ejecutable instalado](docs/CAPTURAS.md#tres-generaciones-en-greenvale). Esta familia se añadió después del instalador de prueba de la revisión `514acff`.

Para [celebrar el cumpleaños de Lara](docs/CONTROLES.md#visitas-y-cumpleaños), controla a Clara y elige **Hogar → Reunión familiar** el día 15. Invita a Lara, Inés y Leo a Casa Abril. En cualquier otro día puedes organizar una merienda o visitar a Leo en Casa Jacaranda. [Ver las cinco capturas del juego instalado](docs/CAPTURAS.md#el-cumpleaños-de-lara).

Para [ampliar la familia](docs/CONTROLES.md#ampliar-la-familia-y-cuidar-a-un-bebé), controla a Clara García y elige **Hogar → Crianza → Ampliar familia**. Puedes iniciar un embarazo con Leo o adoptar. El bebé aparece en el árbol familiar y tiene su propia zona de cuidados en la vivienda. [Ver el embarazo, la cuna y los primeros pasos](docs/CAPTURAS.md#crianza-en-greenvale).

En el código posterior a la prueba `f278531`, puedes [planificar la vuelta a casa](docs/CONTROLES.md#la-llegada-de-sol) para recibir al bebé en brazos. [Ver la cuna y la primera bienvenida de Sol](docs/CAPTURAS.md#la-llegada-de-sol).

Para elegir la primera palabra de un pequeño de uno a cinco años, entra en **Hogar → Crianza → Enseñar palabras**. Clara muestra la tarjeta y Sol intenta repetir la palabra. El árbol familiar recuerda quién se la enseñó. [Cómo pasar la palabra de una generación a otra](docs/CONTROLES.md#primeras-palabras) · [Cinco capturas de la lección](docs/CAPTURAS.md#primeras-palabras).

Tras practicar los primeros pasos, los pequeños pueden cruzar la habitación para dar un abrazo a un adulto del hogar. En **Hogar → Crianza**, elige al pequeño y pulsa **Ven a darme un abrazo**. [Cómo jugar](docs/CONTROLES.md#el-primer-abrazo) · [Ver a Sol y Clara en Casa Abril](docs/CAPTURAS.md#el-primer-abrazo).

Desde el primer cumpleaños hasta los cinco años, abre **Hogar → Crianza**, elige al pequeño y pulsa **Leer antes de dormir**. El [cuento de la familia](docs/CONTROLES.md#leer-antes-de-dormir) puede pasar a la siguiente generación. [Ver la lectura y la siesta](docs/CAPTURAS.md#la-luna-y-el-faro).

En **Hogar → Legado**, la persona titular puede nombrar heredero a otro miembro del hogar. El [recorrido de Casa Abril](docs/CONTROLES.md#testamento-y-despedida) incluye la despedida de Inés y una visita nocturna. Consulta las [capturas del juego instalado](docs/CAPTURAS.md#el-legado-de-inés) y la [prueba de las ocho etapas](docs/PRUEBAS.md#el-legado-de-inés).

En **Hogar → Ver vivienda**, pulsa sobre el suelo para caminar o elige una plaza en el sofá, una cama o el escritorio. Abre el recetario con **R** o selecciona **Hogar → Mascotas → Refugio** para adoptar. Consulta las [capturas recientes](docs/CAPTURAS.md) y la [guía de controles](docs/CONTROLES.md).

La [revisión 514acff](docs/PRUEBAS.md#revisión-514acff-en-windows) permite pedir un taxi en las seis ciudades. Para probarlo en Metropolis Bay, elige **Mapa → Casa Azul → Pedir taxi**. [GitHub Actions](https://github.com/joseteee05/SIMS5/actions/runs/52249245149) comprobó la instalación, el recorrido de seis ciudades sin ventana, la desinstalación y la extracción del ZIP en Windows Server 2025 x64. Ambos formatos del instalador de prueba se conservan en un borrador de acceso restringido.

Para probar una canción propia en el código actual, abre **Menú → Radio → Abrir carpeta**, copia el archivo OGG Vorbis, pulsa **Actualizar** y elige **Mis temas**. Los archivos personales permanecen en el equipo. Para proponer una canción que se incluya en el juego consulta la [guía de música](musica/README.md).

En **Nueva partida**, selecciona **Pinewood → Invierno → Jugar en este mundo** para empezar con nieve. Pulsa el icono del tiempo junto al reloj para consultar el espesor de la nieve, el pronóstico de cinco días y las opciones de ropa.

## Documentación

- [Galería de capturas del motor](docs/CAPTURAS.md)
- [Avance estimado y revisión de los 43 apartados](docs/REQUISITOS.md#avance-estimado)
- [Estado del proyecto y contenido pendiente](docs/ESTADO.md)
- [Controles y partidas](docs/CONTROLES.md)
- [Arquitectura, compilación y pruebas](docs/TECNICA.md)
- [Resultados y limitaciones de las pruebas](docs/PRUEBAS.md)
- [Créditos y licencias](docs/CREDITOS.md)
- [Registro de cambios](CHANGELOG.md)

## Desarrollo

El proyecto se abre con `game/project.godot`. La escena de entrada es `game/main.tscn`. Los recursos necesarios para abrirla se incluyen en el árbol de trabajo. Para ejecutar la batería de pruebas desde Linux se utiliza `bash tools/test.sh`. La exportación interna se realiza con `bash tools/build.sh`, las plantillas oficiales de Godot y NSIS.

El repositorio contiene el código de desarrollo. La entrega del videojuego se reserva para la versión completa, tras verificar los requisitos funcionales, el rendimiento, el instalador y el funcionamiento en Windows.
