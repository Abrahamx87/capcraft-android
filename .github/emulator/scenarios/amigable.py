"""Los menús pensados para cualquiera: la pestaña Nube contra una nube de mentira (descargar, poner al
día, elegir cuando cambió en los dos lados), los menús de Inicio, y Exportar y Todo en el editor."""
import io
import json
import time
from pathlib import Path

from PIL import Image, ImageDraw

from device import PKG, dump, sh
from explore import attempt
from fakecloud import PORT, Cloud
from marco import must
from menus import back, look

DOC = (Path(__file__).resolve().parent.parent / "guia" / "concat.json").read_text()


def picture():
    im = Image.new("RGB", (480, 854), (24, 20, 60))
    draw = ImageDraw.Draw(im)
    for i in range(9):
        draw.ellipse((40 * i, 90 * i, 40 * i + 200, 90 * i + 200), fill=(40 + 24 * i, 90, 220 - 18 * i))
    out = io.BytesIO()
    im.save(out, "JPEG")
    return out.getvalue()


def seed(cloud, folder, name, video):
    root = f"proyectos/{folder}"
    doc = json.loads(DOC)
    doc["name"] = name
    cloud.put(f"{root}/media/sample.mp4", video)
    cloud.put(f"{root}/portada.jpg", picture())
    cloud.put(f"{root}/concat.json", json.dumps(doc))
    cloud.put(f"{root}/proyecto.json", json.dumps({"nombre": name}))


def rename_there(cloud, folder, name):
    path = f"proyectos/{folder}/concat.json"
    doc = json.loads(cloud.files[path])
    doc["name"] = name
    cloud.put(path, json.dumps(doc))
    cloud.put(f"proyectos/{folder}/proyecto.json", json.dumps({"nombre": name}))


def connect():
    """Los datos de la nube, puestos por fuera: apunta a la nube de mentira."""
    sh("adb", "root", check=False)
    time.sleep(5)
    sh("adb", "wait-for-device")
    sh("adb", "reverse", f"tcp:{PORT}", f"tcp:{PORT}")
    prefs = Path("out/nube.xml")
    prefs.write_text(
        "<?xml version='1.0' encoding='utf-8' standalone='yes' ?>\n<map>\n"
        "<string name=\"token\">prueba-de-mentira-000000</string>\n<string name=\"repo\">prueba/nube</string>\n"
        f"<string name=\"api\">http://127.0.0.1:{PORT}</string>\n</map>\n")
    home = f"/data/data/{PKG}"
    sh("adb", "shell", "mkdir", "-p", f"{home}/shared_prefs")
    sh("adb", "push", str(prefs), f"{home}/shared_prefs/nube.xml")
    owner = sh("adb", "shell", "stat", "-c", "%u:%g", home).strip()
    sh("adb", "shell", "chown", "-R", owner, f"{home}/shared_prefs")
    sh("adb", "shell", "restorecon", "-R", f"{home}/shared_prefs", check=False)
    prefs.unlink()


def shelf(d, name):
    d.tap_text("Proyectos", exact=True)
    time.sleep(1)
    d.tap_text(name, exact=True)
    time.sleep(1.5)


def cloud_again(d):
    shelf(d, "Nube")
    attempt(d, "revisar", lambda: d.tap_text("Revisar la nube", exact=True, seconds=6))
    time.sleep(3)


def more(d, name):
    """Abre el menú ••• de un proyecto."""
    row = d.wait_for(name, 10)
    dots = [n for n in d.nodes() if n.label() in ("More", "Más")]
    near = min(dots, key=lambda n: abs(n.centre[1] - row.centre[1]))
    d.tap(*near.centre)
    time.sleep(1.2)


def rename_here(d, old, new):
    shelf(d, "Este celular")
    more(d, old)
    d.tap_text("Renombrar", exact=True)
    time.sleep(1.5)
    d.key("KEYCODE_MOVE_END")
    for _ in range(len(old) + 2):
        d.key("KEYCODE_DEL")
    d.type(new)
    time.sleep(0.8)
    d.tap_text("Guardar nombre", exact=True)
    time.sleep(2)


