"""El marco de un texto y sus cuatro botones: girar/agrandar, duplicar, editar y borrar, y el aspecto negro.
Los botones se dibujan en un lienzo, así que se buscan por su color exacto (161616) en la captura."""
import time

from device import dump, scroll_tap
from explore import attempt, open_editor
from texts import add_text


def buttons(d, tag):
    """Los centros de los botones: [arriba izq, arriba der, abajo der, abajo izq] si hay cuatro."""
    from PIL import Image

    im = Image.open(d.shot(tag)).convert("RGB")
    w, h = im.size
    px = im.load()
    groups = []
    for y in range(int(h * 0.09), int(h * 0.56), 3):
        for x in range(0, w, 3):
            if px[x, y] != (22, 22, 22):
                continue
            for g in groups:
                if abs(g[0] / g[2] - x) < 45 and abs(g[1] / g[2] - y) < 45:
                    g[0] += x; g[1] += y; g[2] += 1
                    break
            else:
                groups.append([x, y, 1])
    pts = [(g[0] // g[2], g[1] // g[2]) for g in groups if g[2] > 40]
    print(f"BOTONES {tag}: {pts}")
    if len(pts) != 4:
        return None
    pts.sort(key=lambda p: p[1])
    top, low = sorted(pts[:2]), sorted(pts[2:])
    return [top[0], top[1], low[1], low[0]]


def must(ok, what):
    print(("BIEN: " if ok else "MAL: ") + what)
    if not ok:
        raise RuntimeError(what)


def run(d):
    open_editor(d)
    dump(d, "editor-negro")
    add_text(d, "UNO")
    dump(d, "texto-con-marco")
    b = buttons(d, "marco")
    must(b is not None, "el texto seleccionado tiene cuatro botones")

    # girar y agrandar: del botón de abajo a la derecha hacia afuera
    x, y = b[2]
    d.swipe(x, y, x + 130, y + 90, 700)
    time.sleep(1.5)
    big = buttons(d, "agrandado")
    must(big is not None and big[2][0] - big[0][0] > b[2][0] - b[0][0] + 60, "el botón de girar agranda el texto")

    # editar: arriba a la derecha
    d.tap(*big[1])
    time.sleep(2)
    dump(d, "editar")
    must(d.find("UNO") is not None and d.find("Done", exact=True) is not None, "el lápiz abre el texto")
    d.tap_text("Done", exact=True)
    time.sleep(2)

    # duplicar: abajo a la izquierda
    again = buttons(d, "tras-editar")
    must(again is not None, "los botones siguen tras cerrar el panel")
    d.tap(*again[3])
    time.sleep(2)
    dump(d, "duplicado")
    # la copia va después del texto: el cabezal salta a ella para que se vea
    copy = buttons(d, "copia")
    must(copy is not None, "la copia queda elegida con sus botones")

    # borrar: arriba a la izquierda
    d.tap(*copy[0])
    time.sleep(2)
    dump(d, "borrado")
    must(buttons(d, "sin-marco") is None, "la X borra el texto elegido")

    # el resto del aspecto: menús y exportar
    attempt(d, "texto", lambda: scroll_tap(d, "Texto"))
    time.sleep(1.5)
    d.shot("menu-texto")
    d.key("KEYCODE_BACK")
    time.sleep(1)
    attempt(d, "efectos", lambda: scroll_tap(d, "Efectos"))
    time.sleep(2)
    d.shot("efectos")
