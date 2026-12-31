"""Exporta de verdad y revisa el archivo que sale, no la pantalla. El proyecto trae dos tomas de color conocido, un
destello blanco con un pitido en el mismo instante cerca del inicio y otro cerca del final, y un texto que entra y
sale en segundos exactos. A media exportación se sale de la app. Se exporta con la opción WhatsApp (720p a 30): el codificador por
software del emulador se atora en 1080p a 60, ver decisiones/2026-12-31-exportar-en-el-emulador.md."""
import copy
import json
import subprocess
import time
from pathlib import Path

import guia
from device import PKG, dump, sh
from medir import measure

PUNTOS = {}
ROOT = f"/data/data/{PKG}/files/projects/pexportar"
LONG = 6.0            # segundos que dura el proyecto
FLASH = (0.5, 5.4)    # segundos de la línea de tiempo con destello y pitido
WORDS = (1.5, 3.0)    # segundos en que el texto está en pantalla
SIZE, FPS = [720, 1280], 30
GREEN, ORANGE = (30, 180, 60), (230, 120, 20)


def source(path, colour, flash):
    """Una toma lisa de 4 s con un destello y un pitido de 0.2 s que empiezan juntos."""
    when = f"between(t,{flash},{flash + 0.1999})"
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i", f"color={colour}:size=720x1280:rate=30:duration=4",
                    "-f", "lavfi", "-i", f"aevalsrc='0.6*sin(1000*2*PI*t)*{when}':s=48000:d=4".replace(",", "\\,"),
                    "-vf", f"drawbox=c=white:t=fill:enable='{when}'", "-pix_fmt", "yuv420p", "-c:v", "libx264", "-crf", "12",
                    "-c:a", "aac", path], check=True)


def install():
    sh("adb", "root", check=False)
    time.sleep(5)
    sh("adb", "wait-for-device")
    base = json.loads((guia.HERE / "concat.json").read_text())
    line = base["timelines"][0]
    video = next(c for c in line["clips"] if c["kind"] == "video")
    title = next(c for c in line["clips"] if c["kind"] == "text")
    media, clips, files = [], [], []
    for i, (colour, flash, long) in enumerate((("0x1EB43C", FLASH[0], 4.0), ("0xE67814", FLASH[1] - 4.0, 2.0))):
        name = f"toma{i}.mp4"
        source(f"out/{name}", colour, flash)
        files.append(name)
        media.append({**base["media"][0], "id": f"m{i}", "name": name, "path": f"{ROOT}/media/{name}".replace("/data/data/", "/data/user/0/"),
                      "duration": 4.0, "width": 720, "height": 1280})
        clips.append({**copy.deepcopy(video), "id": f"v{i}", "mediaId": f"m{i}", "name": name, "start": 4.0 * i, "duration": long})
    words = {**copy.deepcopy(title), "id": "letra", "name": "LETRA", "start": WORDS[0], "duration": WORDS[1] - WORDS[0],
             "offsetX": 0.0, "offsetY": 0.0, "keys": [], "videoEffects": []}
    words["text"].update(content="LETRA", color="#ffffff", fontSize=0.12)
    clips.append(words)
    size = {"height": 1920, "width": 1080, "rateDen": 1, "rateNum": 30}
    line.update(clips=clips, video=size)
    line.pop("capcraftAnimations", None)
    base.update(clips=clips, tracks=line["tracks"], media=media, video=size, name="Prueba de exportar")
    Path("out/pexportar.json").write_text(json.dumps(base))
    sh("adb", "shell", "mkdir", "-p", f"{ROOT}/media")
    sh("adb", "push", "out/pexportar.json", f"{ROOT}/concat.json")
    for name in files:
        sh("adb", "push", f"out/{name}", f"{ROOT}/media/{name}")
        Path(f"out/{name}").unlink()
    owner = sh("adb", "shell", "stat", "-c", "%u:%g", f"/data/data/{PKG}").strip()
    sh("adb", "shell", "chown", "-R", owner, f"/data/data/{PKG}/files")
    sh("adb", "shell", "restorecon", "-R", f"/data/data/{PKG}/files", check=False)


def exports():
    return [f for f in sh("adb", "shell", "ls /sdcard/Movies/Exynos 2>/dev/null", check=False).split() if f.endswith(".mp4") and not f.startswith(".")]


