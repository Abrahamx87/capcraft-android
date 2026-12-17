"""La nube de Exynos: Yo → Nube abre la hoja de configuración, y Proyectos → Importar → Traer de la nube
la abre también cuando falta configurarla. No escribe ningún token: solo mira que todo aparezca."""
import time

from device import dump


def run(d):
    d.launch()
    d.tap_text("Yo", exact=True)
    time.sleep(2)
    dump(d, "yo")
    if not d.find("Sin configurar"):
        raise RuntimeError("la fila Nube no dice 'Sin configurar'")
    d.tap_text("Nube", exact=True)
    time.sleep(2)
    dump(d, "hoja-nube")
    if not d.find("Nube de Exynos"):
        raise RuntimeError("Yo → Nube no abrió la hoja de la nube")
    # sin datos guardados no hay nada que olvidar
    if d.find("Olvidar los datos"):
        raise RuntimeError("ofrece olvidar datos que no existen")
    # cerrar la hoja: atrás, y si sigue abierta, un toque fuera de ella
    d.key("KEYCODE_BACK")
    time.sleep(1)
    if d.find("Nube de Exynos"):
        w, h = d.size
        d.tap(w // 2, 250)
        time.sleep(1)
    dump(d, "tras-cerrar")

    d.tap_text("Proyectos", exact=True)
    time.sleep(2)
    d.tap_text("Importar proyecto", exact=True)
    time.sleep(2)
    dump(d, "importar")
    d.tap_text("Traer de la nube", exact=True)
    time.sleep(2)
    dump(d, "traer-sin-configurar")
    if not d.find("Nube de Exynos"):
        raise RuntimeError("Traer de la nube sin configurar no abrió la hoja de la nube")
    print("NUBE OK")
