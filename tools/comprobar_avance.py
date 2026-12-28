"""Comprueba la aritmética de REQUISITOS.md. La valoración funcional es manual."""
import re
from collections import Counter
from pathlib import Path


def comprobar(texto):
    resumen, tabla = texto.split("## Revisión por apartado", 1)
    tabla = tabla.split("## Auditoría del contenido inicial", 1)[0]
    puntos = (0, 10, 25, 50, 75, 100)
    filas = re.findall(r"^\| (\d+) \| (\d+) \| (.+?) \| (.+?) \| (.+?) \|$", tabla, re.M)
    if [int(fila[0]) for fila in filas] != list(range(1, 44)):
        raise ValueError("Se requieren los 43 apartados en orden, sin saltos ni duplicados.")
    notas = [int(fila[1]) for fila in filas]
    if set(notas).difference(puntos):
        raise ValueError("Hay puntuaciones fuera de la escala.")
    histograma = Counter(notas)
    cantidades = re.findall(r"^\| (\d+) \| [^|]+ \| (\d+) \|$", resumen, re.M)
    if [(int(n), int(c)) for n, c in cantidades] != [(n, histograma[n]) for n in puntos]:
        raise ValueError(f"El reparto de apartados no coincide con la tabla {histograma}.")
    porcentaje = f"{sum(notas) / len(notas):.1f}".replace(".", ",")
    resultado = f"{sum(notas)} puntos de 4.300 posibles ({porcentaje} %)"
    if resultado not in resumen:
        raise ValueError(f"El resumen debe reflejar {resultado}.")
    return resultado


if __name__ == "__main__":
    ruta = Path(__file__).resolve().parents[1] / "docs" / "REQUISITOS.md"
    print(comprobar(ruta.read_text(encoding="utf-8")))
