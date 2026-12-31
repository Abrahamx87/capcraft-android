# AGENTS.md · Exynos: contexto completo para cualquier IA

## 0. Si eres una IA nueva (ChatGPT, Codex, Kimi, Claude u otra): empieza aquí

Este archivo es el punto de entrada de este repositorio. Abraham trabaja varios proyectos que se conectan entre sí;
este bloque es igual en todos sus repos para que tengas el mapa completo sin adivinar. Después de este bloque viene
lo específico de **este** proyecto. _Última actualización: 12 de diciembre de 2026 (hecha por Claude)._

### Quién es Abraham y cómo trabajar con él
- Abraham (GitHub **Abrahamx87**, marca **Abraham CT**) es el dueño de todo y decide. Estudia Ingeniería en
  Ciberseguridad, pero en estos proyectos se considera **poco técnico**: explícale con palabras sencillas, paso a
  paso, y toma tú las decisiones técnicas recomendando la mejor opción.
- Habla siempre en **español**, con tono alegre y positivo. Cuando le des opciones, ponlas con incisos a), b), c).
- Cada vez que le pidas entrar a algún lado (GitHub, Actions, una página, una app), dale **el link exacto**.
- Trabaja casi siempre **desde su celular Samsung Galaxy S25 Ultra** (One UI), a veces desde su laptop
  (Dell Latitude 5320 con Windows 11 y Kubuntu, sin tarjeta gráfica dedicada). Escucha con la bocina del celular.
- Prioriza la **calidad sobre la rapidez**: prefiere que tardes más pero que quede profesional. Es muy detallista
  (nota mini ruidos, desfases, tirones de animación). Que todo se sienta fluido y "de app profesional".
- Sus apps y webs son **para uso personal**: no se publican en tiendas ni se monetizan.
- No le gusta entrar a GitHub: prefiere **aprobar desde el chat**. Explícale qué cambia y pregúntale antes de
  algo que no se pueda deshacer (fusionar, publicar, borrar).
- Hace música con IA para su canal de YouTube **Abraham CT Music** (corridos tumbados/bélicos, covers con voces
  clonadas, lyric videos y miniaturas). Artistas confían en él: errores de sincronía o calidad son inaceptables.

### Mapa de proyectos (todos en https://github.com/Abrahamx87)
| Proyecto | Qué es | Repo | Rama de trabajo |
|---|---|---|---|
| **Opsound** | Reproductor de música local para Android (Kotlin + Compose + Media3) | https://github.com/Abrahamx87/mi-reproductor (público) | `main` |
| **Arcadia** | Estudio multipista estilo BandLab: web (PWA) + APK con Capacitor | https://github.com/Abrahamx87/Arcadia (público) | `main` |
| **Abraham CT Music** (web, antes "ABRAHAM MUSIC IA") | Plataforma propia tipo Kits AI: aislar voces, convertir/clonar voces (Applio/RVC) en Modal | https://github.com/Abrahamx87/Abraham-CT-IA (**privado**) | ramas + PR a `main` |
| **Exynos** (antes CapCraft) | Editor de video Android tipo CapCut (fork de capcraft-android, Rust + Kotlin) | https://github.com/Abrahamx87/capcraft-android (público) | **`espanol`** |
| **lyric-render** | Motor de lyric videos/miniaturas en Python + nube de proyectos de Exynos + "oídos" (`tools/escuchar.py`) | https://github.com/Abrahamx87/lyric-render (**privado**) | `main` |

Cómo se conectan:
- La web **Abraham CT Music** tiene «✈ Mandar a Arcadia» en cada pista: abre la app Arcadia (`arcadia://recibir`)
  o la web de Arcadia con `#recibir={u,n,de}`, y Arcadia baja la pista al proyecto que Abraham elija.
- **Opsound** sirve de selector de canciones: cuando una página (por ejemplo la web) pide un audio, Opsound aparece
  junto a «Archivos» para elegir desde su biblioteca.
- **Exynos** sube/baja proyectos a la "nube" (carpeta `proyectos/` del repo privado **lyric-render**, con un token
  que Abraham pone dentro de la app). Ahí una IA puede editar el `concat.json` y Abraham ve los cambios en la app.
- Opsound, Arcadia y Exynos se **actualizan solos dentro de la app** desde GitHub Releases (sin desinstalar).
  Abraham quiere que las actualizaciones lleguen en segundos y descarguen rápido.

### Reglas que aplican en todos los repos
- **Secretos jamás** en el repo, commits, capturas ni chat (tokens de GitHub/Modal, llaves de firma, API keys).
  Los pone Abraham en *Settings → Secrets* de GitHub o en el Secret de Modal.
- **Identidad de commits:** usa la identidad de tu propia herramienta (bot). **Nunca** pongas como autor un correo
  inventado tipo `abraham@users.noreply.github.com`: GitHub lo asoció a otra persona real y confundió a Abraham.
- **Documenta al mismo tiempo que trabajas:** al terminar cada cambio, actualiza la sección «Estado y pendientes»
  de este archivo (y en Abraham-CT-IA, `docs/ESTADO.md` y `docs/BITACORA.md`). Escribe qué se hizo, qué se probó de
  verdad y qué falta, para que la siguiente IA continúe sin adivinar.
