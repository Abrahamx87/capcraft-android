"""Los paneles de texto, animaciones y efectos, uno por uno, con las miniaturas en movimiento."""
import sys
import time

from device import dump, scroll_tap, sh
from explore import attempt, open_editor
from texts import add_text


def shots(d, tag, n=2):
    time.sleep(6)
    dump(d, tag)
    for i in range(n):
        d.shot(f"{tag}-{i}")


def run(d):
    sh("adb", "shell", "settings", "put", "global", "animator_duration_scale", "1")
    d.start_recording()
    open_editor(d)
    add_text(d, "TODAVIA")
    attempt(d, "animaciones", lambda: scroll_tap(d, "Animaciones"))
    shots(d, "anim")
    attempt(d, "elegir", lambda: d.tap(405, 1850))
    time.sleep(0.7)
    shots(d, "anim-elegida")
    attempt(d, "listo", lambda: d.tap_text("Done", exact=True))
    time.sleep(1)
    attempt(d, "estilo", lambda: scroll_tap(d, "Estilo"))
    shots(d, "estilo", 1)
    for name in ("Plantillas", "Fuentes", "Efectos", "Animaciones"):
        attempt(d, name, lambda: d.tap_text(name, exact=True))
        shots(d, f"texto-{name.lower()}", 1)
    attempt(d, "listo", lambda: d.tap_text("Done", exact=True))
    time.sleep(1)
    for _ in range(2):
        d.key("KEYCODE_BACK")
        time.sleep(1)
    dump(d, "raiz")
    attempt(d, "efectos", lambda: d.tap_text("Efectos", exact=True))
    time.sleep(1.5)
    dump(d, "menu-efectos")
    attempt(d, "de video", lambda: d.tap_text("Efectos de video"))
    shots(d, "efectos", 3)
    attempt(d, "elegir", lambda: d.tap(405, 1850))
    time.sleep(0.7)
    shots(d, "efecto-elegido")
    attempt(d, "listo", lambda: d.tap_text("Done", exact=True))
    time.sleep(1)
    dump(d, "con-efecto")
