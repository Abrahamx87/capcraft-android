"""Installs the emulator APK, gives it a sample video, and runs one scenario from scenarios/."""
import importlib.util
import json
import sys
import traceback
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
sys.path.insert(0, str(Path(__file__).parent / "scenarios"))
from device import OUT, PKG, Device, sh  # noqa: E402

module = None

class Tee:
    def __init__(self, *streams):
        self.streams = streams

    def write(self, text):
        for st in self.streams:
            st.write(text)
            st.flush()

    def flush(self):
        pass


Path("out").mkdir(exist_ok=True)
sys.stdout = Tee(sys.stdout, open("out/stdout.txt", "a"))

scenario = sys.argv[1] if len(sys.argv) > 1 else "smoke"
OUT.mkdir(exist_ok=True)

sh("adb", "install", "-r", "-g", "dist/app-x86_64.apk", timeout=300)
for perm in ("READ_MEDIA_VIDEO", "READ_MEDIA_IMAGES", "READ_MEDIA_AUDIO", "RECORD_AUDIO", "POST_NOTIFICATIONS"):
    sh("adb", "shell", "pm", "grant", PKG, f"android.permission.{perm}", check=False)
sh("adb", "shell", "mkdir", "-p", "/sdcard/DCIM/Camera")
sh("adb", "push", "media/sample.mp4", "/sdcard/DCIM/Camera/sample.mp4")
sh("adb", "shell", "content", "call", "--uri", "content://media/", "--method", "scan_volume", "--arg", "external_primary", check=False)
sh("adb", "shell", "am", "broadcast", "-a", "android.intent.action.MEDIA_SCANNER_SCAN_FILE", "-d", "file:///sdcard/DCIM/Camera/sample.mp4", check=False)
import time as _t
_t.sleep(8)
print(sh("adb", "shell", "content", "query", "--uri", "content://media/external/video/media", "--projection", "_display_name", check=False))

# a slow emulator makes the launcher "stop responding" and its dialog covers the app: hide those dialogs
sh("adb", "shell", "settings", "put", "global", "hide_error_dialogs", "1", check=False)
sh("adb", "shell", "settings", "put", "global", "anr_show_background", "0", check=False)

d = Device()
d.start_recording()
status = 0
try:
    spec = importlib.util.spec_from_file_location(scenario, Path(__file__).parent / "scenarios" / f"{scenario}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    module.run(d)
except Exception:
    traceback.print_exc()
    (OUT / "error.txt").write_text(traceback.format_exc())
    status = 1
finally:
    try:
        d.shot("end")
    except Exception:
        pass
    d.stop_recording()
    d.log()
    crashes = d.crashes()
    (OUT / "crashes.txt").write_text(crashes or "no crashes")
    print("CRASHES:", crashes or "none")
    # lo lee pruebas/semaforo.py para armar la tabla; un cierre de la app cuenta aunque el escenario haya seguido
    (OUT / "resultado.json").write_text(json.dumps({"escenario": scenario, "ok": status == 0, "cierre": PKG in crashes,
                                                    "puntos": getattr(module, "PUNTOS", {})}))
sys.exit(status)
