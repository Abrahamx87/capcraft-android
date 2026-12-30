"""Un lyric video con 230 textos: abrirlo no congela la pantalla, y play responde enseguida."""
import copy
import json
import re
import time
from pathlib import Path

import guia
from device import PKG, dump, sh
from guia import HERE, ROOT, must

COUNT = 230


def install():
    guia.install()
    doc = json.loads((HERE / "concat.json").read_text().replace("@PROYECTO@", ROOT.replace("/data/data/", "/data/user/0/")))
    line = doc["timelines"][0]
    model = next(c for c in line["clips"] if c["kind"] == "text")
    line["clips"] = [c for c in line["clips"] if c["kind"] != "text"]
    lane = model["trackId"]
    for n in range(COUNT):
        c = copy.deepcopy(model)
        c.update(id=f"m{n}", name=f"T{n}", trackId=lane, start=round(n * 0.4, 3), duration=0.38, keys=[])
        c["text"].update(content=f"TEXTO {n}", fontSize=0.2, shadow=True)
        line["clips"].append(c)
    # lo que la app lee: la línea de tiempo activa, y su copia de arriba si la hay
    if "clips" in doc:
        doc["clips"] = line["clips"]
    out = Path("out/muchos.json")
    out.write_text(json.dumps(doc))
    sh("adb", "push", str(out), f"{ROOT}/concat.json")
    owner = sh("adb", "shell", "stat", "-c", "%u:%g", f"/data/data/{PKG}").strip()
    sh("adb", "shell", "chown", "-R", owner, f"/data/data/{PKG}/files")
    out.unlink()


def titles():
    out = sh("adb", "shell", f"ls /data/data/{PKG}/files/ -R | grep -c png", check=False)
    return int(re.sub(r"\D", "", out) or 0)


def run(d):
    d.launch()
    sh("adb", "shell", "am", "force-stop", PKG)
    install()
    d.launch()
    if not d.find("Prueba de la Guia"):
        d.tap_text("Proyectos", exact=True)
        time.sleep(2)
    d.tap_text("Prueba de la Guia")
    time.sleep(5)
    d.shot("recien-abierto")
    # mientras los textos se dibujan: play, y un botón de la barra, contestan
    begun = time.time()
    play = d.find("Play", exact=True)
    must(play is not None, "el editor abrió")
    d.tap(*play.centre)
    time.sleep(1.5)
    must(d.find("Pause", exact=True) is not None, "play contesta mientras se dibujan los textos")
    d.shot("reproduciendo")
    d.tap(*play.centre)
    time.sleep(1)
    d.tap_text("Guía", exact=True)
    time.sleep(1.5)
    must(d.find("Elegir archivo de letra") is not None, "la Guía abre mientras se dibujan los textos")
    print(f"LISTO en {time.time() - begun:.1f} s")
    dump(d, "guia-abierta")
    time.sleep(25)
    log = sh("adb", "logcat", "-d", check=False)
    must("ANR in " + PKG not in log and "is not responding" not in log, "nunca dejó de responder")
    print("MUCHOS OK")