def run(d):
    d.launch()
    look(d, "inicio")
    shelf(d, "Nube")
    look(d, "nube-sin-conectar")
    must(d.find("Conectar mi nube") is not None, "sin conectar, la Nube dice qué es y ofrece conectarla")
    d.tap_text("Conectar mi nube", exact=True)
    look(d, "conectar")
    must(d.find("Pégala aquí") is not None, "la hoja de conexión explica los pasos")
    sh("adb", "shell", "am", "force-stop", PKG)

    cloud = Cloud()
    video = Path("media/sample.mp4").read_bytes()
    seed(cloud, "p1700000000001", "Lyric de prueba", video)
    seed(cloud, "p1700000000002", "Fuga pa Cali 3 - Lyric (plantilla vertical para reels)", video)
    connect()
    d.launch()
    shelf(d, "Nube")
    must(d.wait_for("Lyric de prueba", 20) is not None, "la Nube lista los proyectos por su nombre")
    look(d, "nube")
    must(d.find("Fuga pa Cali 3 - Lyric (plantilla vertical para reels)", exact=True) is not None, "el nombre largo está completo")
    must(not any("p17000" in t for t in d.texts()), "ningún código a la vista")
    must(d.find("Solo en la nube") is not None and d.find("Descargar", exact=True) is not None, "dice que solo está en la nube y ofrece descargarlo")

    row = d.find("Lyric de prueba")
    button = min((n for n in d.nodes() if n.label() == "Descargar"), key=lambda n: abs(n.centre[1] - row.centre[1]))
    d.tap(*button.centre)
    time.sleep(0.5)
    dump(d, "descargando")
    must(d.wait_for("Al día", 40, exact=True) is not None, "se descarga y queda al día")
    must(len(cloud.pieces) > 5, f"los archivos bajan en pedazos: {len(cloud.pieces)}")
    look(d, "nube-al-dia")

    # abrirlo y salir sin tocar nada no es un cambio
    d.tap_text("Lyric de prueba", exact=True)
    d.wait_for("Exportar", 40)
    look(d, "editor", 6)
    d.tap_text("1080P", seconds=6)
    look(d, "exportar", 2)
    must(d.find("Instagram y TikTok") is not None and d.find("WhatsApp") is not None, "Exportar pregunta para qué es")
    d.tap_text("Instagram y TikTok", exact=True)
    look(d, "exportar-instagram", 1)
    d.tap_text("A mi gusto", exact=True)
    look(d, "exportar-a-mi-gusto", 1)
    back(d)
    d.tap_text("Todo", exact=True)
    look(d, "todas-las-herramientas", 1.5)
    must(d.find("Todas las herramientas") is not None, "Todo abre la hoja con todas")
    back(d)
    attempt(d, "editar", lambda: d.tap_text("Editar", exact=True))
    time.sleep(1.5)
    attempt(d, "todo del clip", lambda: d.tap_text("Todo", exact=True))
    look(d, "todas-del-clip", 1.5)
    back(d)
    sh("adb", "shell", "input", "keyevent", "KEYCODE_HOME")
    time.sleep(4)
    sh("adb", "shell", "am", "force-stop", PKG)
    d.launch()
    cloud_again(d)
    look(d, "nube-tras-abrir")
    if not d.find("Al día", exact=True):
        here = sh("adb", "shell", "cat", f"/data/data/{PKG}/files/projects/p1700000000001/concat.json")
        base = sh("adb", "shell", "cat", f"/data/data/{PKG}/files/nube/p1700000000001.json")
        Path("out/aqui.json").write_text(here)
        Path("out/base.json").write_text(base)
    must(d.find("Al día", exact=True) is not None, "abrir y cerrar sin tocar nada no cuenta como cambio")

    rename_there(cloud, "p1700000000001", "Lyric corregido")
    cloud_again(d)
    must(d.find("Hay una versión nueva") is not None, "avisa que en la nube hay una versión más nueva")
    d.tap_text("Actualizar", exact=True)
    look(d, "preguntar-actualizar")
    # el del aviso es el último: el de la fila queda debajo
    d.tap(*[n for n in d.nodes() if n.label() == "Actualizar"][-1].centre)
    must(d.wait_for("Al día", 30, exact=True) is not None, "actualizar lo deja al día")
    shelf(d, "Este celular")
    look(d, "este-celular")
    must(d.find("Lyric corregido") is not None, "el celular tiene la versión de la nube")

    rename_here(d, "Lyric corregido", "Lyric mio")
    more(d, "Lyric mio")
    look(d, "menu-proyecto")
    cloud.puts.clear()
    d.tap_text("Poner al día con la nube", exact=True)
    time.sleep(6)
    names = [p.rsplit("/", 1)[-1] for p in cloud.puts]
    # la copia ligera (media/proxy/) se llama igual que el video y sí puede ir, la primera vez que el celular la tiene lista
    must("concat.json" in names and not any(p.endswith("/media/sample.mp4") for p in cloud.puts), f"sube solo lo que cambió: {cloud.puts}")
    must(json.loads(cloud.files["proyectos/p1700000000001/concat.json"])["name"] == "Lyric mio", "la nube recibió el cambio")
    must(PKG.encode() not in cloud.files["proyectos/p1700000000001/concat.json"], "lo que sube no lleva rutas del celular")

    rename_there(cloud, "p1700000000001", "Lyric de la nube")
    rename_here(d, "Lyric mio", "Lyric del celular")
    cloud_again(d)
    must(d.find("Cambió en los dos lados") is not None, "avisa cuando cambió en los dos lados")
    look(d, "dos-lados")
    more_before = cloud.files["proyectos/p1700000000001/concat.json"]
    d.tap_text("Elegir", exact=True)
    look(d, "elegir")
    d.tap_text("Guardar las dos", exact=True)
    time.sleep(8)
    shelf(d, "Este celular")
    look(d, "las-dos")
    must(d.find("Lyric de la nube") is not None and d.find("mi versión") is not None, "quedan las dos versiones")
    must(cloud.files["proyectos/p1700000000001/concat.json"] == more_before, "la de la nube no se pisó")

    attempt(d, "traer", lambda: d.tap_text("Traer", exact=True))
    look(d, "traer")
    back(d)
    more(d, "Lyric de la nube")
    attempt(d, "eliminar", lambda: d.tap_text("Eliminar", exact=True))
    look(d, "eliminar")
    attempt(d, "sí", lambda: d.tap_text("Eliminar", exact=True))
    time.sleep(2)
    d.tap_text("Papelera", exact=True)
    look(d, "papelera")
    attempt(d, "abrir papelera", lambda: more(d, "Lyric de la nube"))
    look(d, "menu-papelera")
    back(d)
    d.tap_text("Yo", exact=True)
    look(d, "yo")
    for label in ("Conexión", "Liberar espacio", "Algo no funciona", "Actualizaciones"):
        if attempt(d, label, lambda: d.tap_text(label, exact=True)):
            look(d, "yo-" + label.lower())
            back(d)

    # un proyecto que nunca se abrió aquí y no trae portada: sale con una de su video
    path = f"/data/data/{PKG}/files/projects/p1700000000003"
    sh("adb", "shell", "am", "force-stop", PKG)
    doc = json.loads(DOC)
    doc["name"] = "Fuga pa Cali 3 - Lyric sin portada para el artista"
    Path("out/sin.json").write_text(json.dumps(doc).replace("@PROYECTO@", path.replace("/data/data/", "/data/user/0/")))
    Image.new("RGB", (480, 854), (0, 0, 0)).save("out/negra.jpg")
    sh("adb", "shell", "mkdir", "-p", f"{path}/media")
    sh("adb", "push", "out/sin.json", f"{path}/concat.json")
    sh("adb", "push", "out/negra.jpg", f"{path}/cover.jpg")
    sh("adb", "push", "media/sample.mp4", f"{path}/media/sample.mp4")
    owner = sh("adb", "shell", "stat", "-c", "%u:%g", f"/data/data/{PKG}").strip()
    sh("adb", "shell", "chown", "-R", owner, path)
    sh("adb", "shell", "restorecon", "-R", path, check=False)
    d.launch()
    look(d, "inicio-con-proyectos", 12)
    shelf(d, "Este celular")
    look(d, "nombres-completos", 4)
    sh("adb", "pull", f"{path}/cover.jpg", "out/portada-nueva.jpg")
    must(max(Image.open("out/portada-nueva.jpg").convert("L").getdata()) > 100, "una portada negra se cambia por una que dice algo")

    # sin internet: se dice en palabras y se puede reintentar
    cloud.server.shutdown()
    cloud.server.server_close()
    sh("adb", "shell", "am", "force-stop", PKG)
    d.launch()
    shelf(d, "Nube")
    look(d, "sin-internet", 4)
    must(d.find("Reintentar") is not None, "sin conexión lo dice y ofrece reintentar")
    # lo mismo con el tema oscuro del teléfono, que es el que usa la app de noche
    sh("adb", "shell", "cmd", "uimode", "night", "yes")
    time.sleep(3)
    shelf(d, "Este celular")
    look(d, "oscuro")
    n = d.nodes()
    dots = [x for x in n if x.label() in ("More", "Más")]
    d.tap(*dots[0].centre)
    look(d, "oscuro-menu")
    back(d)
    d.tap_text("Yo", exact=True)
    look(d, "oscuro-yo")
    print("AMIGABLE OK", flush=True)
