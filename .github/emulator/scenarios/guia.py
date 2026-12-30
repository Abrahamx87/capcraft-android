"""La Guía de letra: abre un proyecto con textos por llenar, carga letras en varios formatos con el selector de
Android, acomoda con la voz del video una letra sin tiempos, y con un .lrc
pone una caja, una frase y toda la letra, corrige una palabra, deshace, y revisa el proyecto guardado."""
import json
import re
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
    # un modelo de voz ligero, para no bajar el grande en cada corrida
    model = Path("media/ggml-base.bin")
    sh("curl", "-sSfL", "--retry", "3", "-o", str(model), "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-base.bin", timeout=600)
    sh("adb", "shell", "mkdir", "-p", f"/data/data/{PKG}/files/engine/whisper-models")
    sh("adb", "push", str(model), f"/data/data/{PKG}/files/engine/whisper-models/ggml-base.bin", timeout=300)
    owner = sh("adb", "shell", "stat", "-c", "%u:%g", f"/data/data/{PKG}").strip()
    sh("adb", "shell", "chown", "-R", owner, f"/data/data/{PKG}/files")
    sh("adb", "shell", "restorecon", "-R", f"/data/data/{PKG}/files", check=False)
    for f in HERE.iterdir():
        if f.name != "concat.json":
            sh("adb", "push", str(f), f"/sdcard/Download/{f.name}")
    doc.unlink()


def saved():
    """Lo que dice cada texto en el proyecto guardado."""
    time.sleep(2.5)
    doc = json.loads(sh("adb", "shell", "cat", f"{ROOT}/concat.json"))
    return {c["id"]: c["text"]["content"] for t in doc["timelines"] for c in t["clips"] if c.get("text")}


def lyric():
    """La letra que guardó el proyecto: segundos y palabra."""
    text = sh("adb", "shell", "cat", f"{ROOT}/guia.lrc", check=False)
    return [(int(m) * 60 + float(s), w.strip()) for m, s, w in re.findall(r"<(\d+):([\d.]+)> ?([^<\n]*)", text)]


def pick(d, name):
    """Elige un archivo de Descargas en el selector de Android."""
    d.tap_text("Elegir archivo de letra")
    time.sleep(3)
    if not d.find(name, exact=True) and d.find("Show roots") and not d.find("Files in Download"):
        # el selector abre en Recientes: Descargas está en su menú
        d.tap_text("Show roots", seconds=8)
        time.sleep(1.5)
        d.tap_text("Downloads", exact=True)
        time.sleep(2)
    w, h = d.size
    for _ in range(4):
        if d.find(name, exact=True):
            break
        d.swipe(w // 2, int(h * 0.8), w // 2, int(h * 0.4), 500)
        time.sleep(1.5)
    # exacto: el botón de vista previa también lleva el nombre del archivo
    d.tap_text(name, exact=True)
    time.sleep(3)


def formats(d):
    want = [(float(s), w) for s, w in re.findall(r"<00:([\d.]+)>([^<\n]*?) ?(?=<|\n)", (HERE / "cancion.lrc").read_text())][:19]
    for name in ("renglones.srt", "youtube.vtt", "karaoke.ass", "apple.ttml", "whisper.json"):
        pick(d, name)
        d.shot(f"formato-{name.replace('.', '-')}")
        must(d.wait_for("de 5", 15) is not None, f"{name}: carga y son 5 frases")
        got = lyric()
        must([w for _, w in got] == [w for _, w in want], f"{name}: trae las palabras de la canción")
        slack = 0.6 if name.endswith("srt") else 0.03
        worst = max(abs(a - b) for (a, _), (b, _) in zip(got, want))
        must(worst <= slack, f"{name}: los tiempos quedan bien (el que más se aleja, {worst:.2f} s)")
        d.tap_text("Cambiar letra")
        time.sleep(1)
    dump(d, "cambiar")
    for name in ("voz.docx", "voz.pdf"):
        pick(d, name)
        dump(d, f"sin-tiempos-{name[-4:].strip('.')}")
        must(d.find("Esta letra no trae tiempos") is not None, f"{name}: saca la letra")
        text = sh("adb", "shell", "cat", f"{ROOT}/guia-letra.txt")
        must("Vamos a ver si cada palabra" in text and "Muchas gracias por escuchar." in text, f"{name}: la letra está completa")
        d.tap_text("Dejar la letra anterior")
        time.sleep(1.5)
        must(d.find("de 5") is not None, "vuelve la letra de antes")
        d.tap_text("Cambiar letra")
        time.sleep(1)

    # otra canción: se dice, y no se guarda nada
    before = lyric()
    pick(d, "otra.txt")
    d.tap_text("Acomodar con la canción")
    time.sleep(2)
    d.shot("oyendo")
    d.tap_text("Cancelar", exact=True)
    must(d.wait_for("Acomodar con la canción", 120) is not None and lyric() == before, "Cancelar para y no toca nada")
    d.tap_text("Acomodar con la canción")
    # en cuanto se cancela, otra vez: la voz de antes todavía está parando, y la app no debe cerrarse
    time.sleep(1)
    d.shot("otra-vez-oyendo")
    must(d.wait_for("no parece ser de esta canción", 400) is not None, "avisa si la letra es de otra canción")
    must(lyric() == before, "y deja la letra que había")
    d.tap_text("Dejar la letra anterior")
    time.sleep(1)
    d.tap_text("Cambiar letra")
    time.sleep(1)

    pick(d, "voz.txt")
    d.tap_text("Acomodar con la canción")
    must(d.wait_for("Letra acomodada", 400) is not None, "acomoda con la voz una letra sin tiempos")
    dump(d, "acomodada")
    got = lyric()
    print("ACOMODADA:", got)
    said = " ".join(w for _, w in got)
    must("cada palabra aparece justo cuando" in said and "gracias por escuchar" in said, "con las palabras de la letra")
    must("Prueba de voz" not in said, "sin el título, que no se dice")
    must(all(a <= b for (a, _), (b, _) in zip(got, got[1:])) and got[-1][0] - got[0][0] > 6, "repartidas en lo que dura la voz")
    d.tap_text("Cambiar letra")
    time.sleep(1)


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
    must(d.find("Elegir archivo de letra") is not None, "sin letra, la Guía la pide")
    formats(d)
    pick(d, "cancion.lrc")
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
