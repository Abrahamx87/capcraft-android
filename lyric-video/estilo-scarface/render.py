#!/usr/bin/env python3
"""Lyric video "Estilo Scarface" (estilo Abraham CT) - render en paralelo con todos los núcleos.

Uso:
  python render.py --test              # 4 s de prueba (unos segundos) -> carpeta test/
  python render.py                     # video completo 1080p 60 fps -> Estilo_Scarface_lyric_video_1080p60.mp4
  python render.py --fps 30            # igual pero a 30 fps
  python render.py --workers 4         # limitar núcleos (por defecto: según CPU y RAM)
  python render.py --from 107 --to 110 # solo re-renderizar un tramo (segundos) -> tramo_107_110.mp4

Si se interrumpe, vuelve a correr el mismo comando: reutiliza los pedazos ya terminados (carpeta chunks/).
"""
import argparse, os, sys, subprocess, time, shutil, math
PKG = os.path.dirname(os.path.abspath(__file__))
ap = argparse.ArgumentParser()
ap.add_argument('--fps', type=int, default=60)
ap.add_argument('--workers', type=int, default=0)
ap.add_argument('--crf', type=int, default=16)
ap.add_argument('--chunk', type=float, default=5.0, help='segundos por pedazo')
ap.add_argument('--test', action='store_true')
ap.add_argument('--frames', nargs=2, type=int, default=None, metavar=('A', 'B'), help='renderizar cuadros [A,B) (para la nube)')
ap.add_argument('--out', default=None, help='archivo de salida (solo video) con --frames')
ap.add_argument('--from', dest='t_from', type=float, default=None)
ap.add_argument('--to', dest='t_to', type=float, default=None)
args = ap.parse_args()
os.environ['LV_FPS'] = str(args.fps)          # debe fijarse antes de importar el motor
sys.path.insert(0, os.path.join(PKG, 'scripts'))
FPS = args.fps
DUR = 218.766667                              # largo de la canción


def ffmpeg_exe():
    return shutil.which('ffmpeg') or 'ffmpeg'


_R = None
def worker(job):
    """Renderiza frames [a,b) a un mp4 (sin audio). Cada proceso crea el motor una sola vez."""
    global _R
    a, b, out = job
    if os.path.exists(out):
        return out, 0.0
    import render4
    if _R is None:
        _R = render4.R4()
    W, H = render4.W, render4.H
    tmp = out + '.part.mp4'
    p = subprocess.Popen([ffmpeg_exe(), '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'bgr24', '-s', f'{W}x{H}',
                          '-r', str(FPS), '-i', '-', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', str(args.crf),
                          '-pix_fmt', 'yuv420p', tmp], stdin=subprocess.PIPE)
    t0 = time.time()
    _R.prev = None
    if a > 0:
        _R.frame(a - 1)          # calentamiento: deja el cuadro previo para la transición 'ghost'
    for i in range(a, b):
        p.stdin.write(_R.frame(i).tobytes())
    p.stdin.close()
    p.wait()
    os.replace(tmp, out)
    return out, time.time() - t0


def pick_workers():
    if args.workers:
        return args.workers
    n = os.cpu_count() or 2
    try:                                       # ~1.2 GB por proceso: no pasarse de la RAM
        import psutil
        ram = psutil.virtual_memory().available / 1e9
        return max(1, min(n, int(ram // 1.2)))
    except Exception:
        return max(1, min(n, 4))


def main():
    t_from = args.t_from if args.t_from is not None else 0.0
    t_to = args.t_to if args.t_to is not None else DUR
    if args.test:
        t_from, t_to = 32.0, 36.0
    a0, b0 = int(round(t_from * FPS)), int(round(t_to * FPS))
    if args.frames:
        a0, b0 = args.frames
    step = max(1, int(args.chunk * FPS))
    chunks_dir = os.path.join(PKG, 'chunks_%dfps' % FPS) + (f'_{a0}' if args.frames else '')
    os.makedirs(chunks_dir, exist_ok=True)
    jobs = []
    for k, a in enumerate(range(a0, b0, step)):
        jobs.append((a, min(a + step, b0), os.path.join(chunks_dir, f'c_{a:06d}_{min(a + step, b0):06d}.mp4')))
    nw = min(pick_workers(), len(jobs))
    print(f'{b0 - a0} cuadros a {FPS} fps, {len(jobs)} pedazos, {nw} procesos en paralelo', flush=True)
    t0 = time.time(); done = 0
    import multiprocessing as mp
    with mp.Pool(nw) as pool:
        for out, dt in pool.imap(worker, jobs):
            done += 1
            el = time.time() - t0
            eta = el / done * (len(jobs) - done)
            print(f'  {done}/{len(jobs)}  transcurrido {el / 60:.1f} min  faltan ~{eta / 60:.1f} min', flush=True)
    lst = os.path.join(chunks_dir, 'lista.txt')
    with open(lst, 'w') as f:
        for _, _, out in jobs:
            f.write("file '%s'\n" % os.path.basename(out))
    if args.frames:
        final = args.out or os.path.join(PKG, f'seg_{a0:06d}_{b0:06d}.mp4')
        cmd = [ffmpeg_exe(), '-v', 'error', '-y', '-f', 'concat', '-safe', '0', '-i', lst, '-c', 'copy', final]
    elif args.test or args.t_from is not None or args.t_to is not None:
        final = os.path.join(PKG, 'prueba_4s.mp4' if args.test else f'tramo_{int(t_from)}_{int(t_to)}.mp4')
        cmd = [ffmpeg_exe(), '-v', 'error', '-y', '-f', 'concat', '-safe', '0', '-i', lst,
               '-ss', '0', '-i', os.path.join(PKG, 'song.wav'), '-c:v', 'copy', '-c:a', 'aac', '-b:a', '256k', '-shortest', final]
        # el audio del tramo empieza en t_from
        cmd[cmd.index('-ss') + 1] = str(t_from)
    else:
        final = os.path.join(PKG, f'Estilo_Scarface_lyric_video_1080p{FPS}.mp4')
        cmd = [ffmpeg_exe(), '-v', 'error', '-y', '-f', 'concat', '-safe', '0', '-i', lst,
               '-i', os.path.join(PKG, 'song.wav'), '-map', '0:v', '-map', '1:a', '-c:v', 'copy',
               '-c:a', 'aac', '-b:a', '320k', '-shortest', final]
    subprocess.check_call(cmd)
    print('LISTO ->', final, f'({(time.time() - t0) / 60:.1f} min)')


if __name__ == '__main__':
    main()
