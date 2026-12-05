# Video lyric "Estilo Abraham CT" (versión 4)

Guía para que **Kimi u otra IA** haga otro video lyric igual de espectacular que el de "I Miss You".
Todo el código está aquí. El video de referencia es `video/I_Miss_You_lyric_video_v4_ligero.mp4`
(1920x1080, 30 fps, 3:05, 54 MB, con audio). La versión completa de 156 MB no cabe en el repo
(GitHub no acepta archivos de más de 100 MB); Abraham la tiene guardada aparte.

- Vista previa rápida: `preview/contact_sheet_v4.jpg`

## Cómo se ve la v4 (lo que le encantó a Abraham)

- Una **foto fija** de fondo, oscurecida y casi sin color (tono oscuro), con movimiento de cámara
  entre planos (zoom, desplazamientos), niebla, partículas y chispas.
- La **frase completa centrada**, en mayúsculas, con tipografía didona angosta (Oranienbaum) y
  brillo suave; entra con desenfoque + zoom leve y sale con fundido al terminar la línea.
- Marca de agua **@ABRAHAM CT** pequeña, con letra Michroma, debajo de cada frase.
- **Tarjetas de título** al inicio (0 a 24 s), en el interludio (89 a 106 s) y al final (160 s en adelante):
  la foto más clara con "I MISS YOU" enorme, en letra gótica Pirata One (la "I" de esa fuente parece una "T").
  Los tiempos están en `f_card()` de `scripts/render3.py` y hay que cambiarlos para otra canción.
- **Cortes de cámara a tiempo con el bajo** de la canción (se detecta en el audio) y
  8 transiciones que rotan: `spin`, `zoom`, `flash`, `glitch`, `ghost`, `leak`, `whip`, `focus`
  (ver `trans()` en `scripts/render4.py`).
- Al final se aplican dos filtros: "Tono oscuro" y "4K" (viñeta, contraste y nitidez).

## Cómo se hizo (pipeline)

```
canción (wav)
  -> demucs separa la voz                      (vocals.wav)
  -> faster-whisper da frases/palabras         (data/words_vocals.json, data/segments.json)
  -> align.py alinea la letra EXACTA al audio  (data/aligned.json, tiempo por palabra)
  -> lyrics2.py arma líneas, tamaños y tiempos de entrada/salida
  -> render3.py (motor) + render4.py (estilo) dibujan cada cuadro con numpy/OpenCV/Pillow
  -> ffmpeg junta las partes y el audio        (mp4 final)
```

