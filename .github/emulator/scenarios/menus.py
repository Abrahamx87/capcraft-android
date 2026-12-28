"""Un paseo por todos los menús, hojas y avisos de la app, uno por uno, para verlos juntos."""
import time

from device import dump, scroll_tap, sh
from explore import attempt, open_editor
from texts import add_text


def look(d, tag, wait=1.6):
    time.sleep(wait)
    dump(d, tag)


def back(d, n=1):
    for _ in range(n):
        d.key("KEYCODE_BACK")
        time.sleep(0.9)


def home(d):
    d.launch()
    look(d, "inicio")
    d.tap_text("Proyectos", exact=True)
    look(d, "proyectos")
    attempt(d, "más", lambda: d.tap_text("More" if d.find("More", exact=True) else "Más", exact=True, seconds=5))
    look(d, "menu-proyecto")
    attempt(d, "renombrar", lambda: d.tap_text("Renombrar", seconds=5))
    look(d, "renombrar")
    back(d, 2)
    if not d.find("Papelera", exact=True):
        d.tap_text("Proyectos", exact=True)
        time.sleep(1)
    attempt(d, "importar", lambda: d.tap_text("Traer", exact=True, seconds=5))
    look(d, "importar")
    back(d)
    attempt(d, "papelera", lambda: d.tap_text("Papelera", exact=True, seconds=5))
    look(d, "papelera")
    attempt(d, "yo", lambda: d.tap_text("Yo", exact=True, seconds=5))
    look(d, "yo")
    for label in ("Conectar mi nube", "Liberar espacio", "Algo no funciona", "Actualizaciones"):
        if attempt(d, label, lambda: d.tap_text(label, seconds=4)):
            look(d, f"yo-{label.lower()}")
            back(d)
            if not d.find("Licencias"):
                attempt(d, "yo", lambda: d.tap_text("Yo", exact=True, seconds=4))


def root(d):
    """Vuelve a la barra principal del editor."""
    for _ in range(5):
        if d.find("Relación", exact=False) or (d.find("Guía", exact=True) and d.find("Exportar", exact=True)):
            return
        done = d.find("Done", exact=True) or d.find("Listo", exact=True)
        if done:
            d.tap(*done.centre)
            time.sleep(0.8)
        else:
            back(d)
        if d.find("Nuevo video"):
            raise RuntimeError("se salió del editor")


def open_root(d, label):
    root(d)
    w, _ = d.size
    for _ in range(2):
        d.swipe(w * 0.2, 2250, w * 0.95, 2250, 200)
    scroll_tap(d, label)


def run(d):
    open_editor(d)
    look(d, "editor")
    attempt(d, "exportar opciones", lambda: d.tap_text("1080", seconds=4))
    look(d, "exportar-hoja")
    back(d)
    for label in ("Audio", "Texto", "Efectos", "Superposición", "Fondo"):
        if attempt(d, label, lambda: open_root(d, label)):
            look(d, f"barra-{label.lower()}")
    for label in ("Subtítulos", "Filtros", "Ajustar", "Stickers", "Transcripción", "Guía"):
        if attempt(d, label, lambda: open_root(d, label)):
            look(d, f"hoja-{label.lower()}", 3)
    for group, items in {"Audio": ("Sonidos", "Efectos de sonido", "Grabar", "Texto a audio"), "Texto": ("Dibujar", "Letra automática"), "Fondo": ("Color", "Imagen", "Desenfoque")}.items():
        for item in items:
            if attempt(d, group, lambda: open_root(d, group)):
                time.sleep(1)
                if attempt(d, item, lambda: scroll_tap(d, item)):
                    look(d, f"{group.lower()}-{item.lower()}", 3)
    attempt(d, "editar", lambda: open_root(d, "Editar"))
    look(d, "barra-clip")
    w, _ = d.size
    for i in range(5):
        d.swipe(w * 0.9, 2250, w * 0.1, 2250, 250)
        look(d, f"barra-clip-{i}", 0.8)
    for label in ("Volumen", "Máscara", "Opacidad", "Calidad de video", "Retoque", "Desenfoque de movimiento", "Estabilizar"):
        for _ in range(5):
            d.swipe(w * 0.2, 2250, w * 0.95, 2250, 150)
        if attempt(d, label, lambda: scroll_tap(d, label, tries=9)):
            look(d, f"clip-{label.lower()}", 2.5)
            done = d.find("Done", exact=True) or d.find("Listo", exact=True)
            d.tap(*done.centre) if done else back(d)
            time.sleep(1)
    attempt(d, "salir", lambda: back(d, 3))
    sh("adb", "shell", "am", "force-stop", "io.github.artcraftandroid.capcraft")
    home(d)
    print("MENUS OK")
