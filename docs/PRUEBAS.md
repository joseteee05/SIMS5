# Comprobaciones de la compilación interna

## Alcance

La simulación, los archivos y los escenarios se comprobaron con Godot 4.7.2. Se ejecutó `bash tools/test.sh` tanto en el directorio de trabajo como en una copia de los archivos de Git con los recursos importados localmente. Las dos ejecuciones terminaron con `SIM OK`, `NEEDS_OK` y `QA_OK` sin mensajes de error del motor. El detalle de lo que comprueba cada prueba figura en las [notas técnicas](TECNICA.md).

La primera importación de la copia detectó dos campos de metadatos HDR que Godot ignora. Se conservaron como comentarios. Se verificó que los bytes de la textura procesada por el motor coincidieran con los de la compilación ya probada.

## Resultados

| Verificación | Resultado |
| --- | --- |
| Navegación exterior | Se encontró camino en 2.280 pares ordenados de puertas y en las dos rutas de playa |
| Sistemas de simulación | Pasaron las comprobaciones de 30 profesiones, 20 negocios, 13 titulaciones, 23 habilidades, 6 especies de mascota, relaciones y necesidades |
| Recuperación de partida | Se pudo cargar el respaldo después de truncar el archivo de prueba |
| Integración de la escena | Se generaron las seis ciudades y se comprobaron la compra, el reembolso y la repetición de una colocación en cada una |
| Audio | FFmpeg decodificó los tres temas instrumentales cortos y el clic en formato Vorbis estéreo. La prueba gráfica utilizó salida de audio simulada |
| Instalador x64 | Se instaló en modo silencioso en un prefijo de Wine. Se compararon el ejecutable y el paquete instalados byte a byte con los exportados |
| Ejecutable instalado | El modo de pruebas sin ventana pasó en las seis ciudades. El recorrido gráfico produjo cuatro PNG de 1440 × 810 y terminó con código 0 con `--disable-vsync -- --tour` |
| Desinstalación | Se retiraron el ejecutable y el paquete. Sobrevivió un archivo de control colocado en la carpeta de partidas |

## Incidencias abiertas

El equipo de pruebas es Linux con Wine y Mesa llvmpipe. Direct3D 12 rechazó la inicialización al no encontrar un modelo de sombreado compatible entre 6.0 y 6.6. Se activó Vulkan por software. Las imágenes de la [galería](CAPTURAS.md) permiten revisar la escena con ese renderizador. Queda por comprobar Direct3D 12 en Windows con aceleración por hardware.

La prueba de arranque y cierre forzado al cabo de tres o seis fotogramas mediante `--quit-after` se bloqueó en Wine. También ocurrió al solicitar Vulkan directamente. El recorrido que captura imágenes y solicita el cierre desde el juego sí terminó. Sigue pendiente aislar la causa y comprobar el cierre desde la interfaz, el movimiento manual y el rendimiento en Windows nativo. Ninguna de estas comprobaciones certifica la versión 1.0.
