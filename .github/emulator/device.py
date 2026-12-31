"""A phone driven through adb: taps found by the text on screen, screenshots, a recording, the log."""
import re
import subprocess
import time
import xml.etree.ElementTree as ET
from pathlib import Path

PKG = "io.github.artcraftandroid.capcraft"
OUT = Path("out")


def sh(*args, check=True, timeout=120):
    r = subprocess.run(list(args), capture_output=True, text=True, timeout=timeout)
    if check and r.returncode != 0:
        raise RuntimeError(f"{args}: {r.stderr or r.stdout}")
    return r.stdout


class Node:
    def __init__(self, el):
        self.text = el.get("text", "")
        self.desc = el.get("content-desc", "")
        self.clickable = el.get("clickable") == "true"
        m = re.match(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", el.get("bounds", ""))
        self.box = tuple(int(v) for v in m.groups()) if m else (0, 0, 0, 0)

    @property
    def centre(self):
        x0, y0, x1, y1 = self.box
        return (x0 + x1) // 2, (y0 + y1) // 2

    def label(self):
        return self.text or self.desc


class Device:
    def __init__(self):
        OUT.mkdir(exist_ok=True)
        self.n = 0
        self.size = self._size()

    def _size(self):
        out = sh("adb", "shell", "wm", "size")
        w, h = re.search(r"(\d+)x(\d+)", out).groups()
        return int(w), int(h)

    # --- looking
    def shot(self, name):
        self.n += 1
        path = OUT / f"{self.n:02d}-{name}.png"
        with open(path, "wb") as f:
            f.write(subprocess.run(["adb", "exec-out", "screencap", "-p"], capture_output=True).stdout)
        return path

    def nodes(self):
        sh("adb", "shell", "uiautomator", "dump", "/sdcard/ui.xml", check=False)
        xml = sh("adb", "shell", "cat", "/sdcard/ui.xml", check=False)
        try:
            root = ET.fromstring(xml[xml.index("<"):])
        except Exception:
            return []
        return [Node(e) for e in root.iter("node")]

    def texts(self):
        return [n.label() for n in self.nodes() if n.label()]

    def find(self, label, exact=False):
        for n in self.nodes():
            t = n.label()
            if t and ((t == label) if exact else (label.lower() in t.lower())):
                return n
        return None

    def wait_for(self, label, seconds=30, exact=False):
        end = time.time() + seconds
        while time.time() < end:
            n = self.find(label, exact)
            if n:
                return n
            time.sleep(1)
        return None

    # --- acting
    def tap(self, x, y):
        sh("adb", "shell", "input", "tap", str(int(x)), str(int(y)))
        time.sleep(0.6)

    def tap_text(self, label, exact=False, seconds=15):
        n = self.wait_for(label, seconds, exact)
        if not n:
            raise RuntimeError(f"nothing on screen says {label!r}: {self.texts()}")
        self.tap(*n.centre)
        return n

    def swipe(self, x0, y0, x1, y1, ms=300):
        sh("adb", "shell", "input", "swipe", *(str(int(v)) for v in (x0, y0, x1, y1, ms)))
        time.sleep(0.5)

    def press(self, x, y, ms=900):
        self.swipe(x, y, x, y, ms)

    def key(self, name):
        sh("adb", "shell", "input", "keyevent", name)
        time.sleep(0.4)

    def type(self, text):
        sh("adb", "shell", "input", "text", text.replace(" ", "%s"))

    # --- the app
    def settle(self):
        """A freshly booted emulator often shows 'isn't responding' dialogs: wait them out."""
        for _ in range(40):
            texts = self.texts()
            if any("isn't responding" in t or "not responding" in t for t in texts):
                n = self.find("Wait", exact=True)
                if n:
                    self.tap(*n.centre)
                time.sleep(3)
            else:
                return

    def launch(self):
        time.sleep(30)
        self.settle()
        for attempt in range(4):
            sh("adb", "shell", "monkey", "-p", PKG, "-c", "android.intent.category.LAUNCHER", "1")
            time.sleep(8)
            self.settle()
            # el aviso de una versión más nueva tapa el inicio: se deja para después
            later = self.wait_for("Después", 6, exact=True)
            if later:
                self.tap(*later.centre)
            if self.wait_for("Nuevo video", 40):
                return
            sh("adb", "shell", "am", "force-stop", PKG)
        raise RuntimeError("the app never showed its home screen")

    def crashes(self):
        log = sh("adb", "logcat", "-d", "-b", "crash", check=False)
        return log.strip()

    def log(self, name="logcat.txt"):
        (OUT / name).write_text(sh("adb", "logcat", "-d", check=False, timeout=60))

    def start_recording(self, name="screen.mp4"):
        self.rec = subprocess.Popen(["adb", "shell", "screenrecord", "--time-limit", "170", "--bit-rate", "4000000", f"/sdcard/{name}"])
        self.rec_name = name

    def stop_recording(self):
        if not self.rec:
            return
        self.rec = None
        subprocess.run(["adb", "shell", "pkill", "-2", "screenrecord"], capture_output=True)
        time.sleep(3)
        sh("adb", "pull", f"/sdcard/{self.rec_name}", str(OUT / self.rec_name), check=False)


def dump(d, tag):
    """A screenshot and the labelled things on screen, so a run can be read afterwards."""
    d.shot(tag)
    lines = []
    for n in d.nodes():
        if n.label() or n.clickable:
            lines.append(f"{n.box} {'*' if n.clickable else ' '} {n.label()!r}")
    text = "\n".join(lines)
    (OUT / f"{d.n:02d}-{tag}.txt").write_text(text)
    print(f"--- {tag}\n{text}")


def scroll_tap(d, label, y=2250, exact=True, tries=6):
    """Taps a toolbar item, sliding the toolbar sideways until it is in view."""
    w, _ = d.size
    for _ in range(tries):
        n = d.find(label, exact)
        if n and n.box[0] >= 0 and n.box[2] <= w + 1:
            d.tap(*n.centre)
            return n
        d.swipe(w * 0.85, y, w * 0.25, y, 250)
    # el deslizón rápido puede pasarse de un botón: se regresa al inicio y se busca otra vez despacio
    for _ in range(tries):
        d.swipe(w * 0.2, y, w * 0.95, y, 200)
    for _ in range(tries * 3):
        n = d.find(label, exact)
        if n and n.box[0] >= w * 0.11 and n.box[2] <= w * 0.86:
            d.tap(*n.centre)
            return n
        d.swipe(w * 0.7, y, w * 0.45, y, 900)
    raise RuntimeError(f"no toolbar item {label!r}: {d.texts()}")


def clip_lanes(d, x=540, top=1700, bottom=2140):
    """Where the playhead crosses a clip: the middle of each run of clip-coloured pixels down the playhead
    (the timeline is drawn on a canvas, so it is read from the picture)."""
    from PIL import Image

    path = d.shot("lanes")
    im = Image.open(path).convert("RGB")
    runs, start = [], None
    for y in range(top, bottom):
        r, g, b = im.getpixel((x + 6, y))  # a little off the playhead line itself
        orange = r > 190 and 110 < g < 175 and b < 60
        if orange and start is None:
            start = y
        if not orange and start is not None:
            if y - start > 30:
                runs.append((start + y) // 2)
            start = None
    return runs
