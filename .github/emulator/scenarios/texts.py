"""Two texts: the Basic panel's fine rulers, the preview frame, and multi-select."""
import time

from device import dump, scroll_tap
from explore import attempt, open_editor


def add_text(d, text):
    d.tap_text("Texto", exact=True) if d.find("Texto", exact=True) else None
    time.sleep(1)
    d.tap_text("Agregar texto")
    time.sleep(2)
    d.tap_text("Escribe el texto")
    d.type(text)
    d.tap_text("Done", exact=True)
    time.sleep(2)


def run(d):
    open_editor(d)
    add_text(d, "UNO")
    dump(d, "one-text")
    # --- animations: open the sheet to see how it is laid out
    attempt(d, "anim", lambda: scroll_tap(d, "Animaciones"))
    time.sleep(2)
    dump(d, "anim-open")
    w, h = d.size
    # the sheet's tabs sit above its list: try the first tab's first item
    for label in ("Entrada", "In"):
        if d.find(label, exact=True):
            attempt(d, "tab in", lambda: d.tap_text(label, exact=True))
            break
    time.sleep(1)
    dump(d, "anim-in")
