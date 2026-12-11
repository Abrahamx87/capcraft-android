"""Walks from the home screen into a new project, adds a text, and writes down every screen on the way."""
import time

from device import dump


def attempt(d, name, fn):
    try:
        fn()
        return True
    except Exception as e:  # keep walking: what is on screen is what we want to see
        print(f"STEP {name} FAILED: {e}")
        return False


def open_editor(d):
    d.launch()
    d.tap_text("Nuevo video")
    time.sleep(3)
    w, h = d.size
    d.tap(w * 0.15, h * 0.2)
    time.sleep(1)
    d.tap_text("Agregar")
    d.wait_for("Exportar", 40)
    time.sleep(2)


def run(d):
    open_editor(d)
    attempt(d, "texto tab", lambda: d.tap_text("Texto", exact=True))
    time.sleep(2)
    dump(d, "text-menu")
    attempt(d, "add text row", lambda: d.tap_text("Agregar texto"))
    time.sleep(2)
    attempt(d, "focus field", lambda: d.tap_text("Escribe el texto"))
    d.type("Hola mundo")
    time.sleep(1)
    dump(d, "typed")
    attempt(d, "done", lambda: d.tap_text("Done", exact=True))
    time.sleep(2)
    dump(d, "text-added")
    w, h = d.size
    # the toolbar scrolls sideways: see what is past Duplicar
    d.swipe(w * 0.9, 2250, w * 0.1, 2250)
    time.sleep(1)
    dump(d, "toolbar-end")
    d.swipe(w * 0.1, 2250, w * 0.9, 2250)
    attempt(d, "estilo", lambda: d.tap_text("Estilo", exact=True))
    time.sleep(2)
    dump(d, "estilo")
    attempt(d, "back", lambda: d.tap_text("Back", exact=True))
    time.sleep(1)
    attempt(d, "anim", lambda: d.tap_text("Animaciones", exact=True))
    time.sleep(2)
    dump(d, "animaciones")
