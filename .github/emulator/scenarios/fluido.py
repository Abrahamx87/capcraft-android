"""Reproducir un proyecto con letras de luz: corre, pausa, vuelve atrás, pantalla completa y final, y deja
escrito cuántos cuadros dio. El emulador dibuja sin tarjeta gráfica, así que aquí se mira que todo funcione y
que se adapte cuando no alcanza; la fluidez se mide en un teléfono."""
import json
import re
import time
from pathlib import Path

from PIL import Image, ImageChops

from device import PKG, dump, sh
from guia import HERE
from marco import must

ROOT = f"/data/data/{PKG}/files/projects/pfluido"
LIGHT = {"enabled": True, "id": "exynos.text-light", "params": {"color": 4290273791.0, "strength": 50.0, "range": 50.0, "shade": 45.0, "pulse": 50.0, "bpm": 125.0}}
MOTION = {"enabled": True, "id": "exynos.text-motion", "params": {"bpm": 125.0, "beat": 0.0, "push": 1.2, "enter": 14.0, "enter_span": 0.25, "leave": 14.0, "leave_span": 0.125}}


def install():
    sh("adb", "root", check=False)
    time.sleep(5)
    sh("adb", "wait-for-device")
    doc = json.loads((HERE / "concat.json").read_text().replace("@PROYECTO@", ROOT.replace("/data/data/", "/data/user/0/")))
    doc["name"] = "Prueba de fluidez"
    for t in doc["timelines"]:
        for c in t["clips"]:
            if c["kind"] == "text" and c["start"] < 6:
                c["videoEffects"] = [MOTION, LIGHT]
    Path("out/pfluido.json").write_text(json.dumps(doc))
    sh("adb", "shell", "mkdir", "-p", f"{ROOT}/media")
    sh("adb", "push", "out/pfluido.json", f"{ROOT}/concat.json")
    sh("adb", "push", "media/sample.mp4", f"{ROOT}/media/sample.mp4")
    owner = sh("adb", "shell", "stat", "-c", "%u:%g", f"/data/data/{PKG}").strip()
    sh("adb", "shell", "chown", "-R", owner, f"/data/data/{PKG}/files")
    sh("adb", "shell", "restorecon", "-R", f"/data/data/{PKG}/files", check=False)


def notes():
    return re.findall(r"(preview [\d.]+ fps.*|play: .*)", sh("adb", "logcat", "-d", "-s", "CapCraft:D"))


def moves(d, box, wait=5):
    """Si la imagen cambia. El emulador tarda segundos por cuadro: mientras no cambie, se mira otra vez."""
    a = Image.open(d.shot("mueve-a")).convert("RGB").crop(box)
    for _ in range(2):
        time.sleep(wait)
        b = Image.open(d.shot("mueve-b")).convert("RGB").crop(box)
        if ImageChops.difference(a, b).getbbox() is not None:
            return True
    return False


def run(d):
    d.launch()
    sh("adb", "shell", "am", "force-stop", PKG)
    install()
    d.launch()
    if not d.find("Prueba de fluidez"):
        d.tap_text("Proyectos", exact=True)
        time.sleep(2)
    d.tap_text("Prueba de fluidez")
    d.wait_for("Exportar", 40)
    time.sleep(8)
    dump(d, "editor")
    w, _ = d.size
    picture = (int(w * 0.2), 300, int(w * 0.8), 1000)
    # el botón cambia de nombre al tocarlo: se guarda dónde está
    play = d.find("Play", exact=True) or d.find("Reproducir")
    must(play is not None, "está el botón de reproducir")
    spot = play.centre
    d.tap(*spot)
    time.sleep(1)
    began = time.time()
    must(moves(d, picture), "la imagen corre al reproducir")
    if time.time() - began > 5:
        # el video de prueba dura 13 s: ya casi acaba, y tocar ahora sería darle play otra vez
        time.sleep(12)
        d.tap(*spot)
    time.sleep(3)
    d.tap(*spot)
    # sin tarjeta gráfica, el cuadro exacto de la pausa tarda varios segundos
    time.sleep(14)
    must(not moves(d, picture), "la pausa la detiene")
    dump(d, "pausa")
    # atrás en la línea de tiempo y otra vez: lo que se preparó antes no debe aparecer
    d.swipe(w * 0.3, 1650, w * 0.95, 1650, 300)
    d.swipe(w * 0.3, 1650, w * 0.95, 1650, 300)
    time.sleep(1.5)
    d.tap(*spot)
    time.sleep(1)
    must(moves(d, picture), "vuelve a correr desde atrás")
    time.sleep(1)
    if d.find("Full screen", exact=True) is None:
        d.tap(*spot)
    time.sleep(2)
    d.tap_text("Full screen", exact=True)
    time.sleep(2.5)
    d.shot("completa")
    d.tap(60, d.size[1] - 160)
    time.sleep(1)
    must(moves(d, (0, 300, w, 1700)), "corre en pantalla completa")
    time.sleep(35)
    d.shot("al-final")
    must(not moves(d, (0, 300, w, 1700)), "al final se detiene sola")
    # las copias ligeras esperan a que nadie reproduzca, y luego siguen solas
    done = ""
    for _ in range(30):
        done = sh("adb", "shell", "ls", f"{ROOT}/cache/proxy", check=False)
        if ".mp4" in done and ".part" not in done:
            break
        time.sleep(5)
    must(".mp4" in done and ".part" not in done, f"la copia ligera se termina al dejar de reproducir: {done.split()}")
    for line in notes():
        print("NOTA", line)
    must(any("ms a frame" in n for n in notes()), "queda escrito cuánto tarda cada cuadro")
    print("FLUIDO OK", flush=True)
