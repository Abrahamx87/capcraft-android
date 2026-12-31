"""Sustituir como en CapCut: se toca un video de la galería, se desliza su tira bajo el marco del largo del clip y
Confirmar mete ese pedazo, sin mover ni cambiar de largo nada más. Se comprueba en el proyecto guardado y en el color
de la vista previa: cada segundo del video de prueba es de otro color."""
import json
import subprocess
import time

from PIL import Image

import transicion
from comodidad import main, saved
from device import PKG, dump, scroll_tap, sh
from marco import must

CAMERA = "/sdcard/DCIM/Camera"


def gallery():
    def make(name, *args):
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "lavfi", *args, f"out/{name}"], check=True)
        sh("adb", "push", f"out/{name}", f"{CAMERA}/{name}")
    code = ("-pix_fmt", "yuv420p", "-c:v", "libx264", "-g", "60")
    make("colores.mp4", "-i", "color=0xC81E1E:size=720x1280:rate=30:duration=12,hue=h=25*t", *code)
    make("corto.mp4", "-i", "color=0x3C3CDC:size=720x1280:rate=30:duration=1.5", *code)
    make("foto.png", "-i", "color=0xF0F0F0:size=720x1280", "-frames:v", "1")
    sh("adb", "shell", "content", "call", "--uri", "content://media/", "--method", "scan_volume", "--arg", "external_primary", check=False)
    time.sleep(8)


def source(at):
    """El color de colores.mp4 en ese segundo."""
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{at:.3f}", "-i", "out/colores.mp4", "-frames:v", "1", "-vf", "scale=8:8", "out/_c.png"], check=True)
    return Image.open("out/_c.png").convert("RGB").getpixel((4, 4))


def open_swap(d):
    must(scroll_tap(d, "Sustituir") is not False, "el clip ofrece Sustituir")
    must(d.wait_for("Fotos", 15, True) is not None, "abre la galería")
    time.sleep(2)


def strip(d, by):
    """Desliza la tira [by] píxeles, despacio y sin impulso."""
    y = d.strip
    d.swipe(540 + by / 2, y, 540 - by / 2, y, 2500)
    time.sleep(1.5)


def run(d):
    d.launch()
    sh("adb", "shell", "am", "force-stop", PKG)
    transicion.install()
    gallery()
    d.launch()
    if not d.find("Prueba de cortes"):
        d.tap_text("Proyectos", exact=True)
        time.sleep(2)
    d.tap_text("Prueba de cortes")
    time.sleep(8)
    transicion.move(d, 1.5)
    before = main(saved())
    d.tap(620, 1532)
    time.sleep(1.5)
    dump(d, "elegido")

    open_swap(d)
    dump(d, "galeria")
    d.tap_text("00:12", exact=True)
    must(d.wait_for("CONFIRMAR", 15, True) is not None, "tocar el video abre la tira, sin pasar por Agregar")
    time.sleep(6)
    dump(d, "tira")
    must(d.find("3.0s", True) is not None, "dice lo que dura el clip")
    node = d.find("Desliza para elegir")
    must(node is not None, "la tira está")
    d.strip = node.centre[1]
    shots = [Image.open(d.shot(f"bucle{i}")).convert("RGB").getpixel((540, 700)) for i in range(4)]
    must(len(set(shots)) > 1, f"el pedazo se está reproduciendo: {shots}")

    d.tap_text("Back", exact=True)
    time.sleep(1.5)
    must(d.find("Fotos", True) is not None and d.find("CONFIRMAR", True) is None, "la flecha regresa a la galería")
    d.tap_text("00:12", exact=True)
    d.wait_for("CONFIRMAR", 15, True)
    time.sleep(4)

    # el marco mide 0.69 del ancho y vale 3 segundos
    by = 600
    strip(d, by)
    d.shot("deslizada")
    colours = set()
    for _ in range(12):
        im = Image.open(d.shot("tira-llena")).convert("RGB")
        colours = {im.getpixel((x, d.strip + 20)) for x in range(240, 840, 60)}
        if len(colours) >= 5:
            break
        time.sleep(2)
    must(len(colours) >= 5, f"la tira se llena con los cuadros de ese pedazo ({len(colours)} distintos)")
    want = by / (1080 * 0.69) * 3.0
    d.tap_text("CONFIRMAR", exact=True)
    time.sleep(6)
    dump(d, "puesto")
    after = main(saved())
    clip = after[0]
    print("INICIO", clip["sourceStart"], "esperado", round(want, 2))
    must(abs(clip["sourceStart"] - want) < 0.25, "entra el pedazo elegido y no el principio")
    must([(c["start"], c["duration"]) for c in after] == [(c["start"], c["duration"]) for c in before], "nada se movió ni cambió de largo")
    must(clip["mediaId"] != before[0]["mediaId"] and [c["mediaId"] for c in after[1:]] == [c["mediaId"] for c in before[1:]], "solo cambió ese clip")
    got = Image.open(d.shot("vista")).convert("RGB").crop((400, 400, 680, 600)).resize((1, 1), Image.BOX).getpixel((0, 0))
    near = min(range(0, 91), key=lambda i: sum(abs(a - b) for a, b in zip(got, source(clip["sourceStart"] + i / 30))))
    must(abs(near / 30 - 1.5) < 0.4, f"la vista previa muestra ese pedazo: {got}, a {near / 30:.2f} s de su inicio")

    # hasta el fondo: el pedazo es el último, completo
    open_swap(d)
    d.tap_text("00:12", exact=True)
    d.wait_for("CONFIRMAR", 15, True)
    time.sleep(3)
    for _ in range(6):
        d.swipe(950, d.strip, 100, d.strip, 200)
    time.sleep(3)
    dump(d, "al-final")
    d.tap_text("CONFIRMAR", exact=True)
    time.sleep(6)
    end = main(saved())[0]["sourceStart"]
    must(abs(end - 9.0) < 0.05, f"al final quedan los últimos 3 segundos completos ({end:.2f})")

    open_swap(d)
    d.tap_text("00:02", exact=True)
    d.wait_for("CONFIRMAR", 15, True)
    time.sleep(3)
    dump(d, "corto")
    must(d.find("más corto que el clip") is not None, "avisa si el video es más corto")
    d.tap_text("CONFIRMAR", exact=True)
    time.sleep(6)
    short = main(saved())[0]
    must(short["sourceStart"] == 0 and short["duration"] == 3.0, "y el clip conserva su lugar y su largo")

    open_swap(d)
    d.tap_text("Fotos", exact=True)
    time.sleep(3)
    dump(d, "fotos")
    d.tap(170, 440)
    time.sleep(7)
    dump(d, "foto-puesta")
    photo = next(c for c in saved() if c["id"] == before[0]["id"])
    must(photo["kind"] == "image" and photo["duration"] == 3.0, "una foto entra directo")
    print("SUSTITUIR OK")
