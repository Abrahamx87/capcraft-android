"""Empalme (modo de fusión) en textos: un título suelto tiene el botón, y en subtítulos la Diferencia
llega a todos los demás en un solo paso, se ve en la vista previa, se guarda y se deshace."""
import json
import time
from pathlib import Path

from PIL import Image

from device import PKG, dump, scroll_tap, sh
from explore import open_editor
from texts import add_text

HERE = Path(__file__).resolve().parent.parent / "fusion"
ROOT = f"/data/data/{PKG}/files/projects/pfusion"


def must(ok, what):
    print(("BIEN: " if ok else "MAL: ") + what, flush=True)
    if not ok:
        raise RuntimeError(what)


def install():
    sh("adb", "root", check=False)
    time.sleep(5)
    sh("adb", "wait-for-device")
    doc = Path("out/pfusion.json")
    doc.write_text((HERE / "concat.json").read_text().replace("@PROYECTO@", ROOT.replace("/data/data/", "/data/user/0/")))
    sh("adb", "shell", "mkdir", "-p", f"{ROOT}/media")
    sh("adb", "push", str(doc), f"{ROOT}/concat.json")
    sh("adb", "push", "media/sample.mp4", f"{ROOT}/media/sample.mp4")
    owner = sh("adb", "shell", "stat", "-c", "%u:%g", f"/data/data/{PKG}").strip()
    sh("adb", "shell", "chown", "-R", owner, f"/data/data/{PKG}/files")
    sh("adb", "shell", "restorecon", "-R", f"/data/data/{PKG}/files", check=False)
    doc.unlink()


def saved():
    """La fusión y la opacidad de cada texto en el proyecto guardado."""
    time.sleep(2.5)
    doc = json.loads(sh("adb", "shell", "cat", f"{ROOT}/concat.json"))
    return {c["id"]: (c.get("blend") or "normal") for t in doc["timelines"] for c in t["clips"] if c.get("text")}


def white(d, tag):
    """Cuánto blanco puro hay en el centro de la vista previa: las letras sin fusión."""
    im = Image.open(d.shot(tag)).convert("RGB")
    w, h = im.size
    box = im.crop((int(w * .3), int(h * .2), int(w * .7), int(h * .45)))
    return sum(1 for r, g, b in box.getdata() if min(r, g, b) > 245)


def run(d):
    # un título suelto, en un proyecto nuevo
    open_editor(d)
    add_text(d, "UNO")
    scroll_tap(d, "Empalme")
    time.sleep(1.5)
    dump(d, "titulo-empalme")
    must(d.find("Oscurecer", exact=True) is not None or d.find("Normal", exact=True) is not None, "un título abre Empalme")
    must(d.find("Aplicar a todos los subtítulos") is None, "un título suelto no ofrece aplicar a todos")
    sh("adb", "shell", "am", "force-stop", PKG)

    install()
    d.launch()
    if not d.find("Prueba de fusion"):
        d.tap_text("Proyectos", exact=True)
        time.sleep(2)
    d.tap_text("Prueba de fusion")
    time.sleep(6)
    dump(d, "editor")
    w, h = d.size
    d.tap(w // 2, int(h * .32))
    time.sleep(1.5)
    before = white(d, "normal")
    scroll_tap(d, "Empalme")
    time.sleep(1.5)
    dump(d, "empalme")
    must(d.find("Aplicar a todos los subtítulos") is not None, "un subtítulo ofrece aplicar a todos")
    row = d.find("Normal", exact=True).centre[1]
    scroll_tap(d, "Diferencia", y=row)
    time.sleep(2)
    dump(d, "diferencia")
    now = saved()
    must(set(now.values()) == {"difference"}, f"la Diferencia quedó en todos: {now}")
    after = white(d, "con-diferencia")
    must(before > 500 and after < before * .7, f"se ve en la vista previa: blanco {before} -> {after}")

    d.tap_text("Undo", exact=True) if d.find("Undo", exact=True) else d.tap_text("Deshacer")
    now = saved()
    must(set(now.values()) == {"normal"}, f"un solo Deshacer la quita de todos: {now}")

    # con la opción apagada, solo el elegido
    if not d.find("Aplicar a todos los subtítulos"):
        scroll_tap(d, "Empalme")
        time.sleep(1)
    d.tap_text("Aplicar a todos los subtítulos")
    scroll_tap(d, "Diferencia", y=row)
    now = saved()
    must(sorted(now.values()) == ["difference", "normal", "normal"], f"apagada, solo cambia el elegido: {now}")
    dump(d, "solo-uno")
    print("FUSION OK")
