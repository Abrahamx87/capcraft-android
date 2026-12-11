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
    w, h = d.size

    def clock():
        return [t for t in d.texts() if len(t) == 5 and t[2] == ":"][:1]

    def basic(axis_y, dx):
        scroll_tap(d, "Básico")
        time.sleep(1.5)
        d.swipe(700, axis_y, 700 + dx, axis_y, 400)
        time.sleep(1)

    def close_panel():
        d.tap_text("Done", exact=True)
        time.sleep(1.5)

    # a Fade in (opacity keys on the text) is what made every later move a keyframe
    attempt(d, "anim", lambda: scroll_tap(d, "Animaciones"))
    time.sleep(1.5)
    attempt(d, "aparecer", lambda: d.tap_text("Aparecer", exact=True))
    time.sleep(1)
    attempt(d, "anim done", close_panel)
    d.shot("a-faded-in")

    # move it sideways at the start, then somewhere later, then back: it must stay where it was put
    attempt(d, "move x at 0", lambda: basic(1998, 250))
    d.shot("b-moved-x-at-0")
    attempt(d, "close", close_panel)
    d.swipe(800, 2000, 300, 2000, 500)
    time.sleep(1.5)
    print("CLOCK after seek:", clock())
    d.shot("c-seeked")
    attempt(d, "move y later", lambda: basic(2119, 250))
    d.shot("d-moved-y-later")
    attempt(d, "close", close_panel)
    for i in range(3):
        d.swipe(300, 2000, 800, 2000, 500)
        time.sleep(1)
    print("CLOCK back:", clock())
    d.shot("e-back-at-start")
    d.swipe(800, 2000, 400, 2000, 500)
    time.sleep(1)
    d.shot("f-middle")
