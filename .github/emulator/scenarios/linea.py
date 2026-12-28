"""La línea de tiempo bajo los dedos: un toque en la orilla no recorta, el clip de al lado se puede elegir aunque
el tirador lo tape, el zoom con dos dedos, play mientras se desliza, y la altura ajustable."""
import re
import subprocess  # adb root, para el toque con dos dedos
import time

from PIL import Image

from device import dump, scroll_tap, sh
from explore import open_editor
from marco import must
from texts import add_text

LANE = 1752


def orange(d, tag, y=LANE):
    """Los tramos naranjas (textos) del carril: [(izq, der)]."""
    im = Image.open(d.shot(tag)).convert("RGB")
    runs, start = [], None
    # arriba del renglón del nombre, para que las letras no corten el tramo
    for x in range(im.size[0]):
        r, g, b = im.getpixel((x, y - 27))
        on = r > 200 and 90 < g < 160 and b < 60
        if on and start is None:
            start = x
        if not on and start is not None:
            if x - start > 12:
                runs.append((start, x))
            start = None
    if start is not None:
        runs.append((start, im.size[0]))
    print(f"CARRIL {tag}: {runs}")
    return runs


def white(d, tag, x, y=LANE - 27):
    p = Image.open(d.shot(tag)).convert("RGB").getpixel((int(x), int(y) + 9))
    print(f"PIXEL {tag} ({x},{y}): {p}")
    return min(p) > 230


def touch_device():
    """El aparato táctil del emulador, para tocar con dos dedos de verdad."""
    # hay uno por pantalla posible: el de la pantalla principal se llama multi_touch_1
    out = sh("adb", "shell", "getevent", "-lp", check=False)
    found, dev, name = [], None, ""
    for line in out.splitlines():
        m = re.match(r"add device \d+: (\S+)", line)
        if m:
            dev = m.group(1)
        m = re.search(r'name:\s+"(.*)"', line)
        if m:
            name = m.group(1)
        m = re.search(r"ABS_MT_POSITION_X.*max (\d+)", line)
        if m:
            found.append((name, dev, int(m.group(1))))
    print("TACTILES", found)
    main = [f for f in found if f[0].endswith("multi_touch_1")] or found[-1:]
    return main[0][1], main[0][2]


def pinch(d, y, half0, half1, then=0):
    """Dos dedos separándose del centro; con [then], se alza uno y el otro sigue de lado."""
    dev, top = touch_device()
    w, h = d.size
    px = lambda v: int(v * top / w)
    py = lambda v: int(v * top / h)
    lines = []

    def ev(t, c, v):
        lines.append(f"sendevent {dev} {t} {c} {v}")

    def finger(slot, x, new=False):
        ev(3, 47, slot)
        if new:
            ev(3, 57, 100 + slot)
        ev(3, 53, px(x)); ev(3, 54, py(y)); ev(3, 58, 50)

    cx = w / 2
    finger(0, cx - half0, True); ev(1, 330, 1); ev(0, 0, 0)
    finger(1, cx + half0, True); ev(0, 0, 0)
    for i in range(1, 9):
        half = half0 + (half1 - half0) * i / 8
        finger(0, cx - half); finger(1, cx + half); ev(0, 0, 0)
    ev(3, 47, 1); ev(3, 57, 4294967295); ev(0, 0, 0)
    for i in range(1, 9):
        finger(0, cx - half1 + then * i / 8); ev(0, 0, 0)
    ev(3, 47, 0); ev(3, 57, 4294967295); ev(1, 330, 0); ev(0, 0, 0)
    open("out/pinch.sh", "w").write("\n".join(lines) + "\n")
    sh("adb", "push", "out/pinch.sh", "/data/local/tmp/pinch.sh")
    print("PINCH", dev, top, sh("adb", "shell", "sh", "/data/local/tmp/pinch.sh", check=False)[:300])
    time.sleep(1.5)


def run(d):
    subprocess.run(["adb", "root"], capture_output=True)
    time.sleep(6)
    d.start_recording()
    open_editor(d)
    add_text(d, "UNO")
    dump(d, "con-texto")
    (left, right), = orange(d, "antes")[:1]

    # un toque con temblor en el tirador derecho: la orilla no se mueve
    d.swipe(right + 18, LANE, right + 22, LANE, 60)
    time.sleep(1.5)
    now = orange(d, "toque-orilla")
    must(abs(now[0][1] - right) <= 2, "tocar la orilla no recorta el texto")
    # arrastrarlo sí
    d.swipe(right + 18, LANE, right - 132, LANE, 600)
    time.sleep(1.5)
    now = orange(d, "recortado")
    must(125 < right - now[0][1] < 160, "arrastrar la orilla recorta, sin perder el arranque del dedo")

    # la copia queda elegida y su tirador tapa el final del primero: tocarlo ahí elige el primero
    scroll_tap(d, "Duplicar")
    time.sleep(2)
    two = orange(d, "dos-textos")
    must(len(two) == 2, "hay dos textos")
    d.tap(two[1][0] - 26, LANE)
    time.sleep(1.5)
    must(white(d, "vecino", two[0][0] - 18), "se elige el clip que tapaba el tirador")

    # dos dedos: agranda; y al alzar uno, el otro sigue moviendo la línea
    d.key("KEYCODE_BACK")
    time.sleep(1)
    a = orange(d, "antes-zoom")
    pinch(d, 2000, 100, 220)
    b = orange(d, "despues-zoom")
    grown = (b[0][1] - max(b[0][0], 0)) / (a[0][1] - a[0][0])
    must(grown > 1.25 or b[0][0] == 0, f"dos dedos agrandan ({grown:.2f})")
    pinch(d, 2000, 220, 100, then=200)
    c = orange(d, "zoom-y-sigue")
    # el segundo texto: el cabezal puede partir el primero en dos tramos
    must(c[-1][0] - a[-1][0] > 100, "al alzar un dedo, el otro sigue moviendo la línea")

    # play mientras todavía se desliza
    play = d.find("Play", exact=True)
    x, y = play.centre
    sh("adb", "shell", f"input swipe 300 2000 900 2000 80; input tap {x} {y}")
    time.sleep(1.2)
    d.shot("play-tras-deslizar")
    must(d.find("Pause", exact=True) is not None, "play funciona aunque la línea siga deslizándose")
    d.tap(x, y)
    time.sleep(1)

    # más alta y más baja, y vuelve sola a su altura al acercarla
    y0 = d.find("Play", exact=True).centre[1]
    d.swipe(300, y0, 300, y0 - 300, 700)
    time.sleep(1.5)
    y1 = d.find("Play", exact=True).centre[1]
    d.shot("linea-alta")
    must(200 < y0 - y1 < 320, "la línea de tiempo crece al subir la barra")
    d.swipe(300, y1, 300, y1 + 300 + 20, 700)
    time.sleep(1.5)
    y2 = d.find("Play", exact=True).centre[1]
    d.shot("linea-normal")
    must(abs(y2 - y0) < 30, "y vuelve a su altura")
