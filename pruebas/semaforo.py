"""Junta los resultados de la corrida en la tabla de los 10 puntos. Lo que no se pudo comprobar cuenta como rojo.
Uso: python3 pruebas/semaforo.py <carpeta con criticas-*/>"""
import json
import re
import sys
from pathlib import Path

PUNTOS = [
    (1, "La app abre sin cerrarse", "smoke"),
    (2, "Exportar da un video completo (1080p y 4K a 60)", "motor"),
    (3, "Imagen y sonido van juntos en el video exportado", "motor"),
    (4, "La letra entra y sale a tiempo en el video exportado", "motor"),
    (5, "Si sales mientras exporta, sigue viva y avisa", "exportar"),
    (6, "No se pierde trabajo si la app se cierra de golpe", "guardar"),
    (7, "Cortar y poner letra al ritmo", "comodidad"),
    (8, "Las transiciones de proyectos viejos se ven", "transicion"),
    (9, "Un lyric con 230 textos no congela la app", "muchos"),
    (10, "La nube no pisa ni pierde nada", "amigable"),
]


def app(folder, n, scenario):
    """(estado, nota) de un punto de la app, o de los que mide pruebas/exportar_motor.py."""
    if scenario == "motor":
        found = list((folder / "criticas-motor").rglob("exportar.json"))
        got = json.loads(found[0].read_text()).get(str(n)) if found else None
        return got, {True: "", False: "falló", None: "no se pudo comprobar: no se exportó"}[got]
    found = list((folder / f"criticas-{scenario}").rglob("resultado.json"))
    if not found:
        return None, "no se pudo comprobar: la prueba no llegó al final"
    r = json.loads(found[0].read_text())
    if r["cierre"]:
        return False, "la app se cerró sola"
    # un escenario con varios puntos dice cuál pasó; si se detuvo antes de medir uno, ese no está comprobado
    points = r["puntos"]
    if points:
        got = points.get(str(n))
        return got, {True: "", False: "falló", None: "no se pudo comprobar: la prueba se detuvo antes"}[got]
    return r["ok"], "" if r["ok"] else "falló"


def motor(folder):
    found = list((folder / "criticas-motor").rglob("motor.txt"))
    text = found[0].read_text() if found else ""
    results = re.findall(r"^test result: (\w+)\. (\d+) passed; (\d+) failed", text, re.M)
    if not results:
        return None, "no se pudo comprobar: el motor no compiló o la prueba no arrancó"
    good, bad = sum(int(r[1]) for r in results), sum(int(r[2]) for r in results)
    names = sorted(set(re.findall(r"^test (\S+) \.\.\. FAILED", text, re.M)))
    broken = bad or any(r[0] != "ok" for r in results) or re.search(r"^error(\[|:)", text, re.M)
    return not broken, f"{good} pasan, {bad} fallan" + (": " + ", ".join(names[:8]) if names else "")


def main(folder):
    rows = [(str(n), what, *app(folder, n, scenario)) for n, what, scenario in PUNTOS]
    rows.append(("Motor", "Pruebas internas del motor", *motor(folder)))
    print("## Las 10 cosas que no pueden fallar\n\n| # | Qué | Estado | Nota |\n|---|---|---|---|")
    for n, what, ok, note in rows:
        print(f"| {n} | {what} | {'🟢 Bien' if ok else '🔴 Sin comprobar' if ok is None else '🔴 Mal'} | {note} |")
    red = [r[0] for r in rows if not r[2]]
    print(f"\n**{'Todo en verde.' if not red else 'En rojo: ' + ', '.join(red) + '. Así no se publica.'}**")
    print("\nFalta siempre la parte del celular real: ver «Solo en tu celular» en pruebas/TABLA.md.")
    return 1 if red else 0


if __name__ == "__main__":
    sys.exit(main(Path(sys.argv[1])))
