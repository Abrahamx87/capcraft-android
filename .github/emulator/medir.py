"""Mide un video exportado leyendo sus cuadros y su sonido. No depende del emulador: se prueba con test_medir.py."""
import json
import subprocess
from array import array

SMALL = (36, 64)  # la imagen se achica a esto; basta para ver colores y si hay letra


def runs(flags, step, least):
    """Los tramos encendidos, en segundos: [(empieza, termina), ...]."""
    out, start = [], None
    for i, on in enumerate(list(flags) + [False]):
        if on and start is None:
            start = i
        if not on and start is not None:
            if (i - start) * step >= least:
                out.append((round(start * step, 3), round(i * step, 3)))
            start = None
    return out


def measure(path):
    raw = subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "stream=codec_type,width,height,avg_frame_rate:format=duration", "-of", "json", path])
    info = json.loads(raw)
    video = next(s for s in info["streams"] if s["codec_type"] == "video")
    up, down = video["avg_frame_rate"].split("/")
    fps = int(up) / int(down)
    w, h = SMALL
    data = subprocess.check_output(["ffmpeg", "-v", "error", "-i", path, "-an", "-fps_mode", "passthrough", "-vf", f"scale={w}:{h}:flags=area", "-pix_fmt", "rgb24", "-f", "rawvideo", "-"])
    one = w * h * 3
    corner, white, words = [], [], []
    for f in range(len(data) // one):
        frame = data[f * one:(f + 1) * one]
        at = (4 * w + 4) * 3
        c = tuple(frame[at:at + 3])
        corner.append(c)
        white.append(min(c) > 200)
        # la letra es blanca y va al centro: el canal más apagado de la toma sube ahí y no en la esquina
        middle = max(min(frame[i:i + 3]) for y in range(24, 40) for i in range((y * w + 4) * 3, (y * w + w - 4) * 3, 3))
        words.append(middle - min(c) > 50)
    sound = array("h")
    if any(s["codec_type"] == "audio" for s in info["streams"]):
        sound.frombytes(subprocess.check_output(["ffmpeg", "-v", "error", "-i", path, "-vn", "-ac", "1", "-ar", "48000", "-f", "s16le", "-"]))
    hop = 240  # 5 ms
    loud = [max(map(abs, sound[i:i + hop])) > 3000 for i in range(0, len(sound) - hop, hop)]
    lyric = runs(words, 1 / fps, 0.1)
    return {"size": [video["width"], video["height"]], "fps": fps, "frames": len(corner), "seconds": float(info["format"]["duration"]),
            "corner": corner, "flashes": [a for a, _ in runs(white, 1 / fps, 0.1)], "beeps": [a for a, _ in runs(loud, 0.005, 0.1)],
            "words": lyric[0] if len(lyric) == 1 else None}
