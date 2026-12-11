"""Automatic subtitles on a clip with speech, in the Instagram look with control of every word."""
import re
import time

from device import dump, scroll_tap
from explore import attempt, open_editor


def run(d):
    open_editor(d)
    w, h = d.size
    attempt(d, "subtitles tab", lambda: d.tap_text("Subtítulos", exact=True))
    time.sleep(2)
    attempt(d, "auto subs", lambda: d.tap_text("Subtítulos automáticos"))
    time.sleep(3)
    attempt(d, "quality", lambda: d.tap_text("Calidad"))
    time.sleep(2)
    dump(d, "quality")
    # the lightest model: the one whose size is smallest
    sizes = []
    for n in d.nodes():
        m = re.search(r"(\d+)\s*MB", n.label())
        if m and "Descargar" not in n.label():
            sizes.append((int(m.group(1)), n))
    print("SIZES:", [(s, n.label()) for s, n in sizes])
    if sizes:
        d.tap(*min(sizes, key=lambda p: p[0])[1].centre)
        time.sleep(2)
    dump(d, "after-quality")
    attempt(d, "from", lambda: d.tap_text("Generar desde"))
    time.sleep(2)
    attempt(d, "voice", lambda: d.tap_text("Solo la voz"))
    time.sleep(2)
    attempt(d, "more control", lambda: d.tap_text("Más control"))
    attempt(d, "instagram", lambda: d.tap_text("VOLVER"))
    attempt(d, "aparecer", lambda: d.tap_text("Aparecer", exact=True))
    time.sleep(1)
    d.shot("ready")
    attempt(d, "go", lambda: d.tap_text("Descargar y generar"))
    start = time.time()
    last = ""
    while time.time() - start < 1200:
        time.sleep(20)
        texts = d.texts()
        status = [t for t in texts if any(k in t for k in ("%", "Descarg", "Generando", "Preparando", "Transcrib", "lista", "listos", "Error", "error"))]
        if status != last:
            print(f"[{int(time.time()-start)}s]", status)
            last = status
        if d.find("Exportar") and not d.find("Subtítulos automáticos") and not d.find("Descargando") and time.time() - start > 60:
            break
    dump(d, "generated")

    # ---- words: pick one, move it, see whether the others stay
    w, h = d.size

    def clips_on_timeline():
        out = []
        for n in d.nodes():
            x0, y0, x1, y1 = n.box
            t = n.label()
            if t and 1690 < y0 < 2120 and x1 <= w + 5 and t not in ("Mute clip", "Cover"):
                out.append((t, n))
        return out

    def pick(label_contains=None, crossing=540):
        for t, n in clips_on_timeline():
            if n.box[0] < crossing < n.box[2] and (label_contains is None or label_contains in t):
                return t, n
        return None

    def clock():
        return [t for t in d.texts() if len(t) == 5 and t[2] == ":"][:1]

    d.swipe(800, 1465, 300, 1465, 600)
    time.sleep(2)
    print("CLOCK:", clock())
    d.shot("w0-before")
    cl = clips_on_timeline()
    print("CLIPS:", [(t, n.box) for t, n in cl])

    one = pick("subditu") or pick()
    print("PICKED:", one and one[0])
    if one:
        d.tap(*one[1].centre)
        time.sleep(1.5)
        d.shot("w1-selected")
        attempt(d, "basic", lambda: scroll_tap(d, "Básico"))
        time.sleep(1.5)
        d.swipe(700, 1998, 950, 1998, 400)
        time.sleep(1)
        d.shot("w2-moved-x")
        d.swipe(700, 2119, 950, 2119, 400)
        time.sleep(1)
        d.shot("w3-moved-y")
        attempt(d, "zoom tab", lambda: d.tap_text("Zoom", exact=True))
        time.sleep(1)
        dump(d, "w4-zoom-tab")
        d.swipe(700, 1998, 900, 1998, 400)
        time.sleep(1)
        d.shot("w5-zoomed")
        attempt(d, "done", lambda: d.tap_text("Done", exact=True))
        time.sleep(1.5)
        d.shot("w6-after")

    # ---- several at once: select all the titles, then move them together on screen
    attempt(d, "multi", lambda: scroll_tap(d, "Selección múltiple"))
    time.sleep(1.5)
    d.shot("m0-multi-started")
    other = pick("los") or pick("automátic")
    print("OTHER:", other and other[0])
    if other:
        d.press(*other[1].centre, ms=900)
        time.sleep(1.5)
        d.shot("m1-two-chosen")
        dump(d, "m1-two-chosen")
        # drag anywhere on the preview: the chosen ones move together
        d.swipe(540, 1000, 440, 1100, 500)
        time.sleep(1.5)
        d.shot("m2-moved-together")
