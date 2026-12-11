"""Walks from the home screen into a new project and writes down every screen on the way."""
import time

from device import dump


def attempt(d, name, fn):
    try:
        fn()
        return True
    except Exception as e:  # keep walking: what is on screen is what we want to see
        print(f"STEP {name} FAILED: {e}")
        return False


def run(d):
    d.launch()
    attempt(d, "new video", lambda: d.tap_text("Nuevo video"))
    time.sleep(3)
    dump(d, "picker")
    # the first video in the grid, then Agregar
    w, h = d.size
    d.tap(w * 0.15, h * 0.2)
    time.sleep(1)
    dump(d, "picked")
    attempt(d, "add", lambda: d.tap_text("Agregar"))
    time.sleep(8)
    dump(d, "editor")