- Si algo no lo pudiste probar (celular real, GPU, compilación), **dilo claro**; nunca des a entender que se probó.
- Antes de cada commit revisa que no vayan audios, modelos, videos pesados ni secretos.


---

> **Antes de tocar código en este repo:** lee los títulos de `decisiones/` (qué se decidió, por qué y qué no funcionó) y
> `pruebas/TABLA.md` (las 10 cosas que no pueden fallar). Al terminar, apunta ahí lo que hayas decidido.

## 1. Exynos (este repo: fork de `capcraft-android`, rama `espanol`)

Editor de video para Android **tipo CapCut**, basado en el proyecto open source CapCraft
(https://github.com/artcraft-android/capcraft-android, licencia AGPL-3.0). Abraham lo modifica a su gusto y lo
renombró **Exynos** (desde 0.0.65 también el nombre de la app, los textos y las carpetas de exportación; el código y el paquete siguen diciendo CapCraft: `io.github.artcraftandroid.capcraft`).
Se le acabó la suscripción de CapCut y no la va a pagar: Exynos es su editor para lyric videos y edits de su canal.

- **Toda su versión vive en la rama `espanol`** (la rama `main` es la del proyecto original; no trabajes ahí).
- Releases (APK): https://github.com/Abrahamx87/capcraft-android/releases
- Compilaciones: https://github.com/Abrahamx87/capcraft-android/actions
- Versión actual: **0.0.84-beta** (`capcraft.version` y `capcraft.versionCode` en
  `src/crates/capcraft-android/android/gradle.properties`).

### Cómo se publica
- `.github/workflows/release.yml`: un push a `espanol` que **cambia la versión** en ese `gradle.properties` arma el
  APK firmado, crea la etiqueta `v<versión>` y publica la release (las notas son los commits desde la anterior).
  Un push que deja igual una versión ya publicada **no publica nada**. **Con el semáforo de `pruebas/TABLA.md` en rojo tampoco se
  publica** (unos 30 min por versión); al subir el arreglo se intenta de nuevo con el mismo número. La compilación del motor nativo (Rust, FFmpeg,
  sherpa-onnx) se guarda en caché para que la release tarde ~6 min en vez de ~12.
- El actualizador de la app (`update/Updater.kt`, `DeltaPatch.java`) encuentra la release en menos de un minuto y
  baja **solo los bytes que cambiaron** (parches bsdiff) con descargas en varias conexiones. Meta de Abraham: que
  entre una release y poder actualizar pasen segundos, no minutos.
- Escribe los mensajes de commit en español y con la versión al final, por ejemplo:
  `Exportar: tal cosa más rápida (0.0.61)`. Sube la versión en cada cambio que Abraham deba probar.
- `.github/workflows/emulator.yml` + `.github/emulator/`: escenarios en un emulador para probar toques reales
  (texto, subtítulos, animaciones, exportar) y sacar capturas.
- Fallos: Firebase Crashlytics (proyecto de Abraham) + pantalla «Ayuda y diagnóstico» y «Reportar un problema».

### Estructura
- `src/crates/concat-*`: motor en Rust (proyecto, render, export, efectos, texto, voz/subtítulos con sherpa-onnx
  y whisper, visión, media).
- `src/crates/capcraft-android/android/app/src/main/java/io/github/artcraftandroid/capcraft/`:
  `ui/` (editor, export, home, i18n), `update/` (actualizador), `cloud/ExynosCloud.kt` (nube), `capcut/`
  (importar proyectos de CapCut de escritorio: `draft_content.json`, carpeta o ZIP).
- La app está traducida al español.

### Qué tiene hoy (resumen de 0.0.4 → 0.0.60)
- Traducción al español; favoritos de proyectos (mantener presionado); importar proyectos de CapCut.
- **Subtítulos automáticos** al hablar/cantar, en español por defecto (se puede elegir otro idioma y borrar modelos
  descargados), texto editable, estilos (brillo, opacidad, fuente, animación) y «Aplicar a todos» como CapCut
  (desactivado afecta solo a uno y al reactivarlo no se pierde lo individual). Desde 0.0.59–0.0.60: versos
  completos, mayúsculas por defecto, y **pegar la letra**: las palabras salen exactas y se tiempan contra el audio
  por alineación.
- Edición de palabras: mover/escalar una sola sin mover las demás, selección múltiple de textos, reglas finas en
  Básico (X, Y, Zoom, Girar).
- **Texto como ventana** (0.0.46): las letras dejan ver el video de abajo y lo demás se oscurece.
- Transiciones: catálogo solo con las nuevas estilo CapCut (se borraron las viejas), miniaturas con el shader real.
- Reproducción fluida (proxies para videos pesados, play/pausa al primer toque, pausa exacta).
- Exportar en segundo plano con notificación de porcentaje; el codificador en su propio hilo y un reporte de en qué
  se va el tiempo.
- Fuente **Spire** incluida (la usa en sus letras).
- **Nube de Exynos** (0.0.35–0.0.36): en el menú del proyecto «Subir a la nube» guarda `proyectos/<carpeta>/concat.json`
  (y sus fuentes) en el repo privado **Abrahamx87/lyric-render**; una IA lo edita ahí y Abraham pulsa
  «Bajar cambios de la nube». El token de GitHub lo pone Abraham dentro de la app; **nunca** lo pidas ni lo guardes.

### Cómo quiere Abraham sus lyric videos (para la nube y las plantillas)
- Guía completa de miniaturas y lyric videos: `ESTILO.md` del repo privado https://github.com/Abrahamx87/lyric-render/blob/main/ESTILO.md
- Letras como **capas de texto editables** (los detalles finos los ajusta él en la app).
- Fuente Spire para la letra; marca de agua «@ABRAHAM CT» en Ethnocentric debajo del texto; filtros «Tono oscuro» y
  «4K»; animaciones Aparecer/Desaparecer (fundidos) sin subir ni escalar; una sola línea centrada, blanca con brillo.
- Formatos: YouTube (16:9) y TikTok (vertical). Exporta siempre a la máxima calidad (4K 60 fps).
- No quiere que todos se vean igual: variedad de estilos (cada uno con su fuente y efectos), nada de look "hecho con IA".
- Cortes perfectos entre frase y frase: usa `tools/escuchar.py` de lyric-render (aísla la voz y marca los valles).

### Exynos Web (etapa 1, 17 dic 2026)
- Carpeta `web/` (HTML/JS sin dependencias) + crate `src/crates/concat-web` (puente wasm-bindgen 0.2.108 con
  concat-project y concat-text: dibuja títulos idénticos a la app, calcula keyframes con `Clip::value_at`, y
  `check_document` comprueba que la app abriría el proyecto).
- Abre los proyectos de la nube (`proyectos/<id>`, mismas fuentes y medios), vista previa con audio, línea de
  tiempo (mover, bordes, imán, Alt sin imán), panel de texto (fuente, tamaño, color, contorno, sombra, mayúsculas,
  posición, aparecer/desaparecer), arrastrar textos en la vista previa, deshacer/rehacer, «Revisar», guardar.
- Keyframes: `keys[].at` es fracción 0..1 del clip; al cambiar la duración se conservan los segundos.
- `.github/workflows/web.yml`: compila, prueba con Chrome real contra una nube falsa (`web/test/mock.py`,
  `e2e.py`, proyecto `web/test/fixture`) y publica en GitHub Pages (requiere Pages con fuente «GitHub Actions»).
- Probado de verdad: las 10 comprobaciones de `e2e.py` y la vista previa del proyecto real «YA LO VEZ INSTA
  COPIA» sale igual que el video entregado. Falta: que Abraham la use con su llave real.
- «Aplicar a todos los subtítulos» con las mismas reglas que la app (`CaptionScope.kt`): estilo y animación a
  todos menos los de estilo propio (`capcraftCaptionOwn`); mover/escalar deja aparte las palabras sueltas.
- Etapa 2 (pendiente): cortes de clips, efectos y transiciones. Etapa 3: exportar.

### Paneles de texto, animaciones y efectos (0.0.69)
- **Lo elegido se reproduce** (`vm.previewStretch`) y el cabezal descansa donde el texto se ve. Antes, una entrada elegida en
  el primer cuadro dejaba el texto invisible. Al abrir Estilo en un texto que apenas aparece, el cabezal se mueve a donde se ve.
- Efectos: miniaturas en movimiento sobre una imagen de muestra (`effect_preview` en `frames.rs`, `TransitionTiles.effect`),
  y lupa, guardados y categorías en una sola barra. Los filtros siguen usando el cuadro del proyecto, que ahí sí ayuda.
- Texto: Estilos y Animaciones ya no tapan el video; la rayita del panel ahora sí se arrastra para cambiar su altura.
- El efecto o la animación que ya tenía el clip sale primero, y Animaciones abre en la pestaña donde está.
- Prueba: `.github/emulator/scenarios/paneles.py`. Sin probar en el celular real.

### Comparativa con CapCut en video (0.0.68, 28 dic)
Abraham grabó CapCut y Exynos lado a lado. La fluidez no era el problema (línea a 120 cuadros por segundo; CapCut a 60). Sí lo eran:
- **Transiciones mudas:** la 0.0.31 borró 100 transiciones y los proyectos que las tenían cortaban en seco (4 de 6 en
  «1125-01»). Regresaron a `concat-effects/packages`, ocultas: el panel solo ofrece `exynos.cc-*`. **Nunca borres un
  paquete del motor: ocúltalo**, porque los proyectos guardan su id. Lo cuida `transitions_out_of_the_picker_still_resolve`.
- **Congelón al dar play cerca de un corte** (0.5 s en 1:52 del video): el archivo siguiente se daba por abierto desde la
  pausa aunque ya hubiera perdido su lector. `Monitor::forget_early`, y se abre 2 s antes. Causa deducida del código;
  **sin confirmar en el celular**.
- Panel de transiciones: la puesta va primero y marcada, muestras fijas (día y noche) en vez de los cuadros del
  proyecto, «Aplicar a todo» como interruptor, y la lupa en la misma barra.
- Línea de tiempo: con 4 carriles o menos cada uno queda en su lugar siempre (`fewLanes`); con más, se juntan como antes.
  Onda llena, nombre del audio solo al inicio («Audio» si es un código) y letreros sin puntos suspensivos.
- Prueba: `.github/emulator/scenarios/transicion.py`.
- En «1125-01» el subtítulo «su mano y un mesito inesperado» tiene un keyframe suelto que lo baja; no se tocó.

### Línea de tiempo (0.0.66)
Abraham reportó que se trababa o brincaba al moverla, y que a veces no respondía al tocar o hacer zoom. Causas y arreglos:
- `Timeline.kt`: el tirador de un clip tapaba al vecino y se tragaba el toque; un toque con temblor recortaba. Ahora un
  tirador solo recorta tras moverse (`grabbed`) y un toque ahí elige al vecino; `Layout.near` perdona 10 dp.
- Pellizco: al alzar un dedo el otro sigue (antes quedaba muerto); funciona aunque el primero caiga en un clip o tirador.
- El arranque rápido del dedo ya no se pierde (`past`). Play mientras se desliza ya no se cancela solo.
- `Layout.settled`: al cerrarse carriles, el desplazamiento vertical viejo ya no deja la pista fuera de vista.
- Menos trabajo por cuadro: un solo `seek` en espera (`seekWaiting`), `clipBoxes` pocas veces por segundo, medidor de
  texto con caché de 256, y Dock/PlayBar no leen `vm.playhead` al componerse (no lo vuelvas a leer ahí).
- Las tiras y ondas viejas se quedan mientras llega la nueva (`Thumbs.keep`), sin parpadeo.
- Altura ajustable: se arrastra la barra de play (`vm.timelineUser`, guardada). Con más de 4 carriles se hacen compactos.
  Zoom mínimo 0.03, para ver una canción entera.
- Prueba: `.github/emulator/scenarios/linea.py` (toques reales, dos dedos con sendevent). **Sin probar:** carriles compactos
  con un proyecto grande, y la fluidez a 120 Hz, que un emulador no puede medir.

### Aspecto AMOLED y marco de los textos (0.0.65)
- `ui/Theme.kt` (`Palette`) es la única fuente de grises. Fondo del editor y línea de tiempo en negro puro (000000);
  encima, en escalones: Panel/DockSelected 121212 → Card 1C1C1C / Raised 1E1E1E → Field 232323 → Control 2A2A2A.
  No escribas grises sueltos en los paneles: usa la paleta.
- El texto elegido lleva en la vista previa un marco con aire (`aired` en `PreviewOverlay.kt`) y cuatro botones: borrar,
  editar, girar/agrandar y duplicar. Se habían quitado en 0.0.56 y Abraham los pidió de vuelta con una captura de
  CapCut (27 dic). Las palabras sueltas de una letra (`capcraftWordCaptions`) siguen solo con marco.
- Lo que se exporta va a `Movies/Exynos` y `Pictures/Exynos` (antes `CapCraft`).
- Duplicar (`vm.duplicateClip`) lleva el cabezal a la copia, que va después del original.
- Probado en el emulador (`.github/emulator/scenarios/marco.py` toca los cuatro botones; pasa). Falta el celular real.

### Copias ligeras en la nube (0.0.64)
- Los videos de celular son HEVC y Chrome en Linux no los reproduce. «Subir a la nube» ahora sube también la copia
  de reproducción (proxy H.264 que Exynos ya escribe en `cache/proxy`) a `media/proxy/<nombre del video>`;
  `scrubs::playback_copies(project_dir)` (uniffi) dice cuál es de cada video sin abrir sesión.
- Exynos Web usa la copia ligera si existe; si no y el navegador no puede, lo dice (vista previa y «Revisar»).
- La web carga las fuentes donde el proyecto las registre (`doc.fonts`, p. ej. Ethnocentric en `media/`).

### Subtítulos al dividir/duplicar (0.0.63)
- Antes, al dividir un subtítulo la pieza nueva quedaba como texto normal (no estaba en `capcraftCaptions`).
  Ahora `session::inherit_marks` hace que toda pieza de un split (`split`, dividir texto en `text_tools.rs`) y toda
  copia (`duplicate`) herede: subtítulo, palabra suelta (`capcraftWordCaptions`), estilo propio
  (`capcraftCaptionOwn`) y, en copias, su nota de animación. Mismo paso de deshacer. Solo compila en CI.

### Muchos textos sin congelar, y animaciones pro (rama `animaciones-pro`, 28 dic 2026)
- Reporte de Abraham (S25 Ultra, 0.0.67): al abrir un lyric video de 229 textos la app «dejó de responder». Causa: los
  textos se pintaban todos con el proyecto tomado (`MobileSession::lock`) y la pantalla esperaba en `extra()`.
- Arreglo: `MobileSession::monitor_list` copia el proyecto, pinta solo lo que está en pantalla y deja el resto a
  `Titles::paint_all` (varios hilos). **No pintes textos con `self.lock()` tomado.** La sombra se difumina solo donde hay
  tinta (`concat-text::blur`, mismo resultado, prueba incluida). 229 textos: 31.6 s → 11.7 s en 2 núcleos.
- `exynos.text-motion`: un solo efecto con 13 entradas/salidas, latido, empuje, desgaste y metal. En el panel es la
  pestaña «Pro» (`PRO` en `OtherPanels.kt`; el orden de la lista es el número de cada una en el efecto).
- Transiciones `exynos.pro-*` (pestaña «Cine Pro») y efectos `pro-camera`, `pro-noir`, `pro-dust`. El brillo del texto
  puede latir (`pulse`, `bpm`).
- Probado: escenarios `muchos` y `paneles` del emulador, valores fijados de cada efecto y render con el motor en Linux.
  **Sin probar:** su celular (fluidez con todo encendido y compilación de los efectos en Adreno).

### Sustituir (0.0.82)

- Pedido de Abraham con video comparando con CapCut: tocar un video de la galería abre `ui/common/ClipWindow.kt` (sin
  círculos ni «Agregar»): el pedazo se repite en grande, con su sonido si el clip lo tiene, y abajo su tira se desliza bajo
  un marco del largo del clip. La flecha regresa a la galería; CONFIRMAR llama a `replace_media(clip, archivo, inicio)`.
- El clip conserva lugar, largo y estilo. Con el clip acelerado o lento, el marco vale lo que el clip toma del archivo
  (`duración × velocidad`). Un video más corto que el clip se queda en su último cuadro, y se avisa. Una foto entra directo,
  y el clip cambia de clase (video ↔ foto).
- Escenario `sustituir` del emulador. Falta: el S25 Ultra, sobre todo la rapidez de la tira con videos 4K.

### Guía de letra (0.0.67)
- Botón **Guía** en la barra: carga la letra de la canción y dice qué palabras van en cada texto del proyecto. «Poner»
  llena una caja, «Poner todo» la frase, «Siguiente» mueve el cabezal, «Poner toda la letra» llena todo en un solo
  paso de deshacer. Las palabras se corrigen ahí mismo.
- **Vista previa nítida y letra como CapCut (0.0.81).** La copia de reproducción (`concat-host/proxy.rs`) medía 960×540: en un
  video vertical, de una toma horizontal solo se ven 304×540 estirados. Ahora 1080 de alto (720 de ancho las verticales), y la
  de arrastrar (`scrub.rs`) 640. El tamaño va en el nombre, así que las copias viejas se rehacen solas al abrir.
  `TextStyle.wordSpacing` (alto del cuadro, como `tracking`): espacio extra en cada espacio; en Texto › Espaciado, «Palabras».
  La «Spire» de CapCut es otra (R de pata recta, U con dos patas); quizá la comercial de FontHaus o GroupType, sin confirmar; la nuestra es OPTISpire, otra
  digitalización con el espacio al doble. Medido en su edit de Omar: tamaño .1021, tracking −.00128, wordSpacing −.0117,
  sin sombra; marca .0098 y opacidad .66. No copiar la comercial: que él la compre y la importe. Escenario `nitidez` del emulador.
- **Comodidad al editar (0.0.80).** Abraham hizo un edit en CapCut porque Exynos se le hacía incómodo (cortar, textos,
  transiciones y lentitud). `QuickBar.kt`: barra fija entre la línea de tiempo y las herramientas; sin nada elegido trabaja
  sobre la toma bajo la línea blanca; su alto (`QUICK_HEIGHT`) va sumado en `vm.timelineHeight` para que los paneles la tapen.
  `panels/TapLyric.kt` + `lyrics/TapTimes.kt` (sin Android): letra al ritmo, resta 90 ms de reacción del dedo y entra por
  `importCaptions`. `panels/StyleCopy.kt`: copiar/pegar estilo (nunca copia lo que dice el texto; de un video solo sus
  efectos). `panels/Recents.kt`: lo último usado va adelante. Filtros: «Todo el video» por defecto, «+ Sumar otro» y los de
  casa (`HOUSE_LOOKS`: Tono oscuro y 4K). Botón Nítida/Rápida: vista previa a 480, el video final no cambia. Escenario
  `comodidad` del emulador. La fluidez real solo se puede medir en su S25 Ultra.
- **Formatos (0.0.79).** `lyrics/LyricFiles.kt` (sin Android, se prueba con kotlinc y org.json) los reconoce por lo que
  traen dentro, no por la extensión. Con tiempos: LRC (también con el tiempo de cada palabra entre corchetes y con
  `offset`), SRT, VTT (con las marcas por palabra de YouTube), SBV, ASS/SSA (karaoke `\k`), TTML, JSON (Whisper, LRCLIB,
  Spotify, YouTube), TSV/CSV de Whisper, etiquetas de Audacity y texto con el minuto al inicio. Todo se guarda como
  `guia.lrc`, así que el resto del código solo conoce LRC. Sin tiempos: TXT, RTF, DOCX, ODT, PDF (`LyricPdf.kt`, con el
  lector de Android: 15 en adelante, o 12+ con la extensión 13) y «Pegar letra copiada».
- **Letra sin tiempos:** queda en `guia-letra.txt` y «Acomodar con la canción» (`LyricTiming.kt`, trabajo `guide`) llama a
  `time_lyric` (`speech.rs`): oye el proyecto con Whisper, junta los sonidos en una sola voz (`one_voice`), alinea con
  `align.rs` y no pone nada en la línea de tiempo. `agreement` mide si la letra es de esa canción: debajo de 0.12 avisa y
  deja la letra anterior.
- **Cancelar y volver a intentar (0.0.79, vale para todos los trabajos largos).** Detener `JobService` mientras Android
  todavía lo está arrancando cierra la app; ahora el servicio se apaga solo en cuanto arranca. Y Whisper tarda unos
  segundos en parar: `SingleFlight::begin_after_cancelled` espera su turno en vez de responder «ya hay uno corriendo».
- `lyrics/LyricGuide.kt` (sin Android, se prueba con kotlinc): cada palabra le toca al último texto que empezó y sigue
  en pantalla. Junta los textos gemelos (la misma palabra repetida), ignora los de más de 15 s (marca de agua) y quita
  el crédito «Subtítulos realizados por la comunidad de Amara.org».
- `ui/editor/panels/LyricGuidePanel.kt`: el panel. La letra y las correcciones se guardan en la carpeta del proyecto
  (`guia.lrc`, `guia-cambios.json`); `ExynosCloud.upload` no los sube: en otro celular se vuelve a cargar la letra.
- Con la Guía abierta el editor sube (`EditorScreen.kt`) y abre las filas de texto (`Timeline.kt`).
- Se prueba con el escenario `guia` del emulador (Android 15, para poder leer PDF): cinco formatos con tiempos, DOCX y
  PDF, Cancelar, letra de otra canción y letra acomodada con voz hablada. Falta: el celular de Abraham, una canción de
  verdad (en el emulador es una voz sintética y el modelo `base`) y «Pegar letra copiada», que no se probó en pantalla.

### Menús para cualquiera (0.0.71)
Abraham no es programador y pidió interfaces "más amigables con el usuario, o sea yo". Reglas para toda pantalla nueva:
- **Nada técnico a la vista**: ni códigos de carpeta, ni "documento", "token", "repositorio" o "tasa de bits" sin decir para qué sirve. Se dice qué es y qué pasa al tocarlo.
- **Usa las piezas de `ui/common/Friendly.kt`**, no diálogos hechos a mano: `FriendlySheet` (hoja que se cierra arrastrando, con `footer` fijo), `OptionCard` (icono, título y una línea), `FriendlyDialog`, `WideButton`, `EmptyState`, `GroupTitle`. `ConfirmDialog` y el aviso de actualización ya van sobre ellas. Los colores vienen de `LocalSheetTone` (Inicio los cambia según el tema del teléfono) y de `Tint` (azul nube, rojo borrar, etc.).
- **Proyectos** tiene tres pestañas: Este celular, Nube y Papelera. **Nube** (`ui/home/CloudTab.kt`, estado en `CloudDesk`) muestra portada, nombre, duración, peso, fecha y un solo botón según el estado (`ExynosCloud.Sync`). El trabajo corre en `Jobs` (kind "cloud"), así que sigue con la app en segundo plano y se puede cancelar.
- **La nube no pisa nada** (`cloud/ExynosCloud.kt`): lee todo con una pregunta (árbol de git) y compara por la huella git del documento. Archivos primero y documento al final. Si cambió en los dos lados, pregunta (guardar las dos, la del celular o la de la nube).
- Abrir y cerrar un proyecto hace que el motor lo reescriba con sus valores por omisión. Para que eso no parezca un cambio, al bajar se guarda en `files/nube/<carpeta>.json` cómo quedará (`settled_document` en `library.rs`).
- La nube guarda también `portada.jpg`, y `duracionUs` en `proyecto.json`. Si creas un proyecto desde la nube, sube su `portada.jpg` (480 px de ancho).
- **Exportar** pregunta para dónde es (Instagram y TikTok, Máxima calidad, WhatsApp, A mi gusto) y ahora empieza en 60 cuadros. **Todo**, al final de las barras largas del editor, abre todas las herramientas por grupos (`AllTools`; los nombres de grupo salen de `GROUP_NAMES`).
- **Los nombres de proyecto nunca se cortan** en las listas ni en su menú (0.0.72): ocupan los renglones que haga falta y el botón va debajo, porque Abraham distingue los proyectos por el final del nombre.
- Portadas: si un proyecto no tiene o la tiene negra (un lyric empieza en negro), `Media.mendCover` le pone el momento con más que ver (`project_picture` en `session.rs`, que lee el proyecto sin tocar el reproductor). La que la persona eligió no se cambia.
- Probado: escenario `amigable` del emulador con una nube de mentira (`.github/emulator/fakecloud.py`), 19 comprobaciones, tema claro y oscuro. `menus` recorre todos los menús del editor. Falta: la nube real y el celular de Abraham.

### Reproducción de lyrics pesados (0.0.73)
Abraham grabó «Lyric PRO» trabándose. Medido en su video: la línea de tiempo a 120, la imagen a 24 (los cuadros del proyecto) pero cayendo a 11-13 solo con letras de luz en pantalla.
- **`exynos.text-light` era hasta el 64 % de cada cuadro.** Ahora mira primero el desenfoque lejano (1/8 de tamaño) y no trabaja donde no hay letra cerca; el cercano toma una lectura cada dos puntos. Diferencia máxima: 1 de 255, en 1080x608, 1080p y 4K. También acelera exportar.
- `exynos.text-motion`: las entradas cortas (14 a 17) no juntan 25 lecturas donde no hay tinta (`ink_near`).
- Mientras se pintan los textos al abrir, `monitor_list` guarda la lista parcial 0.8 s y `plan_for` ya no compara listas enteras (28 ms por cuadro con 668 piezas).
- La vista prepara `FRAMES_AHEAD` cuadros por adelantado y, si aun así no alcanza, `PreviewLoad` baja un escalón la nitidez **solo al reproducir**. En pausa y al exportar es completa.
- **Regla para efectos nuevos de texto:** el lienzo del texto es el cuadro entero y casi todo está vacío. Sal temprano donde no hay tinta.
- Para medir sin teléfono: un ejemplo en `concat-host` con `Monitor::frame` sobre el proyecto real y Vulkan por software (lavapipe) da los costos relativos. Con FFmpeg 6 hay que quitar el bloque `if pq` de `encode.rs` en una copia.
- Probado: comparación punto por punto, pruebas de efectos y escenario `fluido`. Falta: medirlo en su S25 Ultra (las líneas «preview … ms a frame» van en el reporte).

### Reproducción con muchos cortes (0.0.83)
- Abraham grabó el edit de Psycho congelándose en los cortes y al dar play. No eran los efectos: era abrir y leer los videos.
  Qué se cambió, medidas y lo que no funcionó: `decisiones/2026-12-31-reproducir-cortes-sin-congelarse.md`.
- **Regla:** todo trabajo largo que lea o escriba video entra por `scheduler().submit` y llama a `yield_to_playback()` entre cuadros.
- **Para medir sin teléfono** ya no hace falta armar nada: el ejemplo `pace` de `concat-host`, con un proyecto de la nube de Abraham.
  En Ubuntu 24.04 basta `apt-get install libav*-dev`; con FFmpeg 6 hay que quitar el bloque `if pq` de `encode.rs` en una copia.

### Exportar: lectura por adelantado (0.0.77)
- `concat-export/src/ahead.rs`, adaptado de `ahead.rs` de Concat 0.2.15 (https://github.com/jub0t/Concat). Cada clip se lee en su propio
  hilo, con una cola corta (48 MB o 4 cuadros). Antes se leía en el mismo hilo que dibuja.
- **Las fotos fijas (títulos, imágenes, figuras) se leen una sola vez.** Antes se convertían y se volvían a subir a la GPU en cada cuadro.
  Se entrega el mismo `Arc<Frame>`, y `gpu.rs` no vuelve a subir un cuadro cuyo `id` ya tiene. No regreses a `.repeating()` ahí.
- El reporte «export timing» ahora separa la espera por video de lo que trabajan los hilos lectores.
- Probado en la nube (2 núcleos, GPU por software) con dos proyectos de prueba a 1080p60: 690 cuadros, 0 distintos. Lyric con 8 títulos:
  126.7 → 69.3 s. Mezcla de clips: 46.9 → 37.0 s. En 4K la memoria máxima bajó de 2206 a 2059 MB. **Sin probar:** compilación para
  Android y su S25 Ultra; ahí la ganancia será otra porque la GPU es real.
- Lo que sigue, también en Concat: cuadros en vuelo en la GPU, conversión a YUV en la GPU (`planar`) y exportar por partes (`parts.rs`).

### Estado y pendientes (29 dic 2026)
- Última versión: 0.0.84 (el rescate al exportar entrega el video completo y nunca uno sin su primer cuadro; antes, 0.0.83: reproducir edits con muchos cortes sin congelarse; antes, 0.0.82: Sustituir como en CapCut: se elige qué pedazo del video entra; antes, 0.0.81: vista previa nítida con videos horizontales y espacio entre palabras; antes, 0.0.80: editar más cómodo, ver «Comodidad al editar»; antes, 0.0.79: la Guía acepta casi cualquier archivo de letra y acomoda con la canción la que no trae tiempos; antes, 0.0.78: la nube baja en paralelo y reanuda; antes, 0.0.77: exportar lee por adelantado; antes, 0.0.76: Empalme en textos y subtítulos: Diferencia y los demás modos de fusión, con «Aplicar a todos los subtítulos»; escenario `fusion` del emulador; antes, 0.0.75: fuego y velas: Encender, letras en llamas con rayos, brasas, destellos y paneles; antes, 0.0.74: los textos ya no se van lejos al dividir o mover una toma; antes, 0.0.73: reproducción de lyrics con muchas letras de luz; antes, 0.0.72: nombres completos y portadas que se distinguen; antes, 0.0.71: menús amigables, pestaña Nube, Exportar por destino). Falta que Abraham la pruebe en su S25 Ultra.
- **Pruebas críticas (30 dic, rama `pruebas-criticas`):** `criticas.yml` corre las pruebas del motor y siete escenarios, y arma un
  semáforo. `pruebas/exportar_motor.py` exporta a 1080p y 4K y mide el archivo. Escenarios nuevos: `exportar` (salir a media
  exportación) y `guardar` (matar la app y revisar el proyecto). En rojo no se publica. El rescate al exportar
  ya entrega el video completo (`decisiones/2026-12-31-rescate-al-exportar.md`).
- **Plan aprobado por Abraham (27 dic), parecido a CapCut en comodidad pero con estilo propio:**
  0.0.66 línea de tiempo (hecha) →
  0.0.67 Guía de letra (hecha, de otro chat) → 0.0.68 paneles (texto, animaciones y efectos con menos toques y miniaturas en movimiento) → velocidad de exportación.
- **Prioridad:** exportar mucho más rápido con la misma calidad máxima, sobre todo 4K 60 fps (lo dejó a la IA).
- Investigar: en el video final de «YA LO VES» Abraham dijo que no salió la fuente que eligió en Exynos (los archivos
  de fuente coincidían; se le pidieron capturas).
- Plantillas de lyric video muy profesionales y variadas que generen el video sin mover nada a mano.
- Auditar la app completa para que se sienta fluida y profesional (Abraham ofreció prender la laptop o dar
  herramientas si hace falta).
- Más recursos pro de licencia libre (transiciones, efectos, filtros); Abraham deja que la IA elija el catálogo.

**Estilo "lyric seco"** (el que más le gustó a Abraham: su primera prueba más su video de referencia). La letra es
luz, no objeto: `exynos.text-light` (sin borde ni sombra) y entradas de 6 cuadros de `exynos.text-motion`
(14 Golpe, 15 izquierda, 16 derecha, 17 Crecer, 18 Letra por letra). Los cortes son secos y el golpe lo ponen dos
capas de efecto, una por toma: `exynos.pro-cut` debajo de los textos (zoom, barrido) y `exynos.pro-light` encima
(fuga ámbar, grano y `plate`, la película quemada con filo recto que baña también la letra). En `PRO`
(`OtherPanels.kt`) el orden de la lista es el número del shader: lo nuevo va al final. En Texto > Brillo hay dos
luces y solo una a la vez: la suave (`GLOW`) y Letras de luz (`LIGHT`).

**Estilo "fuego y velas"** (rama `fuego`, 29 dic 2026; proyecto «Anormal»): mismo esqueleto que el lyric seco con otra
identidad. `exynos.pro-velvet` (color: vino, terciopelo y oro; `keep` deja parte del color propio), `exynos.pro-embers`
(brasas, calor y `sweep`, el fuego que barre el corte), `exynos.pro-light` con `warm` (la película quemada, color de fuego),
`exynos.text-motion` 19 (Encender: en la app `Kindle`, porque `Candle` ya es un filtro) y `exynos.text-light` con `flame`
(llamas sobre las letras; en Texto > Brillo es la cuarta casilla). Con sus valores de fábrica en 0 los efectos viejos dan
exactamente lo mismo. Abraham vio la primera muestra «muy simple» (chispas iguales y parejas), así que se sumó: en
`pro-embers` brasas cercanas, estelas, humo (`smoke`), ráfagas (`burst`) y llamas en las orillas (`edge`); `pro-glare`
(destellos anamórficos, **debajo** de textos detrás del artista quema la letra: bájalo ahí); `pro-panels` (pantalla partida) y
`rays` en `text-light`. `start` es dónde cae el primer golpe si la canción no empieza en uno (`pro-camera`, `pro-glare`,
`pro-embers`, `text-light`). **Sin probar:** su celular (fluidez y compilación en Adreno).

**Bajar de la nube (0.0.78):** `cloud/Pieces.kt` baja todos los archivos a la vez en pedazos de 1 MB por 24 conexiones (la red
de Abraham limita cada conexión con GitHub, igual que con `Updater`). Usa el `download_url` de cada archivo (raw), no la API
«contents»: esa ignora `Range`. Lo a medias vive en `cache/nube/partes/<huella>` y se reanuda; cada archivo se revisa con su huella
de git y nada entra al proyecto hasta que llegaron todos. No depende de Android: se prueba en Linux con `kotlinc`. Subir sigue
siendo uno por uno (cada archivo es un commit).

**Subir con un archivo que GitHub rechaza (0.0.81):** el aviso «La nube cambió mientras subía» salía también con un 422, que no es
eso: a Abraham lo detuvo en el archivo 1 de 31 de «Psycho - Neton Vega» y la letra nunca se guardó. Ahora el 409 se reintenta con la
huella nueva, y un archivo con 422 o 413 se salta, se nombra al final y lo demás se sube. **Sin saber:** qué archivo era (sale en el aviso).

**Textos que se iban al final (7:05 en vez de 3:47):** al dividir una toma, cerrar la pista principal la mueve millonésimas
de segundo; los textos la seguían, chocaban con el de junto y `resolve_moves` mandaba a todo el grupo al primer hueco que lo
aguantaba. Ahora `linkage.rs` ignora lo que mide menos de 2 ms y acomoda cada seguidor por separado (su carril, otro igual o
uno nuevo): nunca le pases a `MoveClips` un grupo que choque con algo. Los `concat.json` hechos a mano van con las tomas
pegadas exactas (inicio = suma de duraciones, sin redondear).

**Textos alineados a la izquierda o derecha:** el pintor les daba siempre media pantalla, así que uno puesto en la orilla
se partía en dos renglones o se empujaba fuera de cuadro. Ahora `room_of` (`concat-host/src/titles.rs`) le dice cuánto
espacio deja su posición (`TitleStyle::room`), el borde anclado no se mueve y el lienzo lleva aire para el brillo
(`GLOW_AIR` en `concat-text`). Un texto en el centro se pinta igual que antes; con la posición animada por claves también.
