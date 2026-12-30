"""Lo que hace más cómodo editar: la barra de corte rápido, letra al ritmo, copiar y pegar estilo, otro igual, ir de
corte en corte en Transiciones, filtros sobre todo el video y la vista rápida. Cada cosa se comprueba en el proyecto
guardado, no solo en la pantalla."""
import json
import time

import transicion
from device import PKG, dump, scroll_tap, sh
from explore import attempt
from marco import must

FAILED = []


def check(ok, what):
    """Como must, pero sigue: así una sola corrida dice todo lo que falta."""
    print(("BIEN: " if ok else "MAL: ") + what)
    if not ok:
        FAILED.append(what)


def saved():
    time.sleep(5)
    raw = json.loads(sh("adb", "shell", "cat", f"{transicion.ROOT}/concat.json"))
    line = next((t for t in raw.get("timelines", []) if t.get("clips")), raw)
    return line["clips"]


def main(clips):
    return sorted((c for c in clips if c["kind"] == "video"), key=lambda c: c["start"])


def words(clips, start):
    return sorted((c for c in clips if c["kind"] == "text" and c["text"]["content"].lower().startswith(start)), key=lambda c: c["start"])


def seconds(d):
    for t in d.texts():
        head = t.split("/")[0].strip()
        if len(head) >= 5 and head[2] == ":" and head[:2].isdigit() and head[3:5].isdigit():
            return int(head[:2]) * 60 + int(head[3:5])
    return None


