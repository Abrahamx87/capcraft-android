"""Un proyecto como el de Abraham del 28 de diciembre: sus cuatro cortes llevan transiciones que ya no están en el
catálogo y salían en seco. Cada una se tiene que ver en su corte y salir marcada en el panel; y con pocos carriles,
la firma y los subtítulos van aparte y nada se mueve al tocarlos."""
import copy
import json
import subprocess
import time
from pathlib import Path

from PIL import Image

import guia
from device import PKG, dump, sh
from marco import must

ROOT = f"/data/data/{PKG}/files/projects/pcortes"
OLD = ["capcraft.fade-black", "capcraft.blinds", "concat.fade-black", "concat.blur-dissolve"]
SECOND = 131.25  # píxeles por segundo de la línea a zoom 1


def install():
    sh("adb", "root", check=False)
    time.sleep(5)
    sh("adb", "wait-for-device")
    base = json.loads((guia.HERE / "concat.json").read_text())
    line = base["timelines"][0]
    video = next(c for c in line["clips"] if c["kind"] == "video")
    title = next(c for c in line["clips"] if c["kind"] == "text")
    medium = base["media"][0]
    media, files = [], []
    for i, colour in enumerate(["0x1EB43C", "0xE67814"]):
        name = f"MO0762ES-R{i}JK-WUFA.mp4"
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i", f"color={colour}:size=720x1280:rate=30:duration=8",
                        "-pix_fmt", "yuv420p", "-c:v", "libx264", f"out/{name}"], check=True)
        files.append(name)
        media.append({**medium, "id": f"m{i}", "name": name, "path": f"{ROOT}/media/{name}".replace("/data/data/", "/data/user/0/"),
                      "duration": 8.0, "hasAudio": False, "audioCodec": "", "width": 720, "height": 1280})
    sound = "YMQL6J0W-2QD6-IGCL-MWY4-8U3P9UIZIE3I.m4a"
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i", "aevalsrc=0.25*sin(440*2*PI*t)*(0.2+0.8*abs(sin(3*t))):d=15",
                    "-c:a", "aac", f"out/{sound}"], check=True)
    files.append(sound)
    media.append({"id": "ms", "kind": "audio", "name": sound, "path": f"{ROOT}/media/{sound}".replace("/data/data/", "/data/user/0/"),
                  "duration": 15.0, "hasAudio": True, "audioCodec": "aac"})
    clips = []
    for i in range(5):
        c = {**copy.deepcopy(video), "id": f"v{i}", "mediaId": f"m{i % 2}", "name": files[i % 2], "start": 3.0 * i, "duration": 3.0,
             "sourceStart": 2.0, "volume": 0.0}
        if i:
            c["transitionIn"] = {"id": OLD[i - 1], "duration": 1.0}
        clips.append(c)
    clips.append({**copy.deepcopy(video), "id": "s1", "kind": "audio", "mediaId": "ms", "name": sound, "trackId": "T2", "start": 0.0, "duration": 15.0})

    def words(cid, track, text, start, length, y):
        c = {**copy.deepcopy(title), "id": cid, "trackId": track, "name": text, "start": start, "duration": length, "offsetX": 0.0,
             "offsetY": y, "keys": [], "videoEffects": []}
        c["text"].update(content=text, color="#ffffff", fontSize=0.034)
        return c

    clips.append(words("firma", "T3", "@EJEMPLO", 0.0, 15.0, 0.3))
    for i, text in enumerate(["le gusta que la tomen", "su mano y un mesito", "cositas que la hacen"]):
        clips.append(words(f"sub{i}", "T4", text, 0.5 + 4.6 * i, 3.4, 0.38))
    size = {"height": 1920, "width": 1080, "rateDen": 1, "rateNum": 30}
    tracks = line["tracks"][:4]
    line.update(clips=clips, tracks=tracks, video=size)
    base.update(clips=clips, tracks=tracks, media=media, video=size, name="Prueba de cortes")
    Path("out/pcortes.json").write_text(json.dumps(base))
    sh("adb", "shell", "mkdir", "-p", f"{ROOT}/media")
    sh("adb", "push", "out/pcortes.json", f"{ROOT}/concat.json")
    for name in files:
        sh("adb", "push", f"out/{name}", f"{ROOT}/media/{name}")
        Path(f"out/{name}").unlink()
    owner = sh("adb", "shell", "stat", "-c", "%u:%g", f"/data/data/{PKG}").strip()
    sh("adb", "shell", "chown", "-R", owner, f"/data/data/{PKG}/files")
    sh("adb", "shell", "restorecon", "-R", f"/data/data/{PKG}/files", check=False)


