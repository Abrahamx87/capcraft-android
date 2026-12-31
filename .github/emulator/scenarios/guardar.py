"""La app se cierra de golpe a media edición y el trabajo sigue ahí al volver."""
import json
import time

from device import PKG, dump, sh
from explore import open_editor
from texts import add_text

PUNTOS = {}


def projects():
    """Lo que dicen los textos de cada proyecto guardado."""
    out = {}
    for path in sh("adb", "shell", f"ls /data/data/{PKG}/files/projects/*/concat.json", check=False).split():
        try:
            doc = json.loads(sh("adb", "shell", "cat", path))
        except ValueError:
            out[path] = None  # un documento a medias es trabajo perdido
            continue
        out[path] = [c["text"]["content"] for t in doc["timelines"] for c in t["clips"] if c.get("text")]
    return out


def run(d):
    raise RuntimeError("ensayo: falla puesta a propósito para ver que el semáforo frena")
    sh("adb", "root", check=False)
    time.sleep(5)
    sh("adb", "wait-for-device")
    open_editor(d)
    add_text(d, "NOPERDER")
    time.sleep(4)
    # -9: la app no alcanza a despedirse ni a guardar, como cuando Android la mata por memoria
    pid = sh("adb", "shell", "pidof", PKG).strip()
    sh("adb", "shell", "kill", "-9", *pid.split())
    time.sleep(2)
    now = projects()
    print("GUARDADO:", now)
    if not now or None in now.values() or not any("NOPERDER" in t for t in now.values()):
        raise RuntimeError(f"MAL: el texto no quedó guardado: {now}")
    print("BIEN: el texto quedó guardado aunque la app se cerró de golpe")

    d.launch()
    d.tap_text("Proyectos", exact=True)
    time.sleep(3)
    dump(d, "proyectos")
    w, h = d.size
    more = d.find("More", exact=True) or d.find("Más", exact=True)
    if not more:
        raise RuntimeError(f"MAL: el proyecto no está en la lista: {d.texts()}")
    d.tap(w * 0.15, more.centre[1])
    if not d.wait_for("Exportar", 60, exact=True):
        raise RuntimeError(f"MAL: el proyecto no abre: {d.texts()}")
    time.sleep(3)
    dump(d, "abierto-otra-vez")
    if not any(t and "NOPERDER" in t for t in projects().values()):
        raise RuntimeError("MAL: al volver a abrir se perdió el texto")
    PUNTOS[6] = True
    print("BIEN: el proyecto se vuelve a abrir con su texto")