def point(n, ok, what):
    """Un punto de la tabla se cumple solo si se cumplen todas sus comprobaciones."""
    print(("BIEN: " if ok else "MAL: ") + f"[{n}] {what}", flush=True)
    PUNTOS[n] = PUNTOS.get(n, True) and bool(ok)


def stuck():
    """Lo que dijo el motor si dejó de exportar (primero prueba con el chip y luego sin él)."""
    log = sh("adb", "logcat", "-d", "-s", "capcraft", check=False)
    return [line for line in log.splitlines() if "encode failed" in line or "export failed" in line or "export timing" in line]


def near(got, want, slack):
    return len(got) == len(want) and all(abs(a - b) <= slack for a, b in zip(got, want))


def run(d):
    d.launch()
    sh("adb", "shell", "am", "force-stop", PKG)
    install()
    d.launch()
    if not d.find("Prueba de exportar"):
        d.tap_text("Proyectos", exact=True)
        time.sleep(2)
    d.tap_text("Prueba de exportar")
    d.wait_for("Exportar", 60)
    time.sleep(6)
    dump(d, "editor")
    before = exports()
    # la grabación de pantalla ocupa el mismo codificador del emulador que la exportación
    d.stop_recording()

    d.tap_text("1080P")
    time.sleep(2)
    d.tap_text("WhatsApp", exact=True)
    time.sleep(1)
    dump(d, "opciones")
    # el título de la hoja dice lo mismo que el botón: el botón es el de abajo
    d.tap(*max((n for n in d.nodes() if n.label() == "Exportar el video"), key=lambda n: n.centre[1]).centre)
    if not d.wait_for("%", 40):
        dump(d, "no-empezo")
    time.sleep(3)
    dump(d, "exportando")
    going = not exports()
    sh("adb", "shell", "input", "keyevent", "KEYCODE_HOME")
    start, new = time.time(), []
    while time.time() - start < 1200 and not new:
        time.sleep(5)
        new = [f for f in exports() if f not in before]
        if "No se pudo terminar" in sh("adb", "shell", "dumpsys", "notification", "--noredact", check=False):
            break
    took = time.time() - start
    d.shot("fuera-de-la-app")
    point(5, bool(new) and going, f"con la app en segundo plano, el video se termina ({took:.0f} s)")
    print("MOTOR:", "\n".join(stuck()) or "sin avisos")
    if not new:
        point(2, False, "hay un archivo exportado")
        raise RuntimeError("la exportación no terminó")
    sh("adb", "pull", f"/sdcard/Movies/Exynos/{new[0]}", "out/exportado.mp4", timeout=300)

    m = measure("out/exportado.mp4")
    print("MEDIDO:", json.dumps({k: v for k, v in m.items() if k != "corner"}))
    point(2, m["size"] == SIZE, f"mide {SIZE[0]}x{SIZE[1]} (salió {m['size']})")
    point(2, abs(m["fps"] - FPS) < 0.1, f"va a {FPS} cuadros por segundo (salió {m['fps']:.2f})")
    point(2, abs(m["frames"] - LONG * FPS) <= 1, f"no le faltan cuadros (salieron {m['frames']} de {LONG * FPS:.0f})")
    point(2, abs(m["seconds"] - LONG) < 0.1, f"dura {LONG} s (salió {m['seconds']:.2f})")
    for name, at, want in (("primera", 1.0, GREEN), ("segunda", 4.6, ORANGE)):
        got = m["corner"][int(at * m["fps"])]
        point(2, all(abs(a - b) < 40 for a, b in zip(got, want)), f"la {name} toma conserva su color (salió {got})")

    point(3, near(m["flashes"], FLASH, 0.05), f"los destellos salen en {FLASH} (salieron en {m['flashes']})")
    point(3, near(m["beeps"], FLASH, 0.05), f"los pitidos salen en {FLASH} (salieron en {m['beeps']})")
    point(3, near(m["beeps"], m["flashes"], 0.045), "imagen y sonido van juntos al inicio y al final")
    point(4, m["words"] is not None and near(m["words"], WORDS, 0.04), f"la letra entra y sale en {WORDS} (salió en {m['words']})")

    sh("adb", "shell", "monkey", "-p", PKG, "-c", "android.intent.category.LAUNCHER", "1")
    time.sleep(4)
    dump(d, "de-regreso")
    if not all(PUNTOS.values()):
        raise RuntimeError(f"puntos en rojo: {[n for n, ok in PUNTOS.items() if not ok]}")
    print("EXPORTAR OK")