def colour(d, tag):
    """El color medio de la parte alta del video, donde no hay textos."""
    im = Image.open(d.shot(tag)).convert("RGB").crop((330, 320, 750, 620)).resize((1, 1), Image.BOX)
    c = im.getpixel((0, 0))
    print(f"COLOR {tag}: {c}")
    return c


def move(d, seconds):
    d.swipe(980, 2010, 980 - seconds * SECOND - 21, 2010, 3500)
    time.sleep(2)


def lanes(d, tag):
    """Los carriles: el color de cada franja lejos de las letras, de arriba a abajo."""
    im = Image.open(d.shot(tag)).convert("RGB")
    out, last = [], None
    for y in range(1690, 2080):
        r, g, b = im.getpixel((900, y))
        kind = "audio" if b > r + 40 and g > r + 40 else "texto" if r > 180 and g < 175 and b < 70 else None
        if kind and kind != last:
            out.append((kind, y))
        last = kind
    print(f"CARRILES {tag}: {out}")
    return out


def run(d):
    d.launch()
    sh("adb", "shell", "am", "force-stop", PKG)
    install()
    # apagadas en el emulador, dejarían quietas las miniaturas
    sh("adb", "shell", "settings", "put", "global", "animator_duration_scale", "1")
    d.launch()
    if not d.find("Prueba de cortes"):
        d.tap_text("Proyectos", exact=True)
        time.sleep(2)
    d.tap_text("Prueba de cortes")
    time.sleep(8)
    dump(d, "editor")

    # tocar un texto no mueve los carriles (el cabezal al 0.6, sobre el primer subtítulo)
    move(d, 0.6)
    rest = lanes(d, "reposo")
    must([k for k, _ in rest].count("texto") == 2 and rest[0][0] == "audio", "el sonido, la firma y los subtítulos, cada uno en su carril")
    d.tap(620, rest[-1][1] + 40)
    time.sleep(1.5)
    touched = lanes(d, "tocado")
    must(touched and touched[0][0] == "audio" and abs(touched[0][1] - rest[0][1]) < 8, "al elegir un texto, el sonido sigue en su lugar")
    d.key("KEYCODE_BACK")
    time.sleep(1)

    move(d, 1.0)
    before = colour(d, "verde")
    must(before[1] > 120 and before[0] < 90, "el primer clip es verde")
    move(d, 1.4)
    for i, name in enumerate(OLD):
        if i:
            move(d, 3.0)
        r, g, b = colour(d, f"corte{i}")
        # ni el verde (30,180,60) ni el naranja (230,120,20) limpios: la transición está a la mitad
        far = min(abs(r - 30) + abs(g - 180) + abs(b - 60), abs(r - 230) + abs(g - 120) + abs(b - 20))
        must(far > 60, f"{name} se ve en su corte (a {far} de los colores limpios)")
        if i == 1:
            d.tap(540, 1612)
            time.sleep(9)
            dump(d, "panel")
            must(d.find("Aplicar a todo") is not None, "el botón del corte abre las transiciones")
            time.sleep(4)
            for n in range(3):
                d.shot(f"panel-lleno{n}")
            d.swipe(540, 2050, 540, 1750, 600)
            time.sleep(3)
            d.shot("panel-abajo")
            d.tap_text("Done", exact=True)
            time.sleep(2)

    print("CORTES OK")
