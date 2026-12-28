"""La Guía de letra: abre un proyecto con textos por llenar, carga un .lrc con el selector de Android,
pone una caja, una frase y toda la letra, corrige una palabra, deshace, y revisa el proyecto guardado."""
import json
import time
from pathlib import Path

from device import PKG, dump, sh

HERE = Path(__file__).resolve().parent.parent / "guia"
ROOT = f"/data/data/{PKG}/files/projects/pguia"


def must(ok, what):
    print(("BIEN: " if ok else "MAL: ") + what, flush=True)
    if not ok:
        raise RuntimeError(what)


def install():
    sh("adb", "root", check=False)
    time.sleep(5)
    sh("adb", "wait-for-device")
    doc = Path("out/pguia.json")
    doc.write_text((HERE / "concat.json").read_text().replace("@PROYECTO@", ROOT.replace("/data/data/", "/data/user/0/")))
    sh("adb", "shell", "mkdir", "-p", f"{ROOT}/media")
    sh("adb", "push", str(doc), f"{ROOT}/concat.json")
    sh("adb", "push", "media/sample.mp4", f"{ROOT}/media/sample.mp4")
    owner = sh("adb", "shell", "stat", "-c", "%u:%g", f"/data/data/{PKG}").strip()
    sh("adb", "shell", "chown", "-R", owner, f"/data/data/{PKG}/files")
    sh("adb", "shell", "restorecon", "-R", f"/data/data/{PKG}/files", check=False)
    sh("adb", "push", str(HERE / "cancion.lrc"), "/sdcard/Download/cancion.lrc")
    doc.unlink()


def saved():
    """Lo que dice cada texto en el proyecto guardado."""
    time.sleep(2.5)
    doc = json.loads(sh("adb", "shell", "cat", f"{ROOT}/concat.json"))
    return {c["id"]: c["text"]["content"] for t in doc["timelines"] for c in t["clips"] if c.get("text")}


def count(d, label):
    return sum(1 for n in d.nodes() if n.label() == label)


def run(d):
    # se abre una vez para que exista la carpeta de la app, y se cierra para dejarle el proyecto
    d.launch()
    sh("adb", "shell", "am", "force-stop", PKG)
    install()
    d.launch()
    if not d.find("Prueba de la Guia"):
        d.tap_text("Proyectos", exact=True)
        time.sleep(2)
    d.tap_text("Prueba de la Guia")
    time.sleep(6)
    dump(d, "editor")
    before = saved()

    d.tap_text("Guía", exact=True)
    time.sleep(2)
    dump(d, "sin-letra")
    must(d.find("Elegir archivo .lrc") is not None, "sin letra, la Guía pide el .lrc")
    d.tap_text("Elegir archivo .lrc")
    time.sleep(4)
    dump(d, "selector")
    if not d.find("cancion.lrc"):
        # el selector abre en Recientes: Descargas está en su menú
        d.tap_text("Show roots", seconds=8)
        time.sleep(1.5)
        d.tap_text("Downloads", exact=True)
        time.sleep(2)
        dump(d, "descargas")
    # exacto: el botón de vista previa también lleva el nombre del archivo
    d.tap_text("cancion.lrc", exact=True)
    must(d.wait_for("de 5", 15) is not None, "la letra se cargó y son 5 frases")
    dump(d, "frase-1")
    must(d.find("Frase 1", exact=True) is not None, "empieza en la frase del cabezal")
    must(d.find("LA CIUDAD DUERME") is not None and d.find("NOSOTROS") is not None, "dice qué va en cada caja")

    d.tap_text("Poner", exact=True)
    time.sleep(1.5)
    dump(d, "una-puesta")
    must(count(d, "Puesto") == 1, "Poner llena solo su caja")

    d.tap_text("Siguiente", exact=True)
    time.sleep(1.5)
    must(d.find("Frase 2", exact=True) is not None, "Siguiente lleva a la frase 2")
    d.tap_text("Poner todo", exact=True)
    time.sleep(1.5)
    dump(d, "frase-2")
    must(d.find("Frase lista") is not None, "Poner todo llena la frase")
    now = saved()
    must(sorted(v for k, v in now.items() if before[k] != v) == ["FRENOS", "LA CIUDAD DUERME", "NO HAY"], f"el proyecto guardó esos textos: {now}")

    # corregir una palabra mal escrita, con el teclado
    d.tap_text("Siguiente", exact=True)
    time.sleep(1.5)
    d.tap_text("LUCES DE COLRES")
    time.sleep(1.5)
    d.key("KEYCODE_MOVE_END")
    for _ in range(3):
        d.key("KEYCODE_DEL")
    d.type("ORES")
    time.sleep(1)
    dump(d, "teclado")
    must(d.find("LUCES DE COLORES") is not None, "la palabra se corrige en la Guía")
    sh("adb", "shell", "input", "keyevent", "KEYCODE_ENTER")
    time.sleep(1.5)

    d.tap_text("Poner toda la letra", exact=True)
    time.sleep(2)
    dump(d, "todas")
    must(d.find("Toda la letra está puesta") is not None, "Poner toda la letra llena lo que falta")
    now = saved()
    words = sorted(now.values())
    want = sorted(["LA CIUDAD DUERME", "NOSOTROS", "NO HAY", "FRENOS", "LUCES DE COLORES", "BRILLANDO", "MOTORES",
                   "TODA LA MADRUGADA", "LA", "AVENIDA", "AVENIDA", "ES MÍA", "@EJEMPLO"])
    must(words == want, f"todo quedó en su lugar, la palabra repetida dos veces y la marca igual: {words}")

    # un solo Deshacer quita la letra completa, no una caja
    d.tap_text("Undo", exact=True) if d.find("Undo", exact=True) else d.tap_text("Deshacer")
    time.sleep(2)
    dump(d, "deshecho")
    now = saved()
    must("LUCES DE COLORES" not in now.values() and "NO HAY" in now.values(), f"Deshacer quita ese paso completo: {now}")

    # cerrar y volver a abrir: la letra y la corrección siguen ahí
    d.tap_text("Done", exact=True)
    time.sleep(1.5)
    dump(d, "cerrada")
    must(d.find("Poner toda la letra") is None, "el panel se cierra")
    d.tap_text("Guía", exact=True)
    time.sleep(2)
    dump(d, "otra-vez")
    must(d.find("LUCES DE COLORES") is not None, "la letra y la corrección se quedaron guardadas")
    d.tap_text("Poner toda la letra", exact=True)
    time.sleep(1.5)
    d.tap_text("Done", exact=True)
    time.sleep(1)
    d.shot("final")
    print("GUIA OK")
