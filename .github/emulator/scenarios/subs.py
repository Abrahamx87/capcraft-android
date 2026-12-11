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
    dump(d, "from-options")
    attempt(d, "voice", lambda: d.tap_text("Solo la voz"))
    time.sleep(2)
    attempt(d, "instagram", lambda: d.tap(402, 1190 + 120))
    time.sleep(2)
    dump(d, "voice-chosen")
    for i in range(2):
        d.swipe(540, 1900, 540, 900, 400)
        time.sleep(1)
    dump(d, "scrolled-voice")
