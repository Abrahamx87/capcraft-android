"""La vista previa de una toma horizontal 4K en un video vertical: la copia que se lee al reproducir y la de arrastrar
miden lo que deben, y corriendo se distinguen rayas finas que con la copia vieja (540 de alto) salían lisas. También el
espacio entre palabras: «Palabras» junta las palabras."""
import json
import re
import subprocess
import time
from pathlib import Path

from PIL import Image, ImageChops, ImageStat

import transicion
from comodidad import saved
from device import PKG, dump, scroll_tap, sh
from explore import attempt
from marco import must

# rayas horizontales de 4 px en 4K: 2 px en la copia de 1080, un gris liso en la de 540
RAYAS = "nullsrc=size=3840x2160:rate=24:duration=6,format=gray,geq=lum='if(mod(floor(Y/4),2),225,30)'"


def own():
    owner = sh("adb", "shell", "stat", "-c", "%u:%g", f"/data/data/{PKG}").strip()
    sh("adb", "shell", "chown", "-R", owner, f"/data/data/{PKG}/files")
    sh("adb", "shell", "restorecon", "-R", f"/data/data/{PKG}/files", check=False)


def prepare():
    transicion.install()
    doc = json.loads(Path("out/pcortes.json").read_text())
    line = doc["timelines"][0]
    # rayas horizontales de 4 px en 4K: 2 px en la copia de 1080, un gris liso en la de 540
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i",
                    RAYAS,
                    "-pix_fmt", "yuv420p", "-c:v", "libx264", "-preset", "ultrafast", "-crf", "12", "out/rayas.mp4"], check=True)
    sh("adb", "push", "out/rayas.mp4", f"{transicion.ROOT}/media/rayas.mp4")
    Path("out/rayas.mp4").unlink()
    medium = next(m for m in doc["media"] if m["kind"] == "video")
    medium.update(name="rayas.mp4", path=f"{transicion.ROOT}/media/rayas.mp4".replace("/data/data/", "/data/user/0/"), duration=6.0,
                  width=3840, height=2160)
    clip = next(c for c in line["clips"] if c["kind"] == "video")
    clip.update(mediaId=medium["id"], name="rayas.mp4", start=0.0, duration=6.0, sourceStart=0.0, scale=3.1605)
    clip.pop("transitionIn", None)
    title = next(c for c in line["clips"] if c["id"] == "firma")
    title.update(duration=6.0)
    title["text"].update(content="UNO DOS", fontSize=0.05)
    clips = [clip, title]
    line["clips"] = clips
    doc.update(clips=clips, media=[medium], name="Prueba de cortes")
    Path("out/rayas.json").write_text(json.dumps(doc))
    sh("adb", "push", "out/rayas.json", f"{transicion.ROOT}/concat.json")
    own()


def copies(folder):
    out = sh("adb", "shell", f"ls {transicion.ROOT}/cache/{folder} 2>/dev/null", check=False).split()
    return [f for f in out if ".part." not in f]


def size(folder, name):
    sh("adb", "pull", f"{transicion.ROOT}/cache/{folder}/{name}", "out/copia")
    raw = subprocess.check_output(["ffprobe", "-v", "error", "-select_streams", "v", "-show_entries", "stream=width,height", "-of", "csv=p=0", "out/copia"], text=True)
    Path("out/copia").unlink()
    return raw.strip().strip(",")


def stripes(d, tag):
    """Cuánto cambia el brillo de un renglón al otro en medio del video: rayas a la vista, o un gris liso."""
    im = Image.open(d.shot(tag)).convert("L").crop((420, 420, 660, 760))
    v = ImageStat.Stat(ImageChops.difference(im.crop((0, 0, 240, 339)), im.crop((0, 1, 240, 340)))).mean[0]
    print(f"RAYAS {tag}: {v:.1f}")
    return v


