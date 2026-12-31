"""El proyecto de prueba de exportar y lo que tiene que cumplir su video. Trae dos tomas de color conocido, un destello
blanco con un pitido en el mismo instante cerca del inicio y otro cerca del final, y un texto que entra y sale en segundos
exactos. Lo usan pruebas/exportar_motor.py (Linux) y el escenario `exportar` (emulador)."""
import copy
import json
import subprocess
from pathlib import Path

from medir import measure

HERE = Path(__file__).resolve().parent / "guia"
LONG = 6.0            # segundos que dura el proyecto
FLASH = (0.5, 5.4)    # segundos de la línea de tiempo con destello y pitido
WORDS = (1.5, 3.0)    # segundos en que el texto está en pantalla
GREEN, ORANGE = (30, 180, 60), (230, 120, 20)


def source(path, colour, flash):
    """Una toma lisa de 4 s con un destello y un pitido de 0.2 s que empiezan juntos."""
    # un pelo antes, para que el redondeo no mueva el destello al cuadro siguiente
    when = f"between(t,{flash - 0.0005:.4f},{flash + 0.199:.4f})"
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i", f"color={colour}:size=720x1280:rate=30:duration=4",
                    "-f", "lavfi", "-i", f"aevalsrc='0.6*sin(1000*2*PI*t)*{when}':s=48000:d=4".replace(",", "\\,"),
                    "-vf", f"drawbox=c=white:t=fill:enable='{when}'", "-pix_fmt", "yuv420p", "-c:v", "libx264", "-crf", "12",
                    "-c:a", "aac", path], check=True)


def project(root, folder):
    """Escribe en [folder] el proyecto de prueba, con sus archivos señalados en [root]."""
    folder = Path(folder)
    (folder / "media").mkdir(parents=True, exist_ok=True)
    base = json.loads((HERE / "concat.json").read_text())
    line = base["timelines"][0]
    video = next(c for c in line["clips"] if c["kind"] == "video")
    title = next(c for c in line["clips"] if c["kind"] == "text")
    media, clips = [], []
    for i, (colour, flash, long) in enumerate((("0x1EB43C", FLASH[0], 4.0), ("0xE67814", FLASH[1] - 4.0, 2.0))):
        name = f"toma{i}.mp4"
        source(str(folder / "media" / name), colour, flash)
        media.append({**base["media"][0], "id": f"m{i}", "name": name, "path": f"{root}/media/{name}", "duration": 4.0, "width": 720, "height": 1280})
        clips.append({**copy.deepcopy(video), "id": f"v{i}", "mediaId": f"m{i}", "name": name, "start": 4.0 * i, "duration": long})
    words = {**copy.deepcopy(title), "id": "letra", "name": "LETRA", "start": WORDS[0], "duration": WORDS[1] - WORDS[0],
             "offsetX": 0.0, "offsetY": 0.0, "keys": [], "videoEffects": []}
    words["text"].update(content="LETRA", color="#ffffff", fontSize=0.12)
    clips.append(words)
    size = {"height": 1920, "width": 1080, "rateDen": 1, "rateNum": 30}
    line.update(clips=clips, video=size)
    line.pop("capcraftAnimations", None)
    base.update(clips=clips, tracks=line["tracks"], media=media, video=size, name="Prueba de exportar")
    (folder / "concat.json").write_text(json.dumps(base))


def check(path, size, fps):
    """Mide el video y devuelve lo que dice cada punto: [(punto, se cumple, qué), ...]."""
    m = measure(path)
    print("MEDIDO:", json.dumps({k: v for k, v in m.items() if k != "corner"}))
    out = [(2, m["size"] == list(size), f"mide {size[0]}x{size[1]} (salió {m['size']})"),
           (2, abs(m["fps"] - fps) < 0.1, f"va a {fps} cuadros por segundo (salió {m['fps']:.2f})"),
           (2, abs(m["frames"] - LONG * fps) <= 1, f"no le faltan cuadros (salieron {m['frames']} de {LONG * fps:.0f})"),
           (2, abs(m["seconds"] - LONG) < 0.1, f"dura {LONG} s (salió {m['seconds']:.2f})")]
    for name, at, want in (("primera", 1.0, GREEN), ("segunda", 4.6, ORANGE)):
        got = m["corner"][int(at * m["fps"])] if len(m["corner"]) > at * m["fps"] else (0, 0, 0)
        out.append((2, all(abs(a - b) < 25 for a, b in zip(got, want)), f"la {name} toma conserva su color (salió {got})"))
    out += [(3, near(m["flashes"], FLASH, 0.05), f"los destellos salen en {FLASH} (salieron en {m['flashes']})"),
            (3, near(m["beeps"], FLASH, 0.05), f"los pitidos salen en {FLASH} (salieron en {m['beeps']})"),
            (3, near(m["beeps"], m["flashes"], 0.045), "imagen y sonido van juntos al inicio y al final"),
            (4, m["words"] is not None and near(m["words"], WORDS, 0.04), f"la letra entra y sale en {WORDS} (salió en {m['words']})")]
    return out


def near(got, want, slack):
    return len(got) == len(want) and all(abs(a - b) <= slack for a, b in zip(got, want))
