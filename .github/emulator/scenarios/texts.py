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
    # --- the Basic panel
    attempt(d, "basic", lambda: scroll_tap(d, "Básico"))
    time.sleep(2)
    dump(d, "basic-open")
