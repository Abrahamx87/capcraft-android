"""Exporta el proyecto de prueba con el motor de Exynos en Linux y mide el video (puntos 2, 3 y 4 de TABLA.md).
Uso: python3 pruebas/exportar_motor.py <programa exportar ya compilado> <carpeta de salida> [1080 2160]"""
import json
import subprocess
import sys
import tempfile
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / ".github" / "emulator"))
import proyecto  # noqa: E402

program, out = str(Path(sys.argv[1]).resolve()), Path(sys.argv[2]).resolve()
out.mkdir(parents=True, exist_ok=True)
points = {}
with tempfile.TemporaryDirectory() as folder:
    proyecto.project(folder, folder)
    for short in [int(a) for a in sys.argv[3:]] or [1080]:
        size = (short, short * 16 // 9)
        video = out / f"exportado-{short}.mp4"
        start = time.time()
        done = subprocess.run([program, folder, str(video), str(size[0]), str(size[1]), "60"])
        print(f"--- {size[0]}x{size[1]} a 60: {time.time() - start:.0f} s")
        checks = proyecto.check(str(video), size, 60) if done.returncode == 0 else [(2, False, "la exportación terminó")]
        for n, ok, what in checks:
            print(("BIEN: " if ok else "MAL: ") + f"[{n}] {what}")
            points[n] = points.get(n, True) and bool(ok)
(out / "exportar.json").write_text(json.dumps(points))
sys.exit(0 if points and all(points.get(n) for n in (2, 3, 4)) else 1)
