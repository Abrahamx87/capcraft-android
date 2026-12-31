"""Exportar desde la app: se sale a media exportación y Exynos sigue vivo, trabajando en primer plano, y al terminar avisa.
El emulador no tiene chip de video y su codificador no termina (decisiones/2026-12-31-exportar-en-el-emulador.md), así
que aquí el aviso esperado es «No se pudo terminar»; si algún día termina, también se mide el archivo. El video en sí se
revisa en Linux con pruebas/exportar_motor.py."""
import time
from pathlib import Path

import proyecto
from device import PKG, dump, sh

PUNTOS = {}
ROOT = f"/data/data/{PKG}/files/projects/pexportar"


def install():
    sh("adb", "root", check=False)
    time.sleep(5)
    sh("adb", "wait-for-device")
    here = Path("proyecto-exportar")
    proyecto.project(ROOT.replace("/data/data/", "/data/user/0/"), here)
    sh("adb", "shell", "mkdir", "-p", f"{ROOT}/media")
    sh("adb", "push", str(here / "concat.json"), f"{ROOT}/concat.json")
    for f in sorted((here / "media").iterdir()):
        sh("adb", "push", str(f), f"{ROOT}/media/{f.name}")
    owner = sh("adb", "shell", "stat", "-c", "%u:%g", f"/data/data/{PKG}").strip()
    sh("adb", "shell", "chown", "-R", owner, f"/data/data/{PKG}/files")
    sh("adb", "shell", "restorecon", "-R", f"/data/data/{PKG}/files", check=False)


def exports():
    return [f for f in sh("adb", "shell", "ls /sdcard/Movies/Exynos 2>/dev/null", check=False).split() if f.endswith(".mp4") and not f.startswith(".")]


def point(n, ok, what):
    """Un punto de la tabla se cumple solo si se cumplen todas sus comprobaciones."""
    print(("BIEN: " if ok else "MAL: ") + f"[{n}] {what}", flush=True)
    PUNTOS[n] = PUNTOS.get(n, True) and bool(ok)


def pid():
    return sh("adb", "shell", "pidof", PKG, check=False).strip()


def told():
    """Cómo dice la notificación que terminó, o nada si sigue."""
    shown = sh("adb", "shell", "dumpsys", "notification", "--noredact", check=False)
    return next((words for words in ("Video exportado", "No se pudo terminar") if words in shown), None)


def run(d):
    d.launch()
    sh("adb", "shell", "am", "force-stop", PKG)
    install()
    d.launch()
    if not d.find("Prueba de exportar"):
        d.tap_text("Proyectos", exact=True)
        time.sleep(2)
    d.tap_text("Prueba de exportar")
    d.wait_for("Exportar", 60)
    time.sleep(6)
    dump(d, "editor")
    before, mine = exports(), pid()

    d.tap_text("Exportar", exact=True)
    point(5, d.wait_for("Seguir editando", 40) is not None, "la exportación empieza")
    d.shot("exportando")
    sh("adb", "shell", "input", "keyevent", "KEYCODE_HOME")
    time.sleep(3)
    services = sh("adb", "shell", "dumpsys", "activity", "services", PKG, check=False)
    point(5, "JobService" in services and "isForeground=true" in services, "fuera de la app, Android la deja seguir trabajando")
    start, end = time.time(), None
    while time.time() - start < 900 and not end:
        time.sleep(3)
        end = told()
    d.shot("fuera-de-la-app")
    point(5, end is not None, f"al terminar avisa con una notificación («{end}», {time.time() - start:.0f} s)")
    point(5, mine != "" and pid() == mine, "la app nunca se cerró")
    new = [f for f in exports() if f not in before]
    if end == "Video exportado":
        sh("adb", "pull", f"/sdcard/Movies/Exynos/{new[0]}", "out/exportado.mp4", timeout=300)
        for _, ok, what in proyecto.check("out/exportado.mp4", (1080, 1920), 60):
            point(5, ok, what)
    else:
        point(5, not new, "y no deja en la galería un video a medias")
    if not all(PUNTOS.values()):
        raise RuntimeError("el punto 5 no se cumple")
    print("EXPORTAR OK")
