"""Prueba la regla antes de medir con ella: un video bueno sale bien, y cada defecto puesto a propósito se nota.
Se corre con: python3 .github/emulator/test_medir.py"""
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from medir import measure  # noqa: E402


def make(path, late=0.0, words=(1.5, 3.0), sound=True, seconds=6):
    white = "between(t,0.5,0.6999)+between(t,5.4,5.5999)"
    beep = f"between(t,{0.5 + late},{0.7 + late})+between(t,{5.4 + late},{5.6 + late})"
    graph = (f"drawbox=x=0:y=ih*0.45:w=iw:h=1:t=fill:c=0x1EB43C,"
             f"drawbox=x=iw*0.3:y=ih*0.45:w=iw*0.4:h=ih*0.1:t=fill:c=white:enable='between(t,{words[0]},{words[1] - 0.0001})',"
             f"drawbox=t=fill:c=white:enable='{white}'")
    cmd = ["ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i", f"color=0x1EB43C:size=1080x1920:rate=60:duration={seconds}"]
    if sound:
        cmd += ["-f", "lavfi", "-i", f"aevalsrc='0.6*sin(6283*t)*({beep})':s=48000:d={seconds}".replace(",", "\\,")]
    subprocess.run(cmd + ["-vf", graph, "-pix_fmt", "yuv420p", "-c:v", "libx264", "-preset", "ultrafast", "-c:a", "aac", path], check=True)
    return measure(path)


def near(got, want, slack):
    return got is not None and len(got) == len(want) and all(abs(a - b) <= slack for a, b in zip(got, want))


with tempfile.TemporaryDirectory() as tmp:
    good = make(f"{tmp}/a.mp4")
    assert good["size"] == [1080, 1920] and good["frames"] == 360 and abs(good["fps"] - 60) < 0.01, good["frames"]
    assert near(good["flashes"], (0.5, 5.4), 0.02), good["flashes"]
    assert near(good["beeps"], (0.5, 5.4), 0.03), good["beeps"]
    assert near(good["words"], (1.5, 3.0), 0.02), good["words"]
    late = make(f"{tmp}/b.mp4", late=0.1)
    assert not near(late["beeps"], late["flashes"], 0.045), "un sonido 0.1 s tarde tiene que notarse"
    moved = make(f"{tmp}/c.mp4", words=(1.7, 3.0))
    assert not near(moved["words"], (1.5, 3.0), 0.04), "una letra 0.2 s tarde tiene que notarse"
    assert make(f"{tmp}/d.mp4", sound=False)["beeps"] == [], "un video mudo tiene que notarse"
    assert make(f"{tmp}/e.mp4", words=(9, 9.5))["words"] is None, "una letra que falta tiene que notarse"
print("La regla mide bien")