1. **Separar voz**: `demucs --two-stems=vocals -o stems song.wav`
   (https://github.com/adefossez/demucs). Sale `stems/htdemucs/song/vocals.wav`.
2. **Texto con tiempos**: `scripts/ex.py` y `scripts/build_lines.py` usan faster-whisper
   (https://github.com/SYSTRAN/faster-whisper, modelo `large-v3-turbo`). Whisper se equivoca
   en partes cantadas, por eso el paso siguiente.
3. **Alineación forzada** (`scripts/align.py`): se escribe la letra correcta a mano en la lista `SEC`
   (inicio, fin y líneas de cada sección) y el modelo wav2vec2 en español
   (https://huggingface.co/jonatasgrosman/wav2vec2-large-xlsr-53-spanish) coloca cada palabra
   en su segundo exacto. Resultado: `data/aligned.json` (164 palabras en esta canción).
4. **Líneas y énfasis** (`scripts/lyrics2.py`): parte las líneas largas en frases de máximo 7 palabras,
   fija `t_in` / `t_out`, y marca palabras "grandes" con las listas `BIG_LEX` y `NEVER`.
   **Contiene correcciones específicas de "I Miss You"** (por ejemplo la palabra `dame` y `rolls-royce`).
   Hay que cambiarlas para otra canción.
5. **Imágenes**: una foto de fondo (`bg_orig.png`), la misma foto con las personas borradas
   (`bg_clean.png`) y una máscara de las personas (`mask.png`). La máscara se sacó con segmentación
   (se probaron `isnet` y `u2net_human_seg`, por ejemplo con https://github.com/danielgatis/rembg).
   **Las fotos no se subieron al repo** porque salen personas reales y el repo es público.
   Para otro video: elige otra foto y prepara esos 3 archivos.
6. **Render**: `render3.py` es el motor (cámara, niebla, partículas, audio reactivo, texto grande).
   `render4.py` es el estilo "Abraham CT" (clase `R4`, hereda de `R`). Se renderiza en dos mitades
   en paralelo y se une:
   ```
   python render4.py part 0 2773    v4a.mp4
   python render4.py part 2773 5547 v4b.mp4
   printf "file v4a.mp4\nfile v4b.mp4\n" > list4.txt
   ffmpeg -f concat -safe 0 -i list4.txt -i song.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 192k -shortest final.mp4
   ```
   Para ver un cuadro suelto: `python render4.py test 30.5 60 95`.

## Rutas que el código espera (están fijas, cámbialas con buscar y reemplazar)

| Ruta | Qué debe haber |
|---|---|
| `/tmp/lv/r/` | `lyrics2.py`, `aligned.json` |
| `/tmp/lv/v3/` | `render3.py`, `render4.py` |
| `/tmp/lv/assets/` | `bg_orig.png`, `bg_clean.png`, `mask.png` |
| `/tmp/wm/song.wav` | la canción completa |
| `/tmp/wm/stems/htdemucs/song/vocals.wav` | la voz separada |
| `/tmp/fonts/ttf/` | las fuentes de abajo en `.ttf` |

Ajustes que dependen de la canción en `render3.py`: `DUR` (duración, aquí 184.9 s),
`SHOTS` (planos de cámara sobre la foto, en píxeles de ESA foto), `plan_cuts` (orden de planos),
`f_card()` (cuándo salen las tarjetas de título) y `tint()` (color por sección: versos fríos, estribillos cálidos).
En `render4.py`: `ln['cy']=590` (altura de la frase), el rango de tiempo `24.9 <= t <= 160.5`
donde se aplican las transiciones, y el color por tiempo en `tint()`.

## Fuentes (todas libres, Google Fonts)

- Oranienbaum (frases): https://fonts.google.com/specimen/Oranienbaum
- Michroma (marca @ABRAHAM CT): https://fonts.google.com/specimen/Michroma
- Pirata One (título grande): https://fonts.google.com/specimen/Pirata+One
- Montserrat (letra pequeña): https://fonts.google.com/specimen/Montserrat

## Dependencias

Python 3.13, `numpy`, `opencv-python`, `pillow`, `scipy`, `soundfile`, `torch`, `torchaudio`,
`transformers`, `faster-whisper`, `demucs` y `ffmpeg` (https://ffmpeg.org).
El render cuadro por cuadro es pesado: cada mitad (2773 cuadros) tardó varios minutos con una CPU.

## Prompt listo para pegarle a Kimi

> Lee `lyric-video/README.md` de la rama `lyric-video` del repo `Abrahamx87/capcraft-android`
> y mira el video de referencia en `lyric-video/video/`. Quiero otro video lyric con el mismo estilo
> ("Estilo Abraham CT") pero con otra canción y otra foto. Te paso: la canción (wav), la letra
> correcta y la foto. Sigue el pipeline del README: separa la voz, alinea la letra palabra por palabra,
> prepara fondo/máscara, cambia las correcciones específicas de `lyrics2.py`, ajusta `SHOTS` a mi foto
> y renderiza. Muéstrame primero 3 cuadros de prueba antes de renderizar todo.

## Qué NO está aquí

- La canción y las fotos originales (privacidad). El audio de la canción se puede sacar del
  video con `ffmpeg -i video/I_Miss_You_lyric_video_v4_ligero.mp4 -vn song.wav` (viene en AAC, ~200 kb/s).
- Las versiones v1 a v3 y los archivos intermedios.