def run(d):
    d.launch()
    sh("adb", "shell", "am", "force-stop", PKG)
    prepare()
    d.launch()
    if not d.find("Prueba de cortes"):
        d.tap_text("Proyectos", exact=True)
        time.sleep(2)
    d.tap_text("Prueba de cortes")
    time.sleep(6)
    # el codificador del emulador no escribe la copia de reproducir (se queda sin tomar cuadros; pasaba igual con la chica):
    # se toma el nombre que pidió y se le pone una hecha aquí, para ver que se lee y cuánto se nota el tamaño
    end, asked = time.time() + 240, None
    while time.time() < end and not asked:
        time.sleep(8)
        log = sh("adb", "logcat", "-d", "-s", "capcraft", check=False)
        found = re.findall(r"cache/proxy/([0-9a-f]{16})", log)
        asked = found[-1] if found and "no proxy" in log else (copies("proxy") or [None])[0]
    must(asked is not None, "se pide la copia de reproducir")
    tries = log.count("proxy again on the CPU"), log.count("a smaller proxy")
    print("INTENTOS cpu, chica:", tries)
    must(bool(copies("scrub")), "se escribe la copia de arrastrar")
    drag = size("scrub", copies("scrub")[0])
    must(drag == "1138,640", f"la de arrastrar mide 1138x640 ({drag})")
    rest = stripes(d, "rayas-quieto")
    seen = {}
    for high in (540, 1080):
        sh("adb", "shell", "am", "force-stop", PKG)
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i", RAYAS, "-vf", f"scale=-2:{high}", "-pix_fmt", "yuv420p",
                        "-c:v", "libx264", "-crf", "18", "-g", "48", "out/copia.mp4"], check=True)
        folder = f"{transicion.ROOT}/cache/proxy"
        sh("adb", "shell", "mkdir", "-p", folder)
        sh("adb", "push", "out/copia.mp4", f"{folder}/{asked.removesuffix('.mp4')}.mp4")
        Path("out/copia.mp4").unlink()
        own()
        d.launch()
        if not d.find("Prueba de cortes"):
            d.tap_text("Proyectos", exact=True)
            time.sleep(2)
        d.tap_text("Prueba de cortes")
        time.sleep(8)
        n = d.wait_for("Play", 10, True)
        sh("adb", "shell", "input", "tap", *map(str, n.centre))
        time.sleep(2.5)
        seen[high] = stripes(d, f"corriendo-{high}")
        time.sleep(7)
    print("NITIDEZ quieto %.1f, corriendo con 540 %.1f y con 1080 %.1f" % (rest, seen[540], seen[1080]))
    must(seen[1080] > seen[540] * 1.3, "corriendo se ve más nítido que antes")

    d.tap(300, 1674)  # el texto, a la izquierda de la línea blanca (el video terminó de correr)
    time.sleep(1.5)
    d.shot("texto-elegido")
    attempt(d, "estilo", lambda: scroll_tap(d, "Estilo"))
    time.sleep(2)
    dump(d, "estilo")
    for label in ("Espaciado", "Spacing"):
        for _ in range(5):
            if d.find(label, exact=True):
                break
            d.swipe(900, 1650, 300, 1650, 400)
        if d.find(label, exact=True):
            d.tap_text(label, exact=True)
            break
    time.sleep(1.5)
    dump(d, "espaciado")
    n = d.find("Palabras", exact=True)
    must(n is not None, "Espaciado tiene «Palabras»")
    y = n.centre[1]
    d.swipe(500, y, 900, y, 500)
    time.sleep(1.5)
    d.shot("palabras-movidas")
    d.tap_text("Done", exact=True)
    spacing = [c["text"].get("wordSpacing", 0) for c in saved() if c["kind"] == "text"]
    print("PALABRAS", spacing)
    must(any(spacing), "el espacio entre palabras se guarda")
    must(not d.crashes(), "no se cerró sola")
    print("NITIDEZ OK")