def run(d):
    d.launch()
    sh("adb", "shell", "am", "force-stop", PKG)
    transicion.install()
    d.launch()
    if not d.find("Prueba de cortes"):
        d.tap_text("Proyectos", exact=True)
        time.sleep(2)
    d.tap_text("Prueba de cortes")
    time.sleep(8)
    dump(d, "editor")
    for label in ("Corte anterior", "1 cuadro atrás", "Quitar antes", "Cortar aquí", "Quitar después", "1 cuadro adelante", "Corte siguiente"):
        check(d.find(label, exact=True) is not None, f"la barra tiene «{label}»")

    # ---- cortar sin elegir nada
    before = main(saved())
    total = sum(c["duration"] for c in before)
    d.tap_text("Corte siguiente", exact=True)
    time.sleep(1)
    check(seconds(d) == 3, f"Corte siguiente llega al segundo 3 (está en {seconds(d)})")
    d.tap_text("Cortar aquí", exact=True)
    d.shot("aqui-ya-hay-corte")
    check(len(main(saved())) == len(before), "sobre un corte no corta otra vez")
    transicion.move(d, 1.0)
    d.tap_text("Cortar aquí", exact=True)
    cut = main(saved())
    d.shot("cortado")
    check(len(cut) == len(before) + 1, f"Cortar aquí parte la toma ({len(before)} -> {len(cut)})")
    place = cut[2]["start"]
    d.tap_text("Corte siguiente", exact=True)
    d.tap_text("Corte anterior", exact=True)
    for _ in range(3):
        d.tap_text("1 cuadro adelante", exact=True)
    d.tap_text("Quitar antes", exact=True)
    less = main(saved())
    gone = sum(c["duration"] for c in cut) - sum(c["duration"] for c in less)
    check(abs(gone - 0.1) < 0.034, f"tres cuadros y Quitar antes quitan 0.1 s (quitó {gone:.3f}, desde {place:.2f})")
    transicion.move(d, 0.8)
    d.tap_text("Quitar después", exact=True)
    after = main(saved())
    d.shot("recortado")
    check(sum(c["duration"] for c in after) < sum(c["duration"] for c in less) - 0.3, "Quitar después recorta el final de la toma")
    for a, b in zip(after, after[1:]):
        check(abs(a["start"] + a["duration"] - b["start"]) < 0.002, "las tomas siguen pegadas")
    print("TOTAL", total, "->", sum(c["duration"] for c in after))

    # ---- letra al ritmo
    for _ in range(9):
        d.tap_text("Corte anterior", exact=True)
    d.tap_text("Texto", exact=True)
    time.sleep(1)
    d.tap_text("Letra al ritmo")
    time.sleep(2)
    dump(d, "ritmo-vacio")
    d.tap_text("Escribir la letra")
    time.sleep(2)
    for i, line in enumerate(("[Coro]", "PRUEBA UNO", "PRUEBA DOS", "PRUEBA TRES")):
        if i:
            d.key("KEYCODE_ENTER")
        d.type(line.replace("[", "\\[").replace("]", "\\]"))
    time.sleep(1)
    dump(d, "ritmo-escrito")
    d.tap_text("Done", exact=True)
    time.sleep(2)
    dump(d, "ritmo-listo")
    check(d.find("3 frases listas") is not None, "cuenta 3 frases y no el renglón de corchetes")
    d.tap_text("Empezar", exact=True)
    time.sleep(1.5)
    # el botón es grande: se toca siempre en el mismo lugar, sin buscarlo
    big = d.find("Toca justo cuando empiece")
    must(big is not None, "aparece el botón grande")
    x, y = big.centre
    sh("adb", "shell", "input", "tap", str(x), str(y))
    time.sleep(1.2)
    sh("adb", "shell", "input", "tap", str(x), str(y))
    time.sleep(1.0)
    dump(d, "ritmo-tocando")
    sh("adb", "shell", "input", "tap", str(x), str(y))
    time.sleep(1.0)
    dump(d, "ritmo-todas")
    d.tap_text("Ya están todas")
    time.sleep(6)
    dump(d, "ritmo-puesto")
    put = words(saved(), "prueba")
    print("FRASES", [(c["text"]["content"], round(c["start"], 2), round(c["duration"], 2)) for c in put])
    check([c["text"]["content"] for c in put] == ["PRUEBA UNO", "PRUEBA DOS", "PRUEBA TRES"], "las tres frases quedaron en orden")
    check(all(a["start"] + a["duration"] <= b["start"] + 0.001 for a, b in zip(put, put[1:])), "ninguna frase se encima")
    like = words(saved(), "cositas")[0]
    check(bool(put) and all(abs(c["text"]["fontSize"] - like["text"]["fontSize"]) < 1e-4 and abs(c["offsetY"] - like["offsetY"]) < 1e-3 for c in put),
          "llevan el estilo y el lugar de los textos del proyecto")

    # ---- otro igual, copiar y pegar estilo
    d.key("KEYCODE_BACK")
    time.sleep(1)
    for _ in range(9):
        d.tap_text("Corte anterior", exact=True)
    first = put[0]["start"] if put else 0.5
    transicion.move(d, first + 0.4)
    lanes = transicion.lanes(d, "carriles")
    texts = [y for k, y in lanes if k == "texto"]
    picked = False
    for y in texts:
        d.tap(545, y + 35)
        time.sleep(1.5)
        if attempt(d, "copiar", lambda: scroll_tap(d, "Copiar estilo")):
            picked = True
            break
    dump(d, "elegido")
    check(picked, "un texto elegido ofrece Copiar estilo")
    check(attempt(d, "pegar", lambda: scroll_tap(d, "Pegar estilo")), "y luego Pegar estilo")
    time.sleep(2)
    count = len([c for c in saved() if c["kind"] == "text"])
    d.swipe(150, 2250, 1000, 2250)
    d.swipe(150, 2250, 1000, 2250)
    check(attempt(d, "otro igual", lambda: scroll_tap(d, "Otro igual")), "ofrece Otro igual")
    time.sleep(2.5)
    d.type("COPIA")
    time.sleep(1.5)
    dump(d, "otro-igual")
    d.tap_text("Done", exact=True)
    now = saved()
    check(len([c for c in now if c["kind"] == "text"]) == count + 1 and len(words(now, "copia")) == 1, "Otro igual hizo un texto y se escribió directo")
    d.key("KEYCODE_BACK")
    time.sleep(1)

    # ---- transiciones de corte en corte
    d.key("KEYCODE_BACK") if d.find("Copiar estilo") else None
    dump(d, "antes-transicion")
    for _ in range(9):
        d.tap_text("Corte anterior", exact=True)
    d.tap_text("Corte siguiente", exact=True)
    time.sleep(1)
    # el botón del corte está en la pista principal, bajo la línea blanca
    from PIL import Image
    im = Image.open(d.shot("busca-boton")).convert("RGB")
    ys = [yy for yy in range(1350, 1850) if min(im.getpixel((527, yy))) > 235 or min(im.getpixel((553, yy))) > 235]
    print("BLANCOS", ys[:3], ys[-3:] if ys else None)
    opened = False
    for y in ([ys[len(ys) // 2]] if ys else []) + list(range(1440, 1700, 40)):
        d.tap(540, y)
        time.sleep(1.5)
        if d.find("Aplicar a todo"):
            opened = True
            break
        d.key("KEYCODE_BACK") if not d.find("Exportar") else None
    dump(d, "transiciones")
    check(opened, "se abre el panel de transiciones")
    if opened:
        check(d.find("Corte 1 de") is not None, "dice en qué corte va")
        d.tap_text("Corte siguiente", exact=True)
        time.sleep(3)
        dump(d, "transicion-2")
        check(d.find("Corte 2 de") is not None, "pasa al corte siguiente sin cerrar el panel")
        d.tap_text("Done", exact=True)
        time.sleep(1)

    # ---- filtros sobre todo el video
    for _ in range(3):
        if d.find("Filtros", exact=True):
            break
        d.key("KEYCODE_BACK")
        time.sleep(1)
    attempt(d, "filtros", lambda: scroll_tap(d, "Filtros"))
    time.sleep(6)
    dump(d, "filtros")
    check(d.find("Todo el video", exact=True) is not None, "los filtros ofrecen Todo el video")
    attempt(d, "ajustes de casa", lambda: d.tap_text("Preajustes") if d.find("Preajustes") else d.tap(140, d.find("Filtros", exact=True).centre[1]))
    time.sleep(2)
    dump(d, "de-casa")
    attempt(d, "tono", lambda: d.tap_text("Tono oscuro", exact=True))
    time.sleep(1.5)
    attempt(d, "4k", lambda: d.tap_text("4K", exact=True))
    time.sleep(1.5)
    dump(d, "de-casa-puestos")
    now = saved()
    layers = {c["name"]: c for c in now if c["kind"] == "layer"}
    long = max(c["start"] + c["duration"] for c in now if c["kind"] != "layer")
    print("CAPAS", {k: (c["start"], c["duration"], c["videoEffects"]) for k, c in layers.items()}, "TOTAL", long)
    check(set(layers) >= {"Tono oscuro", "4K"}, "Tono oscuro y 4K se suman")
    check(all(c["start"] == 0 and abs(c["duration"] - long) < 0.05 for c in layers.values()), "y cubren todo el video")

    d.tap_text("Done", exact=True)
    time.sleep(1)
    attempt(d, "rápida", lambda: d.tap_text("Nítida", exact=True))
    time.sleep(2)
    dump(d, "rapida")
    check(d.find("Rápida", exact=True) is not None, "la vista cambia a Rápida")
    must(not d.crashes(), "no se cerró sola")
    must(not FAILED, f"todo lo anterior: {FAILED}")
    print("COMODIDAD OK")
