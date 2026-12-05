# Lyric video "Estilo Abraham CT" – paquete de scripts (v2, con render en paralelo)

Motor (Python, CPU) para hacer un lyric video 1080p a 30 o 60 fps con: portada con dos personas recortadas, cámara con
planos y paralaje, niebla, partículas, frase centrada (Oranienbaum) con brillo, marca **@ABRAHAM CT** (Michroma) y 8 tipos de
transición al beat. Se hizo para "Estilo Scarface" y se puede reutilizar con otra canción.

**Este repositorio es público, por eso NO incluye** la canción, la letra ni las fotos/recortes de personas reales.
Tú pones tus propios archivos (ver abajo).

## Contenido
| Archivo | Qué hace |
|---|---|
| `render.py` | Driver: reparte los cuadros entre todos los núcleos y une con el audio. `--test`, `--fps`, `--workers`, `--from/--to`, `--frames A B` |
| `scripts/render3.py`, `render4.py` | Motor y estilo. Las tomas de cámara (`SHOTS`), ventanas de la portada (`f_card`) y la duración (`DUR`) son específicas de la canción: ajústalas |
| `scripts/lyrics2.py` | Parte la letra en frases (máx. 7 palabras) a partir de `data/aligned.json` |
| `scripts/cv2_compat.py` | Reemplazo de OpenCV con numpy/scipy/Pillow (se usa solo si no hay `cv2`, p. ej. en Termux). ~2x más lento |
| `scripts/prep_assets.py` | Crea `bg_orig.png`, `mask.png` y `plate_fill.png` desde tu portada |
| `scripts/align_plantilla.py` | Alineación forzada letra↔voz -> `data/aligned.json` (plantilla, sin letra) |
| `ejemplo-workflow/render.yml` | GitHub Actions: 20 pedazos en paralelo + unión + Release (~6 min para 3:38 a 60 fps). Cópialo a `.github/workflows/` de un repo **privado** |

## Estructura que espera el motor (carpeta raíz del paquete)
```
render.py  scripts/  assets/{bg_orig.png,mask.png,plate_fill.png}  data/aligned.json
fonts/{oranienbaum-latin-400-normal.ttf, michroma.ttf}   song.wav
```
Fuentes (licencia libre): Oranienbaum https://fonts.google.com/specimen/Oranienbaum · Michroma https://fonts.google.com/specimen/Michroma
(el motor busca los .ttf en `fonts/`; descárgalos y renómbralos igual).

## Pasos para una canción nueva
1. `pip install -r requirements.txt` (y `ffmpeg` instalado). Para el paso 3: `pip install rembg onnxruntime`.
2. Separar la voz y alinear la letra: ver cabecera de `scripts/align_plantilla.py` → `data/aligned.json`.
3. `python scripts/prep_assets.py portada.jpg assets --clean-top 0.235` (si la portada trae el título horneado arriba).
4. Ajustar en `render3.py`: `DUR` (segundos de la canción), `SHOTS` (centro y zoom de cada plano sobre la portada de 2112 px de ancho),
   `f_card` (cuándo se ve la portada completa), `seq_verse` (orden de planos) y las constantes de tiempo de `R4`/`render3` (`30.0`, `189.5`).
5. `python render.py --test` (4 s) → revisar caras de cerca → `python render.py` (completo).

## Lecciones aprendidas (para que no se repitan)
- **Revisa los acercamientos a las caras antes del render completo**: un recorte con un solo modelo se comió parte de la cara y hubo que re-renderizar todo.
- El fondo debe ir **sin personas** (`plate_fill.png`) o se ve una copia fantasma por el paralaje.
- Para corregir una frase: edita `aligned.json` y re-renderiza solo ese tramo (`--from 107 --to 110`) y empalma.
- Sin OpenCV (Termux): `pkg install python ffmpeg python-numpy python-scipy python-pillow` y `pip install soundfile`.
