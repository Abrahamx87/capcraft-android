"""Walks from the home screen into a new project and writes down every screen on the way."""
import time

from device import dump


def attempt(d, name, fn):
    try:
        fn()
    except Exception as e:  # keep walking: what is on screen is what we want to see
        print(f"STEP {name} FAILED: {e}")


def run(d):
    d.launch()
    dump(d, "home")
    attempt(d, "new video", lambda: d.tap_text("Nuevo video"))
    time.sleep(3)
    dump(d, "picker")
