"""Los paneles de texto, animaciones y efectos, uno por uno, con las miniaturas en movimiento."""
import time  # las miniaturas tardan en dibujarse

from PIL import Image, ImageChops

from device import dump, scroll_tap, sh
from explore import attempt, open_editor
from marco import must
from texts import add_text


def shots(d, tag, n=2):
    time.sleep(6)
    dump(d, tag)
    for i in range(n):
        d.shot(f"{tag}-{i}")


def letters(d, tag):
    """Cuántos puntos blancos hay donde van las letras: si el texto no se ve, casi ninguno."""
    im = Image.open(d.shot(tag)).convert("RGB").crop((400, 740, 680, 840))
    n = sum(1 for p in im.getdata() if min(p) > 235)
    print(f"COLOR {tag}: {n} blancos")
    return n


def moving(d, box):
    """Si algo dentro de [box] cambia entre dos capturas."""
    a, b = (Image.open(d.shot(f"mueve{i}")).convert("RGB").crop(box) for i in range(2))
    return ImageChops.difference(a, b).getbbox() is not None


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
    must(letters(d, "tras-animar") > 1500, "al elegir una entrada, el texto se queda a la vista")
    attempt(d, "listo", lambda: d.tap_text("Done", exact=True))
    time.sleep(1)
    attempt(d, "estilo", lambda: scroll_tap(d, "Estilo"))
    shots(d, "estilo", 1)
    must(letters(d, "en-estilos") > 1500, "en Estilos el texto se ve")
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
    time.sleep(12)
    shots(d, "efectos", 3)
    must(moving(d, (290, 1720, 520, 1950)), "la miniatura de Sacudida se mueve")
    attempt(d, "elegir", lambda: d.tap(405, 1850))
    time.sleep(0.7)
    shots(d, "efecto-elegido")
    attempt(d, "listo", lambda: d.tap_text("Done", exact=True))
    time.sleep(1)
    dump(d, "con-efecto")
