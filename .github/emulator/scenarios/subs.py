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
