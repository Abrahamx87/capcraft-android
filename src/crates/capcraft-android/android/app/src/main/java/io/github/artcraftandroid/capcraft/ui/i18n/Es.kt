package io.github.artcraftandroid.capcraft.ui.i18n

import androidx.compose.material3.LocalTextStyle
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextLayoutResult
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.TextUnit
import java.text.Normalizer

/**
 * Traducción al español de CapCraft.
 *
 * Los textos en inglés siguen siendo las "llaves" internas de la app (por ejemplo
 * `category == "Voice"`), así que no se cambian en el código: se traducen justo
 * cuando se muestran en pantalla, con [t] y con el [Text] de este archivo.
 */
object Es {
    private val M: HashMap<String, String> = HashMap<String, String>(2048).apply {
        part0(this)
        part1(this)
        part2(this)
        part3(this)
        part4(this)
    }

    private fun part0(m: HashMap<String, String>) {
        m["Pro"] = "Pro"
        m["Slam"] = "Impacto"
        m["Whip right"] = "Látigo derecha"
        m["Whip left"] = "Látigo izquierda"
        m["Whip up"] = "Látigo arriba"
        m["Whip down"] = "Látigo abajo"
        m["Smoke"] = "Humo"
        m["Broken signal"] = "Señal rota"
        m["Tilt 3D"] = "Giro 3D"
        m["Focus pull"] = "Enfoque"
        m["Neon strike"] = "Neón que enciende"
        m["Blade of light"] = "Filo de luz"
        m["Vertical"] = "Vertical"
        m["Beat punch"] = "Golpe"
        m["Jolt"] = "Sacudida"
        m["Before the next"] = "Antes del siguiente corte"
        m["Burnt plate"] = "Película quemada"
        m["Variation"] = "Variación"
        m["Level"] = "Nivel"
        m["Negative strike"] = "Golpe en negativo"
        m["Cut Punch"] = "Golpe de corte"
        m["Cut Light"] = "Luz de corte"
        m["Text Light"] = "Letras de luz"
        m["Swell"] = "Crecer suave"
        m["Letter by letter"] = "Letra por letra"
        m["Kindle"] = "Encender (vela)"
        m["Flames"] = "Llamas"
        m["Velvet & Candle"] = "Terciopelo y velas"
        m["Own colour"] = "Color propio"
        m["Candle flicker"] = "Parpadeo de vela"
        m["Embers & Fire"] = "Brasas y fuego"
        m["Embers"] = "Brasas"
        m["Heat haze"] = "Calor de fuego"
        m["Fire at the cut"] = "Fuego en el corte"
        m["Fire-coloured"] = "Color de fuego"
        m["First beat"] = "Primer golpe"
        m["Rays"] = "Rayos"
        m["Close embers"] = "Brasas cercanas"
        m["Burst on the beat"] = "Ráfaga en el golpe"
        m["Lit smoke"] = "Humo iluminado"
        m["Flames at the edges"] = "Llamas en las orillas"
        m["Lens Glints"] = "Destellos de lente"
        m["Reach"] = "Alcance"
        m["Only lights over"] = "Solo luces de más de"
        m["Split Panels"] = "Pantalla en paneles"
        m["Slant"] = "Inclinación"
        m["Gap"] = "Separación"
        m["Closer"] = "Más cerca"
        m["One after another"] = "Uno tras otro"
        m["Side panels tinted"] = "Teñir los lados"
        m["Snap left"] = "Entrada izquierda"
        m["Snap right"] = "Entrada derecha"
        m["On the beat"] = "Al ritmo"
        m["Cinema Pro"] = "Cine Pro"
        m["Cinema Whip"] = "Látigo de cine"
        m["Negative Strike"] = "Golpe en negativo"
        m["Ember Burn"] = "Quemado con brasas"
        m["Ink Bloom"] = "Tinta"
        m["Diamond Cut"] = "Diamante"
        m["Crash Zoom"] = "Zoom de choque"
        m["Film Slip"] = "Salto de película"
        m["Amber Leak"] = "Fuga de luz ámbar"
        m["Beat Camera"] = "Cámara al ritmo"
        m["Gothic Noir"] = "Noir gótico"
        m["Dust & Bokeh"] = "Polvo y bokeh"
        m["Every"] = "Cada"
        m["Hand-held"] = "Cámara en mano"
        m["Colour split"] = "Separación de color"
        m["Bloom"] = "Resplandor"
        m["Negative"] = "Negativo"
        m["Bokeh"] = "Bokeh"
        m["BPM"] = "BPM"
        m["beats"] = "tiempos"
        m["A clearer, sharper picture, made on this phone. A photo takes a moment; a video goes frame by frame and takes a while."] = "Una imagen más clara y nítida, hecha en este teléfono. Una foto tarda un momento; un video va cuadro por cuadro y tarda un rato."
        m["A look imported from a .cube table."] = "Un estilo importado de una tabla .cube."
        m["A looping picture without sound"] = "Una imagen en bucle sin sonido"
        m["A photo of your own"] = "Una foto tuya"
        m["A project needs a name."] = "El proyecto necesita un nombre."
        m["AFTER"] = "DESPUÉS"
        m["ART"] = "ARTE"
        m["About CapCraft"] = "Acerca de Exynos"
        m["Across"] = "A lo ancho"
        m["Add"] = "Agregar"
        m["Add a clip first"] = "Primero agrega un clip"
        m["Add a video first"] = "Primero agrega un video"
        m["Add a video first."] = "Primero agrega un video."
        m["Add audio"] = "Agregar audio"
        m["Add auto captions"] = "Agregar subtítulos automáticos"
        m["Add beat"] = "Agregar ritmo"
        m["Add from album"] = "Agregar desde el álbum"
        m["Add keyframe"] = "Agregar fotograma clave"
        m["Add media first"] = "Primero agrega contenido"
        m["Add media to start editing"] = "Agrega contenido para empezar a editar"
        m["Add overlay"] = "Agregar superposición"
        m["Add text"] = "Agregar texto"
        m["Add two keyframes, then put the playhead between them to shape how the clip moves from one to the next."] = "Agrega dos fotogramas clave y luego coloca el cursor entre ellos para definir cómo se mueve el clip de uno al otro."
        m["Added to favorites"] = "Agregado a favoritos"
        m["Press and hold a project to keep it here"] = "Mantén presionado un proyecto para guardarlo aquí"
        m["Font"] = "Fuente"
        m["Animation"] = "Animación"
        m["Adjust"] = "Ajustar"
        m["Adjust a clip, then tap Save preset in Adjust to keep the look here."] = "Ajusta un clip y luego toca Guardar ajuste preestablecido en Ajustar para guardar el estilo aquí."
        m["Adjust something first"] = "Primero ajusta algo"
        m["Adjust speed"] = "Ajustar velocidad"
        m["Advanced"] = "Avanzado"
        m["After"] = "Después"
        m["Again"] = "Otra vez"
        m["Age"] = "Antigüedad"
        m["Air"] = "Aire"
        m["Albums"] = "Álbumes"
        m["Alien"] = "Alien"
        m["All"] = "Todo"
        m["All projects"] = "Todos los proyectos"
        m["All sound"] = "Todo el sonido"
        m["All videos"] = "Todos los videos"
        m["Allow access to the music on this phone to list it here."] = "Permite el acceso a la música de este teléfono para mostrarla aquí."
        m["Ambient"] = "Ambiente"
        m["Amount"] = "Cantidad"
        m["An export is already running."] = "Ya hay una exportación en curso."
        m["And at dusk, everyone comes back to the water."] = "Y al atardecer, todos regresan al agua."
        m["Angle"] = "Ángulo"
        m["Animations"] = "Animaciones"
        m["Applied to all"] = "Aplicado a todo"
        m["Apply to all"] = "Aplicar a todo"
        m["Apply to all captions"] = "Aplicar a todos los subtítulos"
        m["Arcade"] = "Arcade"
        m["Arrange layers"] = "Organizar capas"
        m["Arrow"] = "Flecha"
        m["Aspect ratio"] = "Relación de aspecto"
        m["Audio"] = "Audio"
        m["Audio effects"] = "Efectos de audio"
        m["Audio tools"] = "Herramientas de audio"
        m["Aura"] = "Aura"
        m["Auto"] = "Automático"
        m["Auto (fast)"] = "Automático (rápido)"
        m["Auto Captions"] = "Subtítulos automáticos"
        m["Auto adjust"] = "Ajuste automático"
        m["Auto captions"] = "Subtítulos automáticos"
        m["Auto detect"] = "Detección automática"
        m["Auto detect (fast)"] = "Detección automática (rápida)"
        m["Quality"] = "Calidad"
        m["Fast draft"] = "Borrador rápido"
        m["Basic"] = "Básica"
        m["Good"] = "Buena"
        m["Very good"] = "Muy buena"
        m["Professional"] = "Profesional"
        m["Spanish"] = "Español"
        m["Portuguese"] = "Portugués"
        m["French"] = "Francés"
        m["German"] = "Alemán"
        m["Italian"] = "Italiano"
        m["Japanese"] = "Japonés"
        m["Korean"] = "Coreano"
        m["Chinese"] = "Chino"
        m["Auto enhance"] = "Mejora automática"
        m["Auto lyrics"] = "Letras automáticas"
        m["Auto reframe"] = "Reencuadre automático"
        m["Auto removal"] = "Eliminación automática"
        m["Auto split"] = "División automática"
        m["Auto-generate"] = "Generar automáticamente"
        m["AutoCut"] = "AutoCorte"
        m["Autumn"] = "Otoño"
        m["BEFORE"] = "ANTES"
        m["BIG NEWS"] = "GRAN NOTICIA"
        m["BREAKING"] = "ÚLTIMA HORA"
        m["Back"] = "Atrás"
        m["Background"] = "Fondo"
        m["Background restored"] = "Fondo restaurado"
        m["Backward"] = "Hacia atrás"
        m["Bars"] = "Barras"
        m["Basic"] = "Básico"
        m["Bass"] = "Graves"
        m["Batch edit"] = "Edición por lotes"
        m["Beats"] = "Ritmos"
        m["Beats a second"] = "Pulsos por segundo"
        m["Beep"] = "Pitido"
        m["Before"] = "Antes"
        m["Bells"] = "Campanas"
        m["Bend"] = "Curvatura"
        m["Berry"] = "Frutos rojos"
        m["Birds"] = "Pájaros"
        m["Bitrate (Mbps)"] = "Tasa de bits (Mbps)"
        m["Bits"] = "Bits"
        m["Black & White"] = "Blanco y negro"
        m["Blacks"] = "Negros"
        m["Bleach Bypass"] = "Blanqueo"
        m["Bleed"] = "Sangrado"
        m["Blend"] = "Mezcla"
        m["Blinds"] = "Persianas"
        m["Blink"] = "Parpadeo"
        m["Blinks a second"] = "Parpadeos por segundo"
        m["Blockbuster"] = "Taquillazo"
        m["Bloom Pulse"] = "Pulso de brillo"
        m["Blue"] = "Azul"
        m["Blue Hour"] = "Hora azul"
        m["Blue hour"] = "Hora azul"
        m["Blue hue"] = "Tono azul"
        m["Blue lightness"] = "Luminosidad azul"
        m["Blue saturation"] = "Saturación azul"
        m["Blur"] = "Desenfoque"
        m["Blur Dissolve"] = "Disolución borrosa"
        m["Blur In"] = "Entrada borrosa"
        m["Blur Out"] = "Salida borrosa"
        m["Blur background"] = "Desenfocar fondo"
        m["Blush"] = "Rubor"
        m["Body"] = "Cuerpo"
        m["Body effects"] = "Efectos de cuerpo"
        m["Boing"] = "Boing"
        m["Bold"] = "Negrita"
        m["Bold italic"] = "Negrita cursiva"
        m["Bonk"] = "Bonk"
        m["Bookmark"] = "Guardar"
        m["Boom"] = "Bum"
        m["Booms"] = "Explosiones"
        m["Boost"] = "Refuerzo"
        m["Both"] = "Ambos"
        m["Bottom to Top"] = "De abajo hacia arriba"
        m["Bounce"] = "Rebote"
        m["Bounce in"] = "Entrada con rebote"
        m["Bounce out"] = "Salida con rebote"
        m["Boxed"] = "Con recuadro"
        m["Breathe"] = "Respirar"
        m["Bright"] = "Brillante"
        m["Brighten"] = "Iluminar"
        m["Brighten a dark photo in one tap."] = "Ilumina una foto oscura con un toque."
        m["Brightness"] = "Brillo"
        m["Brilliance"] = "Luminosidad"
        m["Brings the other clips' sound to this clip's loudness."] = "Iguala el volumen de los demás clips al de este clip."
        m["Broadcast"] = "Transmisión"
        m["Bronze"] = "Bronce"
        m["Brush"] = "Pincel"
        m["Bubble"] = "Burbuja"
        m["Bubblegum"] = "Chicle"
        m["Bubbles"] = "Burbujas"
        m["Bullet"] = "Viñeta"
        m["Burn"] = "Quemar"
        m["By noon the market is full of voices.\n"] = "Al mediodía el mercado está lleno de voces.\n"
        m["CRT"] = "CRT"
        m["Camera"] = "Cámara"
        m["Camera Shake"] = "Cámara temblorosa"
        m["Camera flash"] = "Flash de cámara"
        m["Camera tracking"] = "Seguimiento de cámara"
        m["Camera tracking added"] = "Seguimiento de cámara agregado"
        m["Cancel"] = "Cancelar"
        m["Candle"] = "Vela"
        m["Candy"] = "Dulce"
        m["CapCraft can see only the photos and videos you chose"] = "Exynos solo puede ver las fotos y videos que elegiste"
        m["Caption templates"] = "Plantillas de subtítulos"
        m["Captions"] = "Subtítulos"
        m["Captions added"] = "Subtítulos agregados"
        m["The project is not open."] = "El proyecto no está abierto."
        m["Another task is still running."] = "Todavía hay otra tarea en curso."
        m["It keeps exporting in the background."] = "Sigue exportando en segundo plano."
        m["Keep editing"] = "Seguir editando"
        m["Another task is still running. Wait for it to finish (or cancel it) and export again."] = "Todavía hay otra tarea en curso. Espera a que termine (o cancélala) y vuelve a exportar."
        m["Exporting"] = "Exportando"
        m["Stabilizing"] = "Estabilizando"
        m["Blurring"] = "Desenfocando"
        m["Smoothing the motion"] = "Suavizando el movimiento"
        m["Removing flicker"] = "Quitando el parpadeo"
        m["Import audio from a video"] = "Importar audio de un video"
        m["Audio taken from the video"] = "Audio tomado del video"
        m["Help and diagnostics"] = "Ayuda y diagnóstico"
        m["Send a report"] = "Enviar un reporte"
        m["Copy report"] = "Copiar reporte"
        m["Preparing the captions"] = "Preparando los subtítulos"
        m["Only the voice"] = "Solo la voz"
        m["Parts the voice from the music first: slower, closer to the lyrics"] = "Separa primero la voz de la música: tarda más y se acerca más a la letra"
        m["Hears everything as it sounds: faster"] = "Escucha todo como suena: es más rápido"
        m["Automatic crash reports"] = "Reportes automáticos de fallos"
        m["Send a test error"] = "Enviar un error de prueba"
        m["Report a problem"] = "Reportar un problema o error"
        m["Captions saved"] = "Subtítulos guardados"
        m["Cartoon"] = "Caricatura"
        m["Case"] = "Mayúsculas"
        m["Cathedral"] = "Catedral"
        m["Cave"] = "Cueva"
        m["Celebrate"] = "Celebración"
        m["Centre X"] = "Centro X"
        m["Centre Y"] = "Centro Y"
        m["Chalk"] = "Gis"
        m["Change BG"] = "Cambiar fondo"
        m["Change audio pitch"] = "Cambiar tono del audio"
        m["Chapter 1"] = "Capítulo 1"
        m["Character"] = "Personaje"
        m["Cheers"] = "Salud"
        m["Chill"] = "Frescura"
        m["Chime"] = "Campanilla"
        m["Chipmunk"] = "Ardilla"
        m["Choose 2 to 9"] = "Elige de 2 a 9"
        m["Choose a .cube file"] = "Elige un archivo .cube"
        m["Choose a clip to put the preset on"] = "Elige un clip para aplicar el ajuste preestablecido"
        m["Choose a file instead"] = "Mejor elige un archivo"
        m["Choose a shape first"] = "Primero elige una forma"
        m["Choose a video or photo first"] = "Primero elige un video o una foto"
        m["Choose another picture"] = "Elige otra imagen"
        m["Chorus"] = "Coro"
        m["Chroma Key"] = "Croma"
        m["Chroma key"] = "Croma"
        m["Chromatic Aberration"] = "Aberración cromática"
        m["Chrome"] = "Cromo"
        m["Cinematic"] = "Cinematográfico"
        m["Circle"] = "Círculo"
        m["City Lights"] = "Luces de ciudad"
        m["Clarity"] = "Claridad"
        m["Classic"] = "Clásico"
        m["Classic Chrome"] = "Cromo clásico"
        m["Clean"] = "Limpio"
        m["Clean up edge"] = "Limpiar borde"
        m["Clear"] = "Borrar"
        m["Clear cache"] = "Borrar caché"
        m["Clear current captions"] = "Borrar subtítulos actuales"
        m["Clear the cache? Previews and waveforms are made again when needed; projects are kept."] = "¿Borrar la caché? Las vistas previas y formas de onda se vuelven a generar cuando se necesiten; los proyectos se conservan."
        m["Click"] = "Clic"
        m["Clip audio muted"] = "Audio del clip silenciado"
        m["Clip audio on"] = "Audio del clip activado"
        m["Clips that use it go back to their own colours."] = "Los clips que lo usan regresan a sus colores originales."
        m["Clock Wipe"] = "Barrido de reloj"
        // exynos cc transitions
        m["Basic Flash"] = "Flash básico"
        m["Warm Flash"] = "Flash cálido"
        m["Soft Flash"] = "Flash suave"
        m["Intense Flash"] = "Flash intenso"
        m["Dark Flash"] = "Flash oscuro"
        m["Pink Flash"] = "Flash rosa"
        m["Violet Flash"] = "Destello violeta"
        m["B&W Flash"] = "Flash BYN"
        m["Double Flash"] = "Flash doble"
        m["Flash Zoom"] = "Flash con zoom"
        m["Side Flash"] = "Flash lateral"
        m["Deep Flash"] = "Flash profundo"
        m["Glorious Glow"] = "Brillo glorioso"
        m["Heat Flash"] = "Flash de calor"
        m["Heat Wave"] = "Oleada de calor"
        m["Burned Film"] = "Película quemada"
        m["Scorching Sun"] = "Luz solar abrasadora"
        m["Blurry Glow"] = "Brillo borroso"
        m["Serene Glow"] = "Brillo sereno"
        m["Brilliant Glow"] = "Resplandor brillante"
        m["Neon Pro"] = "Neón Pro"
        m["Red Light"] = "Luz roja"
        m["Hot Spot"] = "Mancha caliente"
        m["Golden Pulse"] = "Impulso dorado"
        m["Vintage Glow"] = "Brillo vintage"
        m["Retro Cinema"] = "Cine retro"
        m["Crystal Flash"] = "Destello de cristal"
        m["UV Scan"] = "Escaneo de UV"
        m["Camera Glare"] = "Brillo de cámara"
        m["Shock Zoom"] = "Zoom de choque"
        m["Hyper Distortion Zoom"] = "Zoom hiperdistorsionado"
        m["Dissonant Zoom"] = "Zoom disonante"
        m["Shaky Zoom"] = "Zoom tembloroso"
        m["Pulse Zooms"] = "Zooms de pulso"
        m["Push In"] = "Acercar"
        m["Pull Out with Blur"] = "Alejar con desenfoque"
        m["Zoom Glow"] = "Brillo de zoom"
        m["Zoom Quake"] = "Zoom con temblor"
        m["Swift Blow"] = "Golpe veloz"
        m["Vertical Rush"] = "Deslizamiento vertical"
        m["Right Rush"] = "Derecha"
        m["Diagonal Rush"] = "Diagonal rápida"
        m["Soft Slide"] = "Deslizamiento suave"
        m["White Shake"] = "Sacudida blanca"
        m["Subtle Shake"] = "Sacudida sutil"
        m["Sudden Tremor"] = "Temblor repentino"
        m["Telephoto Shake"] = "Sacudida de teleobjetivo"
        m["Oblique Blur"] = "Desenfoque oblicuo"
        m["Horizontal Blur"] = "Desenfoque horizontal"
        m["Bokeh Blur"] = "Bokeh borroso"
        m["Defocused Bubbles"] = "Burbujas desenfocadas"
        m["Focus Dissolve"] = "Disolver enfoque"
        m["Defocus"] = "Desenfocar"
        m["Blur Flash"] = "Flash de desenfoque"
        m["Motion Blur Pro"] = "Desenfoque con movimiento Pro"
        m["Ghost Pro"] = "Fantasma Pro"
        m["Half Opacity"] = "Media opacidad"
        m["Shifted Echo"] = "Eco desplazado"
        m["Echo Cut"] = "Cambio con eco"
        m["Flash Echo"] = "Eco de destello"
        m["VHS Blink"] = "Parpadeo VHS"
        m["Quick Blink"] = "Parpadeo rápido"
        m["Strobe"] = "Efecto estroboscópico"
        m["Muted Glitch"] = "Glitch silenciado"
        m["Broken Strokes"] = "Trazos rotos"
        m["Color Error"] = "Error de color"
        m["Dystopian Error"] = "Error distópico"
        m["Distorted Cut"] = "Cambio con distorsión"
        m["Abstract Signal"] = "Señal abstracta"
        m["Glitch Echo"] = "Eco con glitch"
        m["Tape Signal"] = "Cinta de señal"
        m["RGB Fail"] = "Falla RGB"
        m["Line Failure"] = "Fallo de línea"
        m["Analog Static"] = "Estática"
        // exynos transitions
        m["Cross Zoom"] = "Zoom cruzado"
        m["Whip Pan Pro"] = "Latigazo Pro"
        m["Whip Spin"] = "Latigazo giratorio"
        m["Whip Tilt"] = "Latigazo vertical"
        m["Directional Warp"] = "Deformación direccional"
        m["Cross Warp"] = "Deformación cruzada"
        m["Dreamy Zoom"] = "Zoom onírico"
        m["Overexposure"] = "Sobreexposición"
        m["Film Burn Pro"] = "Quemado de película Pro"
        m["Lens Flare"] = "Destello de lente"
        m["Glitch Memories"] = "Glitch recuerdos"
        m["Glitch Flicker"] = "Glitch parpadeo"
        m["Strip Datamosh Glitch"] = "Datamosh"
        m["Tangent Motion Blur"] = "Giro con desenfoque"
        m["Lens Push"] = "Empuje de lente"
        m["Simple Zoom"] = "Zoom simple"
        m["Fisheye"] = "Ojo de pez"
        m["Camera Shake Pro"] = "Cámara temblorosa Pro"
        m["Cube Pro"] = "Cubo 3D Pro"
        m["Light Streaks"] = "Rayas de luz"
        m["Light Rays"] = "Rayos de luz"
        m["Bloom Dissolve"] = "Disolver con brillo"
        m["Defocus Blur"] = "Desenfoque"
        m["Swirl Pro"] = "Remolino Pro"
        m["Whirlwind"] = "Torbellino"
        m["Warp Speed"] = "Velocidad luz"
        m["Tunnel"] = "Túnel"
        m["Wormhole"] = "Agujero de gusano"
        m["Snap"] = "Chasquido"
        m["Stretch Slide"] = "Deslizar estirado"
        m["Squeeze Pro"] = "Aplastar Pro"
        m["Fold"] = "Pliegue"
        m["Curtains"] = "Cortinas"
        m["Window Blinds"] = "Persianas"
        m["Simple Zoom Out"] = "Zoom hacia fuera"
        m["Zoom Wipe Left"] = "Zoom a la izquierda"
        m["Zoom Wipe Right"] = "Zoom a la derecha"
        m["Funnel"] = "Embudo"
        m["Refraction"] = "Refracción"
        m["Ring Spin"] = "Anillos giratorios"
        m["Inside Cube"] = "Cubo interior"
        m["Sphere"] = "Esfera"
        m["Cylinder Roll"] = "Cilindro"
        m["Kaleidoscope"] = "Caleidoscopio"
        m["Whittle"] = "Tallado"
        m["Centrifuge"] = "Centrífuga"
        m["Light Wipe"] = "Barrido de luz"
        m["Lightning Flash"] = "Relámpago"
        m["Bokeh Dissolve"] = "Disolver bokeh"
        m["Glint Dissolve"] = "Disolver destellos"
        m["Dreamy"] = "Onírico"
        m["Film Dissolve"] = "Disolver película"
        m["Cross Process"] = "Proceso cruzado"
        m["Spectrum"] = "Espectro"
        m["Glitch Displace"] = "Glitch desplazado"
        m["Glitch Bands"] = "Glitch bandas"
        m["Vhs Tracking"] = "VHS tracking"
        m["Tv Lost Signal"] = "Señal perdida"
        m["Hologram"] = "Holograma"
        m["Anaglyph"] = "Anaglifo 3D"
        m["Slit Scan"] = "Escaneo de rendija"
        m["Kick Snare"] = "Golpe de beat"
        m["Bad Bytes"] = "Bytes dañados"
        m["Speed Lines"] = "Líneas de velocidad"
        m["Heat Haze"] = "Calor"
        m["Ripple Pro"] = "Ondas Pro"
        m["Split Diopter"] = "Dioptría partida"
        m["Prisms"] = "Prismas"
        m["Luminance Melt"] = "Derretir luz"
        m["Disintegrate"] = "Desintegrar"
        m["Vaporize"] = "Vaporizar"
        m["Shatter"] = "Romper cristal"
        m["Halftone"] = "Semitono"
        m["Morph"] = "Morfosis"
        m["Color Phase"] = "Fase de color"
        m["Fly Eye"] = "Ojo de mosca"
        m["Clock Wipe Pro"] = "Reloj Pro"
        m["Close"] = "Cerrar"
        m["Close Down"] = "Cierre"
        m["Cloudless Sky"] = "Cielo despejado"
        m["Club"] = "Antro"
        m["Coin"] = "Moneda"
        m["Cold Future"] = "Futuro frío"
        m["Collage"] = "Collage"
        m["Color"] = "Color"
        m["Color Wheels"] = "Ruedas de color"
        m["Color burn"] = "Subexposición de color"
        m["Color correction"] = "Corrección de color"
        m["Color picker"] = "Selector de color"
        m["Color wheel"] = "Rueda de color"
        m["Colour"] = "Color"
        m["Colour filter"] = "Filtro de color"
        m["Colour pop"] = "Resaltar color"
        m["Combo"] = "Combo"
        m["Comic"] = "Cómic"
        m["Comic Ink"] = "Tinta de cómic"
        m["Comics"] = "Cómics"
        m["Coming soon"] = "Próximamente"
        m["Concert"] = "Concierto"
        m["Confetti"] = "Confeti"
        m["Confirm"] = "Confirmar"
        m["Contrast"] = "Contraste"
        m["Contrast Pop"] = "Contraste intenso"
        m["Cool"] = "Frío"
        m["Cool Blue"] = "Azul frío"
        m["Coolness"] = "Frialdad"
        m["Cork pop"] = "Descorche"
        m["Corona"] = "Corona"
        m["Could not add that picture"] = "No se pudo agregar esa imagen"
        m["Could not keep the drawing"] = "No se pudo guardar el dibujo"
        m["Could not make that sound"] = "No se pudo crear ese sonido"
        m["Could not read the file."] = "No se pudo leer el archivo."
        m["Could not read the photo"] = "No se pudo leer la foto"
        m["Could not read the picture"] = "No se pudo leer la imagen"
        m["Could not read the sound"] = "No se pudo leer el sonido"
        m["Could not remove flickers"] = "No se pudo quitar el parpadeo"
        m["Could not smooth the motion"] = "No se pudo suavizar el movimiento"
        m["Could not write the file."] = "No se pudo escribir el archivo."
        m["Cover"] = "Portada"
        m["Cover maker"] = "Creador de portadas"
        m["Cover saved"] = "Portada guardada"
    }

    private fun part1(m: HashMap<String, String>) {
        m["Creak"] = "Crujido"
        m["Create"] = "Crear"
        m["Creative"] = "Creativo"
        m["Crickets"] = "Grillos"
        m["Crisp"] = "Nítido"
        m["Crop"] = "Recortar"
        m["Crush"] = "Aplastar"
        m["Cube"] = "Cubo"
        m["Curve"] = "Curva"
        m["Curved Text"] = "Texto curvo"
        m["Curves"] = "Curvas"
        m["Custom"] = "Personalizado"
        m["Custom removal"] = "Eliminación personalizada"
        m["Customize"] = "Personalizar"
        m["Cut this line"] = "Cortar esta línea"
        m["Cutout"] = "Recorte"
        m["Cyan hue"] = "Tono cian"
        m["Cyan lightness"] = "Luminosidad cian"
        m["Cyan saturation"] = "Saturación cian"
        m["Cyberpunk"] = "Cyberpunk"
        m["DAY 1"] = "DÍA 1"
        m["Darken"] = "Oscurecer"
        m["Darkness"] = "Oscuridad"
        m["Dashed"] = "Discontinua"
        m["Day One"] = "Día uno"
        m["Daydream"] = "Ensueño"
        m["Decay"] = "Caída"
        m["Deep"] = "Profundo"
        m["Default"] = "Predeterminado"
        m["Delay"] = "Retardo"
        m["Delete"] = "Eliminar"
        m["Delete beat"] = "Eliminar ritmo"
        m["Delete for good"] = "Eliminar definitivamente"
        m["Delete this project for good? This can't be undone."] = "¿Eliminar este proyecto definitivamente? Esto no se puede deshacer."
        m["Delicious"] = "Delicioso"
        m["Depth"] = "Profundidad"
        m["Describe what you want to do"] = "Describe lo que quieres hacer"
        m["Deselect all"] = "Deseleccionar todo"
        m["Select all titles"] = "Seleccionar todos los textos"
        m["Desert"] = "Desierto"
        m["Device"] = "Dispositivo"
        m["Diamond"] = "Diamante"
        m["Difference"] = "Diferencia"
        m["Digicam"] = "Cámara digital"
        m["Dim behind"] = "Oscurecer detrás"
        m["Ding"] = "Ding"
        m["Direction"] = "Dirección"
        m["Disco Lights"] = "Luces de disco"
        m["Dissolve"] = "Disolver"
        m["Distance"] = "Distancia"
        m["Distort"] = "Distorsionar"
        m["Distorted"] = "Distorsionado"
        m["Distortion & Glitch"] = "Distorsión y glitch"
        m["Dodge"] = "Sobreexponer"
        m["Done"] = "Listo"
        m["Doodles"] = "Garabatos"
        m["Doorbell"] = "Timbre"
        m["Doors"] = "Puertas"
        m["Dot size"] = "Tamaño de punto"
        m["Dotted"] = "Punteada"
        m["Double"] = "Doble"
        m["Down"] = "Abajo"
        m["Downloading"] = "Descargando"
        m["Downloading the brush model"] = "Descargando el modelo del pincel"
        m["Downloading the model"] = "Descargando el modelo"
        m["Downloading the voice"] = "Descargando la voz"
        m["Downloading the voice model"] = "Descargando el modelo de voz"
        m["Drag the ring onto what the clip should follow, then start."] = "Arrastra el anillo sobre lo que el clip debe seguir y luego inicia."
        m["Drag to select color"] = "Arrastra para elegir el color"
        m["Draw"] = "Dibujar"
        m["Dread"] = "Pavor"
        m["Dream"] = "Sueño"
        m["Dreamy"] = "Soñador"
        m["Drift"] = "Deriva"
        m["Drive"] = "Saturación"
        m["Drone"] = "Dron"
        m["Drop"] = "Caída"
        m["Drop Shadow"] = "Sombra paralela"
        m["Drum roll"] = "Redoble"
        m["Duplicate"] = "Duplicar"
        m["Duration"] = "Duración"
        m["Dust"] = "Polvo"
        m["Ease in"] = "Entrada suave"
        m["Ease in-out"] = "Entrada y salida suave"
        m["Ease out"] = "Salida suave"
        m["Echo"] = "Eco"
        m["Edit"] = "Editar"
        m["Edit captions"] = "Editar subtítulos"
        m["Edit photo"] = "Editar foto"
        m["Effects"] = "Efectos"
        m["Elastic"] = "Elástico"
        m["Elastic out"] = "Salida elástica"
        m["Elements follow the main track"] = "Los elementos siguen la pista principal"
        m["Elements stay where they are"] = "Los elementos se quedan donde están"
        m["Engine third-party notices"] = "Avisos de terceros del motor"
        m["English"] = "Inglés"
        m["Enhance Voice"] = "Mejorar voz"
        m["Enhance quality"] = "Mejorar calidad"
        m["Enhance voice"] = "Mejorar voz"
        m["Enhancing"] = "Mejorando"
        m["Enter captions"] = "Escribir subtítulos"
        m["Enter text"] = "Escribe el texto"
        m["Episode 2"] = "Episodio 2"
        m["Eraser"] = "Borrador"
        m["Error"] = "Error"
        m["Even"] = "Parejo"
        m["Everyday"] = "Cotidiano"
        m["Exception"] = "Excepción"
        m["Exclusion"] = "Exclusión"
        m["Exit full screen"] = "Salir de pantalla completa"
        m["Expand"] = "Expandir"
        m["Export"] = "Exportar"
        m["Export captions"] = "Exportar subtítulos"
        m["Export failed"] = "Error al exportar"
        m["Exporting video"] = "Exportando video"
        m["Exports"] = "Exportaciones"
        m["Exposure"] = "Exposición"
        m["Extra sharp on big screens"] = "Extra nítido en pantallas grandes"
        m["Extract"] = "Extraer"
        m["Extract audio"] = "Extraer audio"
        m["Extract audio from video"] = "Extraer audio del video"
        m["Extracted"] = "Extraído"
        m["Extracted audio"] = "Audio extraído"
        m["FOLLOW"] = "SÍGUEME"
        m["FREE"] = "GRATIS"
        m["Facial"] = "Facial"
        m["Fade"] = "Desvanecer"
        m["Fade Black"] = "Fundido a negro"
        m["Fade In"] = "Aparecer"
        m["Fade Out"] = "Desaparecer"
        m["Fade White"] = "Fundido a blanco"
        m["Fade down"] = "Desvanecer hacia abajo"
        m["Fade in"] = "Aparecer"
        m["Fade out"] = "Desaparecer"
        m["Fade to Black"] = "Fundido a negro"
        m["Fade to White"] = "Fundido a blanco"
        m["Fade up"] = "Desvanecer hacia arriba"
        m["Fair"] = "Claro"
        m["Fall"] = "Caer"
        m["Falling Dust"] = "Polvo cayendo"
        m["Favorites"] = "Favoritos"
        m["Feather"] = "Difuminar"
        m["Feather Edge"] = "Difuminar borde"
        m["Feather edge"] = "Difuminar borde"
        m["Featured"] = "Destacados"
        m["Fill"] = "Relleno"
        m["Fill light"] = "Luz de relleno"
        m["Film"] = "Película"
        m["Film Burn"] = "Película quemada"
        m["Film Grain"] = "Grano de película"
        m["Filter"] = "Filtro"
        m["Filters"] = "Filtros"
        m["Find a tool"] = "Busca una herramienta"
        m["Finding the person"] = "Buscando a la persona"
        m["Finding the subject"] = "Buscando el sujeto"
        m["Fire"] = "Fuego"
        m["Control of the words"] = "Control de las palabras"
        m["Lyrics (optional)"] = "Letra (opcional)"
        m["Paste the lyrics, one verse per line: the words come out just as you wrote them and are timed to the song"] = "Pega la letra, un verso por línea: las palabras salen tal como las escribiste y se ajustan al tiempo de la canción"
        m["Paste the lyrics here"] = "Pega aquí la letra"
        m["Less control"] = "Menos control"
        m["A clip for each sentence that is sung"] = "Un clip por cada frase que se canta"
        m["More control"] = "Más control"
        m["A clip for each word: its own coming in, time and place"] = "Un clip por cada palabra: su propia aparición, tiempo y lugar"
        m["Fisheye"] = "Ojo de pez"
        m["Flanger"] = "Flanger"
        m["Flash"] = "Destello"
        m["Flash In"] = "Entrada con destello"
        m["Flash Out"] = "Salida con destello"
        m["Flash Zoom"] = "Zoom con destello"
        m["Flash in"] = "Entrada con destello"
        m["Flash out"] = "Salida con destello"
        m["Flashes a second"] = "Destellos por segundo"
        m["Flip video horizontally"] = "Voltear video horizontalmente"
        m["Float"] = "Flotar"
        m["Float in"] = "Entrada flotante"
        m["Float out"] = "Salida flotante"
        m["Fly up"] = "Volar hacia arriba"
        m["Fonts"] = "Fuentes"
        m["Food"] = "Comida"
        m["Forest"] = "Bosque"
        m["Forward"] = "Hacia adelante"
        m["Frame capture"] = "Captura de fotograma"
        m["Frame rate"] = "Velocidad de fotogramas"
        m["Freeze"] = "Congelar"
        m["Fresh"] = "Fresco"
        m["Fresh Air"] = "Aire fresco"
        m["Full screen"] = "Pantalla completa"
        m["Fun"] = "Divertido"
        m["Fun fact"] = "Dato curioso"
        m["GAME OVER"] = "FIN DEL JUEGO"
        m["GIF"] = "GIF"
        m["Gain"] = "Ganancia"
        m["Game"] = "Juego"
        m["Gamma"] = "Gamma"
        m["Gaussian Blur"] = "Desenfoque gaussiano"
        m["Generate"] = "Generar"
        m["Generate from"] = "Generar desde"
        m["Generating"] = "Generando"
        m["Ghost"] = "Fantasma"
        m["Glide"] = "Deslizar"
        m["Glide out"] = "Salida deslizante"
        m["Glitch"] = "Glitch"
        m["Glitch Warp"] = "Distorsión glitch"
        m["Glow"] = "Resplandor"
        m["Glow lines"] = "Líneas brillantes"
        m["Gold"] = "Oro"
        m["Golden Hour"] = "Hora dorada"
        m["Golden Noir"] = "Noir dorado"
        m["Golden hour"] = "Hora dorada"
        m["Good for most sharing"] = "Bueno para compartir casi en todos lados"
        m["Gradient"] = "Degradado"
        m["Grain"] = "Grano"
        m["Gramophone"] = "Gramófono"
        m["Graphs"] = "Gráficas"
        m["Green"] = "Verde"
        m["Green hue"] = "Tono verde"
        m["Green lightness"] = "Luminosidad verde"
        m["Green saturation"] = "Saturación verde"
        m["Greens"] = "Verdes"
        m["Grow"] = "Crecer"
        m["Grow out"] = "Salida creciendo"
        m["HOME"] = "INICIO"
        m["HOT"] = "TOP"
        m["HSL"] = "HSL"
        m["Halation"] = "Halación"
        m["Halftone"] = "Semitono"
        m["Hall"] = "Salón"
        m["Halo"] = "Halo"
        m["Hands"] = "Manos"
        m["Happy birthday"] = "Feliz cumpleaños"
        m["Hard"] = "Fuerte"
        m["Haunt"] = "Embrujo"
        m["Haze"] = "Neblina"
        m["Heart"] = "Corazón"
        m["Heartbeat"] = "Latido"
        m["Hearts"] = "Corazones"
        m["Heat"] = "Calor"
        m["Height"] = "Altura"
        m["Hero"] = "Héroe"
        m["Hi there"] = "¡Hola!"
        m["Hi!"] = "¡Hola!"
        m["High-Contrast Mono"] = "Mono de alto contraste"
        m["Highlights"] = "Luces"
        m["Hold"] = "Mantener"
        m["Honk"] = "Claxon"
        m["Horizontal"] = "Horizontal"
        m["Hue"] = "Tono"
        m["Ice"] = "Hielo"
        m["Image"] = "Imagen"
        m["Impact"] = "Impacto"
        m["Import"] = "Importar"
        m["Import a .cube look"] = "Importar un estilo .cube"
        m["Import captions"] = "Importar subtítulos"
        m["Imported"] = "Importado"
        m["Importing"] = "Importando"
        m["In"] = "Entrada"
        m["Indie"] = "Indie"
        m["Ink"] = "Tinta"
    }

    private fun part2(m: HashMap<String, String>) {
        m["Intense"] = "Intenso"
        m["Intensity"] = "Intensidad"
        m["Intro & Outro"] = "Intro y outro"
        m["Invert"] = "Invertir"
        m["Iris"] = "Iris"
        m["Iris In"] = "Entrada de iris"
        m["Iris Out"] = "Salida de iris"
        m["Isolate voice"] = "Aislar voz"
        m["Isolating the voice"] = "Aislando la voz"
        m["Ivory"] = "Marfil"
        m["Jump"] = "Salto"
        m["Jump cut"] = "Corte de salto"
        m["Kaleidoscope"] = "Caleidoscopio"
        m["Karaoke"] = "Karaoke"
        m["Kawaii"] = "Kawaii"
        m["Keep a still from a video as a photo."] = "Guarda un cuadro de un video como foto."
        m["Keeps the voice and takes out music and noise behind it."] = "Conserva la voz y quita la música y el ruido de fondo."
        m["Key colour"] = "Color clave"
        m["Key light"] = "Luz principal"
        m["Keyboard"] = "Teclado"
        m["Kid"] = "Niño"
        m["LIKE"] = "ME GUSTA"
        m["LIVE"] = "EN VIVO"
        m["LOL"] = "JAJA"
        m["Labels"] = "Etiquetas"
        m["Lagoon"] = "Laguna"
        m["Laser"] = "Láser"
        m["Lasting text"] = "Texto permanente"
        m["Latte"] = "Latte"
        m["Lava"] = "Lava"
        m["Lay two to nine photos or videos out together."] = "Acomoda de dos a nueve fotos o videos juntos."
        m["Layer"] = "Capa"
        m["Layers"] = "Capas"
        m["Layout"] = "Diseño"
        m["Left"] = "Izquierda"
        m["Left to Right"] = "De izquierda a derecha"
        m["Length"] = "Duración"
        m["Letterbox"] = "Franjas de cine"
        m["Level up"] = "Subir de nivel"
        m["Levels"] = "Niveles"
        m["Licences"] = "Licencias"
        m["Lift"] = "Elevar"
        m["Light"] = "Luz"
        m["Light & Shadow"] = "Luz y sombra"
        m["Light Leak"] = "Fuga de luz"
        m["Light Leak Flash"] = "Destello de fuga de luz"
        m["Light Sweep"] = "Barrido de luz"
        m["Light leak"] = "Fuga de luz"
        m["Lighten"] = "Aclarar"
        m["Lighting fixed"] = "Iluminación corregida"
        m["Lightness"] = "Luminosidad"
        m["Lights"] = "Luces"
        m["Lime"] = "Lima"
        m["Lime & violet"] = "Lima y violeta"
        m["Line"] = "Línea"
        m["Linear"] = "Lineal"
        m["Linear Wipe"] = "Barrido lineal"
        m["Lines"] = "Líneas"
        m["Link"] = "Vincular"
        m["Linked to this clip"] = "Vinculado a este clip"
        m["Listening"] = "Escuchando"
        m["Listening…"] = "Escuchando…"
        m["Lo-fi"] = "Lo-fi"
        m["Loading"] = "Cargando"
        m["Loading the voice"] = "Cargando la voz"
        m["Local"] = "Local"
        m["Loop"] = "Bucle"
        m["Loudness adjustment"] = "Ajuste de volumen"
        m["Love"] = "Amor"
        m["Lucide icons"] = "Íconos Lucide"
        m["Luma"] = "Luminancia"
        m["Luma Key"] = "Llave de luminancia"
        m["Made on this phone; nothing is uploaded."] = "Hecho en este teléfono; no se sube nada."
        m["Magenta hue"] = "Tono magenta"
        m["Magenta lightness"] = "Luminosidad magenta"
        m["Magenta saturation"] = "Saturación magenta"
        m["Main video"] = "Video principal"
        m["Maintrack"] = "Pista principal"
        m["Make a voice clearer and closer."] = "Haz que una voz suene más clara y cercana."
        m["Make captions first - with Auto captions, Enter captions or a caption file - then give them all a look here."] = "Primero crea subtítulos (con Subtítulos automáticos, Escribir subtítulos o un archivo) y luego dales un estilo aquí."
        m["Make your next video"] = "Crea tu próximo video"
        m["Making your video"] = "Creando tu video"
        m["Manage"] = "Administrar"
        m["Marker"] = "Marcador"
        m["Marquee"] = "Marquesina"
        m["Mask"] = "Máscara"
        m["Matcha"] = "Matcha"
        m["Material Symbols"] = "Material Symbols"
        m["Matte"] = "Mate"
        m["Me"] = "Yo"
        m["Megaphone"] = "Megáfono"
        m["Mic Echo"] = "Eco de micrófono"
        m["Midnight"] = "Medianoche"
        m["Midtones"] = "Medios tonos"
        m["Milk"] = "Leche"
        m["Minimal cropping"] = "Recorte mínimo"
        m["Mint"] = "Menta"
        m["Mirror"] = "Espejo"
        m["Mission"] = "Misión"
        m["Mix"] = "Mezcla"
        m["Mono"] = "Mono"
        m["Monster"] = "Monstruo"
        m["Montage"] = "Montaje"
        m["Moody"] = "Melancólico"
        m["Moonlight"] = "Luz de luna"
        m["More"] = "Más"
        m["More Adjustments"] = "Más ajustes"
        m["More pictures, smoother motion"] = "Más cuadros, movimiento más fluido"
        m["Morning light over the harbour.\n"] = "Luz de mañana sobre el puerto.\n"
        m["Morning sun"] = "Sol de mañana"
        m["Most stable"] = "Más estable"
        m["Motion"] = "Movimiento"
        m["Motion Blur"] = "Desenfoque de movimiento"
        m["Motion blur"] = "Desenfoque de movimiento"
        m["Move"] = "Mover"
        m["Move the playhead inside the clip to split it"] = "Mueve el cursor dentro del clip para dividirlo"
        m["Move this project to the Trash? It's kept there for 30 days."] = "¿Mover este proyecto a la Papelera? Se guarda ahí 30 días."
        m["Moved to the Trash"] = "Movido a la Papelera"
        m["Movies"] = "Películas"
        m["Muffle"] = "Amortiguar"
        m["Muffled"] = "Apagado"
        m["Multi-select"] = "Selección múltiple"
        m["Mute\nclip"] = "Silenciar\nclip"
        m["Mystery Quest"] = "Misión misteriosa"
        m["NEW"] = "NUEVO"
        m["NIGHT OUT"] = "NOCHE DE FIESTA"
        m["NO!"] = "¡NO!"
        m["Natural"] = "Natural"
        m["Nature"] = "Naturaleza"
        m["Neon"] = "Neón"
        m["Neon Blue"] = "Neón azul"
        m["Neon Edges"] = "Bordes neón"
        m["Neon Green"] = "Neón verde"
        m["Neon Night"] = "Noche neón"
        m["Neon Pink"] = "Neón rosa"
        m["Neon duo"] = "Dúo neón"
        m["Neon outline"] = "Contorno neón"
        m["New post"] = "Nueva publicación"
        m["New project"] = "Nuevo proyecto"
        m["New video"] = "Nuevo video"
        m["Next"] = "Siguiente"
        m["Night"] = "Noche"
        m["Night Drive"] = "Manejo nocturno"
        m["No beats found"] = "No se encontraron ritmos"
        m["No music on this phone"] = "No hay música en este teléfono"
        m["No pauses were found."] = "No se encontraron pausas."
        m["No photos"] = "No hay fotos"
        m["No projects found"] = "No se encontraron proyectos"
        m["No projects yet"] = "Aún no hay proyectos"
        m["No speech was found"] = "No se encontró voz"
        m["No stickers found"] = "No se encontraron stickers"
        m["No videos"] = "No hay videos"
        m["Noir"] = "Noir"
        m["Noise"] = "Ruido"
        m["Noise Reduction"] = "Reducción de ruido"
        m["Noise reduction"] = "Reducción de ruido"
        m["None"] = "Ninguno"
        m["Normal"] = "Normal"
        m["Normalize Loudness"] = "Normalizar volumen"
        m["Not affiliated with or endorsed by ByteDance or CapCut."] = "No está afiliado ni respaldado por ByteDance ni CapCut."
        m["Nothing by that name"] = "No hay nada con ese nombre"
        m["Nothing else of its kind to stack against"] = "No hay nada más de su tipo con qué apilarlo"
        m["Nothing on screen here to arrange"] = "No hay nada en pantalla para organizar"
        m["Notify"] = "Notificar"
        m["OFF"] = "NO"
        m["OMG"] = "¡NO MAMES!"
        m["ON"] = "SÍ"
        m["Object"] = "Objeto"
        m["Ocean"] = "Océano"
        m["Oh no!"] = "¡Oh, no!"
        m["Old Film"] = "Película antigua"
        m["Once"] = "Una vez"
        m["Opacity"] = "Opacidad"
        m["Open"] = "Abrir"
        m["Open Up"] = "Apertura"
        m["Optical & Lens"] = "Óptica y lente"
        m["Optical flow"] = "Flujo óptico"
        m["Optical flow is for videos"] = "El flujo óptico es solo para videos"
        m["Orange hue"] = "Tono naranja"
        m["Orange lightness"] = "Luminosidad naranja"
        m["Orange saturation"] = "Saturación naranja"
        m["Orbit"] = "Órbita"
        m["Original"] = "Original"
        m["Other"] = "Otro"
        m["Out"] = "Salida"
        m["Outline"] = "Contorno"
        m["Outline Glow"] = "Contorno brillante"
        m["Overcast"] = "Nublado"
        m["Overlay"] = "Superposición"
        m["Overshoot"] = "Rebasar"
        m["Panels"] = "Paneles"
        m["Paper"] = "Papel"
        m["Party"] = "Fiesta"
        m["Party & Club"] = "Fiesta y antro"
        m["Pastel"] = "Pastel"
        m["Pattern"] = "Patrón"
        m["Pause"] = "Pausa"
        m["Peach"] = "Durazno"
        m["Pen"] = "Pluma"
        m["Phaser"] = "Phaser"
        m["Phone buzz"] = "Vibración del teléfono"
        m["Photo"] = "Foto"
        m["Photo tools"] = "Herramientas de foto"
        m["Photos"] = "Fotos"
        m["Pick a colour"] = "Elige un color"
        m["Pink"] = "Rosa"
        m["Pink Fuzz"] = "Pelusa rosa"
        m["Pitch"] = "Tono"
        m["Pixelate"] = "Pixelar"
        m["Plate"] = "Placa"
        m["Play"] = "Reproducir"
        m["Plot twist"] = "Giro inesperado"
        m["Polaroid"] = "Polaroid"
        m["Pop"] = "Pop"
        m["Pop down"] = "Aparecer hacia abajo"
        m["Pop out"] = "Salir de golpe"
        m["Pop up"] = "Aparecer de golpe"
        m["Pops"] = "Pops"
        m["Porcelain"] = "Porcelana"
        m["Portrait"] = "Retrato"
        m["Position"] = "Posición"
        m["Posterize"] = "Posterizar"
        m["Power up"] = "Potenciar"
        m["Presence"] = "Presencia"
        m["Presets"] = "Ajustes preestablecidos"
        m["Press and hold one to keep it here"] = "Mantén presionado uno para guardarlo aquí"
        m["Prism"] = "Prisma"
        m["Pro tip"] = "Consejo pro"
        m["Projects"] = "Proyectos"
        m["Projects here are deleted for good after 30 days."] = "Los proyectos aquí se eliminan definitivamente después de 30 días."
        m["Protect skin"] = "Proteger piel"
        m["Pull In"] = "Atraer"
        m["Pulse"] = "Pulso"
        m["Punch"] = "Fuerza"
        m["Purple hue"] = "Tono morado"
        m["Purple lightness"] = "Luminosidad morada"
        m["Purple saturation"] = "Saturación morada"
        m["Push"] = "Empujar"
        m["Quiet the hiss and hum behind a voice."] = "Calla el siseo y el zumbido detrás de una voz."
        m["RETRO"] = "RETRO"
        m["RGB Split"] = "Separación RGB"
        m["RIFF"] = "RIFF"
        m["Radio"] = "Radio"
        m["Radius"] = "Radio"
        m["Rain"] = "Lluvia"
        m["Rainbow"] = "Arcoíris"
        m["Range"] = "Rango"
        m["Rate"] = "Frecuencia"
        m["Ratio"] = "Proporción"
        m["Reading aloud"] = "Leyendo en voz alta"
    }

    private fun part3(m: HashMap<String, String>) {
        m["Reading the picture…"] = "Leyendo la imagen…"
        m["Reading the sound"] = "Leyendo el sonido"
        m["Reading the stroke"] = "Leyendo el trazo"
        m["Ready when you are"] = "Listo cuando tú digas"
        m["Ready?"] = "¿Listo?"
        m["Recents"] = "Recientes"
        m["Recipe"] = "Receta"
        m["Recognizing"] = "Reconociendo"
        m["Recommended"] = "Recomendado"
        m["Record"] = "Grabar"
        m["Recover audio"] = "Recuperar audio"
        m["Rectangle"] = "Rectángulo"
        m["Red"] = "Rojo"
        m["Red hue"] = "Tono rojo"
        m["Red lightness"] = "Luminosidad roja"
        m["Red saturation"] = "Saturación roja"
        m["Redo"] = "Rehacer"
        m["Reduce Image Noise"] = "Reducir ruido de imagen"
        m["Reduce image noise"] = "Reducir ruido de imagen"
        m["Reduce noise"] = "Reducir ruido"
        m["Reduce video noise"] = "Reducir ruido del video"
        m["Reframe"] = "Reencuadrar"
        m["Reframed"] = "Reencuadrado"
        m["Relight"] = "Reiluminar"
        m["Remove"] = "Quitar"
        m["Remove BG"] = "Quitar fondo"
        m["Remove background"] = "Quitar fondo"
        m["Remove flickers"] = "Quitar parpadeo"
        m["Remove flickers is for videos"] = "Quitar parpadeo es solo para videos"
        m["Remove keyframe"] = "Quitar fotograma clave"
        m["Remove pauses"] = "Quitar pausas"
        m["Removed from favorites"] = "Quitado de favoritos"
        m["Removing the background"] = "Quitando el fondo"
        m["Rename"] = "Renombrar"
        m["Replace"] = "Reemplazar"
        m["Replace current captions"] = "Reemplazar subtítulos actuales"
        m["There are captions already. Delete them before making these?"] = "Ya hay subtítulos. ¿Quieres borrarlos antes de generar estos?"
        m["Delete them"] = "Borrar los anteriores"
        m["Keep them and add the new ones"] = "Dejarlos y agregar los nuevos"
        m["Reset"] = "Restablecer"
        m["Resize"] = "Cambiar tamaño"
        m["Resolution"] = "Resolución"
        m["Restore"] = "Restaurar"
        m["Restored"] = "Restaurado"
        m["Retouch"] = "Retoque"
        m["Retro"] = "Retro"
        m["Retro & Film"] = "Retro y película"
        m["Retro 70s"] = "Retro 70s"
        m["Retro Cartoon"] = "Caricatura retro"
        m["Reverse"] = "Invertir"
        m["Reverse swoosh"] = "Zumbido inverso"
        m["Reversing"] = "Invirtiendo"
        m["Rewind"] = "Rebobinar"
        m["Right"] = "Derecha"
        m["Right to Left"] = "De derecha a izquierda"
        m["Ripple"] = "Onda"
        m["Rise"] = "Subir"
        m["Riser"] = "Subida"
        m["Road trip"] = "Viaje en carretera"
        m["Robot"] = "Robot"
        m["Rock in"] = "Entrada balanceada"
        m["Rock out"] = "Salida balanceada"
        m["Roll"] = "Rodar"
        m["Room"] = "Habitación"
        m["Rosy"] = "Rosado"
        m["Rotate"] = "Girar"
        m["Rotation"] = "Rotación"
        m["Round"] = "Redondo"
        m["Round corners"] = "Esquinas redondeadas"
        m["Runs on this phone. The model is downloaded once."] = "Funciona en este teléfono. El modelo se descarga una sola vez."
        m["Rush"] = "Prisa"
        m["SALE"] = "OFERTA"
        m["STEP 1"] = "PASO 1"
        m["SUBSCRIBE"] = "SUSCRÍBETE"
        m["SUMMER"] = "VERANO"
        m["Sage"] = "Salvia"
        m["Saturation"] = "Saturación"
        m["Save"] = "Guardar"
        m["Save preset"] = "Guardar ajuste preestablecido"
        m["Saved to Pictures"] = "Guardado en Imágenes"
        m["Saved to your device"] = "Guardado en tu dispositivo"
        m["Scan"] = "Escanear"
        m["Scary"] = "Terror"
        m["Scenery"] = "Paisajes"
        m["Sci-Fi"] = "Ciencia ficción"
        m["Screen"] = "Pantalla"
        m["Script"] = "Guion"
        m["Search animations"] = "Buscar animaciones"
        m["Search audio effects"] = "Buscar efectos de audio"
        m["Search effects"] = "Buscar efectos"
        m["Search filters"] = "Buscar filtros"
        m["Search fonts"] = "Buscar fuentes"
        m["Search projects"] = "Buscar proyectos"
        m["Search sound effects"] = "Buscar efectos de sonido"
        m["Search stickers"] = "Buscar stickers"
        m["Search templates"] = "Buscar plantillas"
        m["Search transitions"] = "Buscar transiciones"
        m["Search your sounds"] = "Busca tus sonidos"
        m["Seaside"] = "Playa"
        m["Segments"] = "Segmentos"
        m["Select"] = "Seleccionar"
        m["Select all"] = "Seleccionar todo"
        m["Select tracking subject"] = "Selecciona el sujeto a seguir"
        m["Semitones"] = "Semitonos"
        m["Separating the voice"] = "Separando la voz"
        m["Serif"] = "Serif"
        m["Settings"] = "Configuración"
        m["Shade"] = "Sombra"
        m["Shadow"] = "Sombra"
        m["Shadows"] = "Sombras"
        m["Shake"] = "Sacudida"
        m["Shake in"] = "Entrada con sacudida"
        m["Shake out"] = "Salida con sacudida"
        m["Shape"] = "Forma"
        m["Shape Wipe"] = "Barrido con forma"
        m["Shapes"] = "Formas"
        m["Shapes the stretch from the keyframe before the playhead to the one after it."] = "Define el tramo desde el fotograma clave anterior al cursor hasta el siguiente."
        m["Share"] = "Compartir"
        m["Sharp on any phone"] = "Nítido en cualquier teléfono"
        m["Sharpen"] = "Enfocar"
        m["Shift"] = "Desplazamiento"
        m["Shoot and record"] = "Tomar y grabar"
        m["Shrink"] = "Encoger"
        m["Shrink in"] = "Entrada encogiendo"
        m["Shutdown"] = "Apagado"
        m["Shutter"] = "Obturador"
        m["Silver"] = "Plata"
        m["Similarity"] = "Similitud"
        m["Sink"] = "Hundir"
        m["Size"] = "Tamaño"
        m["Sky"] = "Cielo"
        m["Slats"] = "Láminas"
        m["Slide"] = "Deslizar"
        m["Slide down"] = "Hacia abajo"
        m["Slide in corner"] = "Desde esquina"
        m["Slide left"] = "A la izquierda"
        m["Slide out corner"] = "Salida por la esquina"
        m["Slide right"] = "A la derecha"
        m["Slide up"] = "Hacia arriba"
        m["Slide whistle"] = "Silbato deslizante"
        m["Slow the clip down first"] = "Primero haz más lento el clip"
        m["Slow the clip down first."] = "Primero haz más lento el clip."
        m["Small file for quick sharing"] = "Archivo pequeño para compartir rápido"
        m["Smaller files load faster"] = "Los archivos pequeños cargan más rápido"
        m["Smart"] = "Inteligente"
        m["Smart brush"] = "Pincel inteligente"
        m["Smart eraser"] = "Borrador inteligente"
        m["Smart lighting"] = "Iluminación inteligente"
        m["Smileys"] = "Caritas"
        m["Smooth"] = "Suave"
        m["Snap"] = "Chasquido"
        m["Snow"] = "Nieve"
        m["Soft"] = "Suave"
        m["Soft Day"] = "Día suave"
        m["Soft Light"] = "Luz suave"
        m["Soft Mix"] = "Mezcla suave"
        m["Soft Mono"] = "Mono suave"
        m["Soft light"] = "Luz suave"
        m["Soften"] = "Suavizar"
        m["Softness"] = "Suavidad"
        m["Something went wrong."] = "Algo salió mal."
        m["Sound FX"] = "Efectos de sonido"
        m["Sounds"] = "Sonidos"
        m["Sounds you bookmark show here."] = "Los sonidos que guardes aparecen aquí."
        m["Source code"] = "Código fuente"
        m["Space"] = "Espacio"
        m["Spacing"] = "Espaciado"
        m["Sparkle"] = "Destello"
        m["Speak over a video as it plays."] = "Habla sobre un video mientras se reproduce."
        m["Speech added"] = "Voz agregada"
        m["Speed"] = "Velocidad"
        m["Spill"] = "Derrame"
        m["Spin"] = "Girar"
        m["Spin in"] = "Entrada girando"
        m["Spin out"] = "Salida girando"
        m["Splice"] = "Empalme"
        m["Split"] = "Dividir"
        m["Split Screen"] = "Pantalla dividida"
        m["Spoken language"] = "Idioma hablado"
        m["Spooky"] = "Tenebroso"
        m["Spot"] = "Punto"
        m["Spotlight"] = "Foco"
        m["Spread"] = "Extensión"
        m["Spring"] = "Resorte"
        m["Spring out"] = "Salida con resorte"
        m["Squeak"] = "Chirrido"
        m["Squeeze"] = "Apretar"
        m["Stabilize"] = "Estabilizar"
        m["Stabilize is for videos"] = "Estabilizar es solo para videos"
        m["Stadium"] = "Estadio"
        m["Star"] = "Estrella"
        m["Stars"] = "Estrellas"
        m["Start"] = "Iniciar"
        m["Starting"] = "Iniciando"
        m["Steady, everyday motion"] = "Movimiento estable y cotidiano"
        m["Steps"] = "Pasos"
        m["Sticker"] = "Sticker"
        m["Stickers"] = "Stickers"
        m["Stinger"] = "Remate"
        m["Stop"] = "Detener"
        m["Stop on the frame you want, then Export"] = "Detente en el cuadro que quieras y luego toca Exportar"
        m["Straighten"] = "Enderezar"
        m["Streetlamp"] = "Farol"
        m["Strength"] = "Fuerza"
        m["Stroke"] = "Trazo"
        m["Studio"] = "Estudio"
        m["Style"] = "Estilo"
        m["Styles"] = "Estilos"
        m["Stylised"] = "Estilizado"
        m["Stylize"] = "Estilizar"
        m["Sub Boost"] = "Refuerzo de subgraves"
        m["Subscribe"] = "Suscríbete"
        m["Success"] = "Éxito"
        m["Summer '98"] = "Verano '98"
        m["Sunday"] = "Domingo"
        m["Sunset"] = "Atardecer"
        m["Sunset Glow"] = "Brillo de atardecer"
        m["Sunset duo"] = "Dúo atardecer"
        m["Super 8"] = "Super 8"
        m["Super resolution"] = "Superresolución"
        m["Sway"] = "Balanceo"
        m["Sweet"] = "Dulce"
        m["Swing"] = "Columpio"
        m["Swing in"] = "Entrada columpio"
        m["Swing out"] = "Salida columpio"
        m["Swipe in"] = "Entrada deslizada"
        m["Swipe out"] = "Salida deslizada"
        m["Swirl"] = "Remolino"
        m["Swish"] = "Silbido"
        m["Swoosh down"] = "Zumbido hacia abajo"
        m["Swooshes"] = "Zumbidos"
        m["THE END"] = "FIN"
        m["TOP 10"] = "TOP 10"
        m["TOP 5"] = "TOP 5"
        m["TRENDING"] = "TENDENCIA"
        m["Take a video's sound out as a clip of its own."] = "Saca el sonido de un video como un clip aparte."
        m["Takes the hum and hiss out from behind the sound."] = "Quita el zumbido y el siseo detrás del sonido."
        m["Tap the cross to stop"] = "Toca la cruz para detener"
        m["Tap the picture to take a colour from it"] = "Toca la imagen para tomar un color"
        m["Tap the preview to pick a colour"] = "Toca la vista previa para elegir un color"
        m["Tap to record"] = "Toca para grabar"
        m["Tape stop"] = "Parada de cinta"
        m["Target"] = "Objetivo"
        m["Teal & Orange"] = "Verde azulado y naranja"
        m["Teal & orange"] = "Verde azulado y naranja"
        m["Tech"] = "Tecnología"
        m["Telephone"] = "Teléfono"
        m["Teleprompter"] = "Teleprompter"
        m["Temp"] = "Temperatura"
        m["Temperature"] = "Temperatura"
        m["Templates"] = "Plantillas"
        m["Text"] = "Texto"
        m["Text Glow"] = "Brillo de texto"
    }

    private fun part4(m: HashMap<String, String>) {
        m["Text Outline"] = "Contorno de texto"
        m["Text Shadow"] = "Sombra de texto"
        m["Text and stickers"] = "Texto y stickers"
        m["Text template"] = "Plantilla de texto"
        m["Text to audio"] = "Texto a audio"
        m["Text to speech"] = "Texto a voz"
        m["Texture"] = "Textura"
        m["Thank you"] = "Gracias"
        m["That clip is gone."] = "Ese clip ya no existe."
        m["That file is too big to be captions."] = "Ese archivo es demasiado grande para ser subtítulos."
        m["That is not a project."] = "Eso no es un proyecto."
        m["That project has no document."] = "Ese proyecto no tiene documento."
        m["That title is gone."] = "Ese título ya no existe."
        m["The Trash is empty"] = "La Papelera está vacía"
        m["The boats head out before the town wakes.\n"] = "Los barcos zarpan antes de que despierte el pueblo.\n"
        m["The clip is silent."] = "El clip no tiene sonido."
        m["The clip's file cannot be read."] = "No se puede leer el archivo del clip."
        m["The clip's file is gone."] = "El archivo del clip ya no existe."
        m["The clip's file is missing."] = "Falta el archivo del clip."
        m["The copy was not made."] = "No se hizo la copia."
        m["The finest detail, the biggest file"] = "El máximo detalle, el archivo más grande"
        m["The microphone is not available."] = "El micrófono no está disponible."
        m["The photo could not be saved."] = "No se pudo guardar la foto."
        m["The photo is already well lit"] = "La foto ya está bien iluminada"
        m["The picture already looks balanced"] = "La imagen ya se ve equilibrada"
        m["The picture under the playhead, saved as a photo"] = "El cuadro bajo el cursor, guardado como foto"
        m["The text now shows for the whole video"] = "El texto ahora se muestra en todo el video"
        m["The video under it is missing."] = "Falta el video de abajo."
        m["There is no camera app to record with"] = "No hay app de cámara para grabar"
        m["There is no video to follow."] = "No hay video que seguir."
        m["There is no video under it to follow."] = "No hay video debajo que seguir."
        m["Thickness"] = "Grosor"
        m["Things"] = "Cosas"
        m["This clip has no sound."] = "Este clip no tiene sonido."
        m["This effect has nothing to set"] = "Este efecto no tiene nada que configurar"
        m["Threshold"] = "Umbral"
        m["Thriller"] = "Suspenso"
        m["Thud"] = "Golpe seco"
        m["Thunder"] = "Trueno"
        m["Tick tock"] = "Tic tac"
        m["Tilt"] = "Inclinar"
        m["Times"] = "Veces"
        m["Tint"] = "Matiz"
        m["To back"] = "Al fondo"
        m["To front"] = "Al frente"
        m["Tone"] = "Tono"
        m["Tools"] = "Herramientas"
        m["Top to Bottom"] = "De arriba hacia abajo"
        m["Toxic"] = "Tóxico"
        m["Track"] = "Seguir"
        m["Tracking"] = "Seguimiento"
        m["Tracking added"] = "Seguimiento agregado"
        m["Transcribe"] = "Transcribir"
        m["Transcript"] = "Transcripción"
        m["Transform"] = "Transformar"
        m["Transitions"] = "Transiciones"
        m["Trash"] = "Papelera"
        m["Travel"] = "Viajes"
        m["Travel diary"] = "Diario de viaje"
        m["Treble"] = "Agudos"
        m["Tremolo"] = "Trémolo"
        m["Trending"] = "Tendencias"
        m["Trippy"] = "Psicodélico"
        m["Tropical"] = "Tropical"
        m["Try again"] = "Intentar de nuevo"
        m["Try an example"] = "Prueba un ejemplo"
        m["Tumble"] = "Voltereta"
        m["Tumble out"] = "Salida con voltereta"
        m["Tunnel"] = "Túnel"
        m["Turn"] = "Giro"
        m["Turn what is said into text, then cut the video by deleting its lines."] = "Convierte lo que se dice en texto y luego corta el video borrando sus líneas."
        m["Turns"] = "Vueltas"
        m["Twice"] = "Dos veces"
        m["Twinkle"] = "Centelleo"
        m["Twist"] = "Torcer"
        m["Twist out"] = "Salida torcida"
        m["Type or paste a script. Each line becomes a caption of its own."] = "Escribe o pega un guion. Cada línea se vuelve un subtítulo."
        m["Type the words first, then choose how they come and go."] = "Primero escribe las palabras y luego elige cómo entran y salen."
        m["Type the words first, then give them an effect."] = "Primero escribe las palabras y luego dales un efecto."
        m["Type the words first, then give them this."] = "Primero escribe las palabras y luego aplícales esto."
        m["Type the words to be read aloud"] = "Escribe las palabras que se leerán en voz alta"
        m["Type what you will say; it scrolls over the picture while you record."] = "Escribe lo que vas a decir; se desplaza sobre la imagen mientras grabas."
        m["Typewriter"] = "Máquina de escribir"
        m["Umber"] = "Sombra tostada"
        m["Unboxing"] = "Unboxing"
        m["Underwater"] = "Bajo el agua"
        m["Undo"] = "Deshacer"
        m["Undo the last stroke"] = "Deshacer el último trazo"
        m["Undo: Split"] = "Deshacer: Dividir"
        m["Unlink"] = "Desvincular"
        m["Unlinked from this clip"] = "Desvinculado de este clip"
        m["Unmute\nclip"] = "Activar\naudio"
        m["Unpacking"] = "Desempacando"
        m["Untitled"] = "Sin título"
        m["Up"] = "Arriba"
        m["Use"] = "Usar"
        m["VHS"] = "VHS"
        m["VIBES"] = "VIBRAS"
        m["Vaporwave"] = "Vaporwave"
        m["Velvet"] = "Terciopelo"
        m["Version"] = "Versión"
        m["Very smooth motion"] = "Movimiento muy fluido"
        m["Vibe"] = "Vibra"
        m["Vibrance"] = "Intensidad"
        m["Vibrato"] = "Vibrato"
        m["Video"] = "Video"
        m["Video effects"] = "Efectos de video"
        m["Video frame"] = "Fotograma de video"
        m["Video quality"] = "Calidad de video"
        m["Videos"] = "Videos"
        m["Vignette"] = "Viñeta"
        m["Vintage"] = "Vintage"
        m["Vinyl"] = "Vinilo"
        m["Violet"] = "Violeta"
        m["Vivid"] = "Vívido"
        m["Vivid Landscape"] = "Paisaje vívido"
        m["Voice"] = "Voz"
        m["Voice changer"] = "Cambiador de voz"
        m["Voice characters"] = "Personajes de voz"
        m["Voice enhancement"] = "Mejora de voz"
        m["Voice filters"] = "Filtros de voz"
        m["Voice model"] = "Modelo de voz"
        m["Voiceover"] = "Voz en off"
        m["Volume"] = "Volumen"
        m["WAVE"] = "OLA"
        m["WORKOUT"] = "ENTRENO"
        m["WOW"] = "GUAU"
        m["WOW!"] = "¡GUAU!"
        m["Walkie-Talkie"] = "Walkie-talkie"
        m["Warm"] = "Cálido"
        m["Warm glow"] = "Brillo cálido"
        m["Warmth"] = "Calidez"
        m["Water"] = "Agua"
        m["Water drop"] = "Gota de agua"
        m["Wave"] = "Ola"
        m["Weekend"] = "Fin de semana"
        m["Western"] = "Western"
        m["Wheels"] = "Ruedas"
        m["Whip"] = "Látigo"
        m["Whip Pan"] = "Paneo rápido"
        m["Whisper"] = "Susurro"
        m["White Balance"] = "Balance de blancos"
        m["Whites"] = "Blancos"
        m["Whoosh"] = "Zumbido"
        m["Width"] = "Ancho"
        m["Wiggle in"] = "Entrada meneada"
        m["Wiggle out"] = "Salida meneada"
        m["Wind"] = "Viento"
        m["Wind-up"] = "Cuerda"
        m["Window"] = "Ventana"
        m["Veil colour"] = "Color del velo"
        m["Soft edge"] = "Borde suave"
        m["Off"] = "Apagado"
        m["The video shows through the letters, and the rest of the picture goes dark."] = "El video se ve a través de las letras y el resto de la imagen se oscurece."
        m["Winter Cool"] = "Frío invernal"
        m["Wipe"] = "Barrido"
        m["Wobble"] = "Tambaleo"
        m["Word by Word"] = "Palabra por palabra"
        m["Words"] = "Palabras"
        m["X axis"] = "Eje X"
        m["Y axis"] = "Eje Y"
        m["YES!"] = "¡SÍ!"
        m["Yellow"] = "Amarillo"
        m["Yellow hue"] = "Tono amarillo"
        m["Yellow lightness"] = "Luminosidad amarilla"
        m["Yellow saturation"] = "Saturación amarilla"
        m["You can leave CapCraft while the video saves"] = "Puedes salir de Exynos mientras se guarda el video"
        m["Your audio"] = "Tu audio"
        m["Your video is ready - change anything you like"] = "Tu video está listo; cambia lo que quieras"
        m["Zap"] = "Zap"
        m["Zoom"] = "Zoom"
        m["Zoom Away"] = "Alejamiento"
        m["Zoom Blur"] = "Desenfoque de zoom"
        m["Zoom In"] = "Acercar"
        m["Zoom Out"] = "Alejar"
        m["Zoom in"] = "Acercar"
        m["Zoom out"] = "Alejar"
        m["Zoom pulse"] = "Pulso de zoom"
        m["Zoom spin"] = "Zoom giratorio"
        m["Zoom spin out"] = "Salida con zoom giratorio"
        m["add audio"] = "agregar audio"
        m["add text"] = "agregar texto"
        m["edit failed"] = "error al editar"
        m["just now"] = "justo ahora"
        m["the engine has not been started"] = "el motor no se ha iniciado"
    }

    /** Palabras clave de los stickers en inglés → español, para buscar en español. */
    private val W: Map<String, String> = hashMapOf(
        "alarm" to "alarma despertador",
        "angel" to "ángel",
        "angry" to "enojado",
        "applause" to "aplausos",
        "arrow" to "flecha",
        "autumn" to "otoño",
        "avocado" to "aguacate",
        "awkward" to "incómodo",
        "backpack" to "mochila",
        "bag" to "bolsa",
        "ball" to "pelota bola",
        "balloon" to "globo",
        "beach" to "playa",
        "bell" to "campana",
        "bike" to "bici bicicleta",
        "birthday" to "cumpleaños",
        "black" to "negro",
        "blossom" to "flor",
        "blown" to "explota",
        "blue" to "azul",
        "blur" to "desenfoque",
        "bolt" to "rayo",
        "boom" to "bum explosión",
        "box" to "caja",
        "broken" to "roto",
        "bubble" to "burbuja",
        "bulb" to "foco",
        "burger" to "hamburguesa",
        "burst" to "estallido",
        "butterfly" to "mariposa",
        "bye" to "adiós",
        "cake" to "pastel",
        "call" to "llamada",
        "camera" to "cámara",
        "camping" to "campamento",
        "car" to "carro coche",
        "cat" to "gato",
        "celebrate" to "celebrar",
        "check" to "palomita",
        "cheers" to "salud brindis",
        "circle" to "círculo",
        "clap" to "aplauso",
        "clapper" to "claqueta",
        "clock" to "reloj",
        "cloud" to "nube",
        "clover" to "trébol",
        "cocktail" to "coctel",
        "coffee" to "café",
        "cold" to "frío",
        "collision" to "choque",
        "computer" to "computadora",
        "confetti" to "confeti",
        "controller" to "control",
        "cookie" to "galleta",
        "cool" to "chido",
        "crazy" to "loco",
        "cream" to "helado",
        "cross" to "cruz",
        "crossed" to "cruzados",
        "crown" to "corona",
        "cry" to "llorar",
        "curved" to "curva",
        "cycle" to "bici",
        "dance" to "bailar",
        "diamond" to "diamante",
        "disco" to "disco",
        "dizzy" to "mareado",
        "dog" to "perro",
        "done" to "listo",
        "donut" to "dona",
        "doodle" to "garabato",
        "dot" to "punto",
        "dots" to "puntos",
        "down" to "abajo",
        "drink" to "bebida",
        "drive" to "manejar",
        "ellipse" to "elipse",
        "exclamation" to "exclamación",
        "eye" to "ojo",
        "eyes" to "ojos",
        "film" to "película",
        "fingers" to "dedos",
        "fire" to "fuego",
        "first" to "primero",
        "flash" to "destello",
        "flight" to "vuelo",
        "flower" to "flor",
        "fries" to "papas",
        "funny" to "chistoso",
        "game" to "juego",
        "gem" to "gema",
        "gift" to "regalo",
        "globe" to "mundo",
        "goal" to "meta",
        "gold" to "oro",
        "green" to "verde",
        "grimace" to "mueca",
        "grin" to "sonrisa",
        "halo" to "aureola",
        "hands" to "manos",
        "happy" to "feliz",
        "headphones" to "audífonos",
        "heart" to "corazón",
        "hearts" to "corazones",
        "hello" to "hola",
        "hexagon" to "hexágono",
        "hide" to "ocultar",
        "highlight" to "resaltar",
        "hmm" to "mmm",
        "hot" to "caliente",
        "hug" to "abrazo",
        "hundred" to "cien",
        "ice" to "hielo",
        "idea" to "idea",
        "island" to "isla",
        "key" to "llave",
        "king" to "rey",
        "kitty" to "gatito",
        "laptop" to "laptop",
        "laugh" to "risa",
        "launch" to "lanzar",
        "leaf" to "hoja",
        "left" to "izquierda",
        "lightning" to "rayo",
        "like" to "megusta",
        "line" to "línea",
        "lines" to "líneas",
        "lit" to "prendido",
        "location" to "ubicación",
        "look" to "mirar",
        "loop" to "bucle",
        "love" to "amor",
        "luck" to "suerte",
        "luggage" to "maleta",
        "mad" to "enojado",
        "magic" to "magia",
        "map" to "mapa",
        "mark" to "marca",
        "me" to "yo",
        "medal" to "medalla",
        "microphone" to "micrófono",
        "mind" to "mente",
        "mobile" to "celular",
        "money" to "dinero",
        "monkey" to "mono",
        "moon" to "luna",
        "mosaic" to "mosaico",
        "motion" to "movimiento",
        "mountain" to "montaña",
        "movie" to "película cine",
        "muscle" to "músculo",
        "music" to "música",
        "new" to "nuevo",
        "night" to "noche",
        "no" to "no",
        "note" to "nota",
        "notes" to "notas",
        "notify" to "notificar",
        "ok" to "ok",
        "orange" to "naranja",
        "oval" to "óvalo",
        "palm" to "palmera",
        "party" to "fiesta",
        "peace" to "paz",
        "perfect" to "perfecto",
        "phone" to "teléfono",
        "photo" to "foto",
        "pin" to "pin",
        "pixel" to "pixel",
        "pizza" to "pizza",
        "place" to "lugar",
        "plane" to "avión",
        "please" to "porfavor",
        "point" to "señalar",
        "pointer" to "puntero",
        "popcorn" to "palomitas",
        "popper" to "confeti",
        "pow" to "pum",
        "pray" to "rezar",
        "present" to "regalo",
        "puppy" to "cachorro",
        "purple" to "morado",
        "pushpin" to "chincheta",
        "queen" to "reina",
        "question" to "pregunta",
        "rainbow" to "arcoíris",
        "raised" to "arriba",
        "rays" to "rayos",
        "record" to "grabar",
        "rectangle" to "rectángulo",
        "red" to "rojo",
        "rhombus" to "rombo",
        "right" to "derecha",
        "ring" to "anillo",
        "rocket" to "cohete",
        "roll" to "rodar",
        "rolling" to "rodando",
        "rose" to "rosa",
        "round" to "redondo",
        "rule" to "regla",
        "sad" to "triste",
        "sailboat" to "velero",
        "scream" to "grito",
        "scribble" to "garabato",
        "sea" to "mar",
        "see" to "ver",
        "shine" to "brillo",
        "shock" to "sorpresa",
        "silly" to "tonto",
        "sing" to "cantar",
        "sleep" to "dormir",
        "smile" to "sonrisa",
        "snow" to "nieve",
        "song" to "canción",
        "sparkle" to "brillo",
        "sparkles" to "brillos",
        "sparkling" to "brillante",
        "speech" to "diálogo",
        "speed" to "velocidad",
        "spiral" to "espiral",
        "square" to "cuadrado",
        "squiggle" to "garabato",
        "star" to "estrella",
        "stars" to "estrellas",
        "strawberry" to "fresa",
        "stroke" to "trazo",
        "strong" to "fuerte",
        "struck" to "asombrado",
        "suitcase" to "maleta",
        "sun" to "sol",
        "sunflower" to "girasol",
        "sunglasses" to "lentes",
        "sunny" to "soleado",
        "sunrise" to "amanecer",
        "sushi" to "sushi",
        "sweat" to "sudor",
        "swirl" to "remolino",
        "swoosh" to "zumbido",
        "taco" to "taco",
        "talk" to "hablar",
        "target" to "diana",
        "tea" to "té",
        "tears" to "lágrimas",
        "tent" to "tienda",
        "thanks" to "gracias",
        "thinking" to "pensando",
        "thumbs" to "pulgar",
        "tick" to "palomita",
        "time" to "tiempo",
        "tired" to "cansado",
        "toast" to "brindis",
        "tongue" to "lengua",
        "touched" to "conmovido",
        "train" to "tren",
        "tree" to "árbol",
        "triangle" to "triángulo",
        "trophy" to "trofeo",
        "two" to "dos",
        "underline" to "subrayado",
        "unicorn" to "unicornio",
        "up" to "arriba",
        "victory" to "victoria",
        "warning" to "advertencia",
        "watermelon" to "sandía",
        "wave" to "ola saludo",
        "win" to "ganar",
        "wink" to "guiño",
        "world" to "mundo",
        "wow" to "guau",
        "wrong" to "mal",
        "yay" to "yupi",
        "yellow" to "amarillo",
        "yes" to "sí",
        "zany" to "loco",
        "zigzag" to "zigzag",
    )

    private val progress = Regex("""^(.+?)(…?\s+\d+%)$""")
    private val counted = Regex("""^(.+?) \(([^()]+)\)$""")
    private val toggled = Regex("""^(.+) (on|off)$""")

    /** El texto en español, o el original si no hay traducción. */
    fun t(text: String): String {
        M[text]?.let { return it }
        if (text.startsWith("Undo: ")) return "Deshacer: " + t(text.removePrefix("Undo: "))
        if (text.startsWith("Redo: ")) return "Rehacer: " + t(text.removePrefix("Redo: "))
        progress.matchEntire(text)?.let { r -> M[r.groupValues[1]]?.let { return it + r.groupValues[2] } }
        counted.matchEntire(text)?.let { r -> M[r.groupValues[1]]?.let { return "$it (${r.groupValues[2]})" } }
        toggled.matchEntire(text)?.let { r ->
            M[r.groupValues[1]]?.let { return it + if (r.groupValues[2] == "on") ": activado" else ": desactivado" }
        }
        return text
    }

    private fun plain(s: String): String =
        Normalizer.normalize(s, Normalizer.Form.NFD).replace(Regex("\\p{Mn}+"), "").lowercase()

    /** Si [name] coincide con lo buscado, en inglés o en español, con o sin acentos. */
    fun hit(name: String, query: String): Boolean {
        val q = plain(query.trim())
        if (q.isEmpty()) return true
        return plain(name).contains(q) || plain(t(name)).contains(q)
    }

    /** Las palabras clave de un sticker más sus equivalentes en español, sin acentos. */
    fun stickerWords(words: String): List<String> =
        words.split(' ').flatMap { w -> listOf(w) + (W[w]?.split(' ') ?: emptyList()) }.map { plain(it) }

    fun plainQuery(query: String): String = plain(query.trim())
}

/** El mismo Text de Material 3, pero mostrando el texto en español. */
@Composable
fun Text(
    text: String,
    modifier: Modifier = Modifier,
    color: Color = Color.Unspecified,
    fontSize: TextUnit = TextUnit.Unspecified,
    fontStyle: FontStyle? = null,
    fontWeight: FontWeight? = null,
    fontFamily: FontFamily? = null,
    letterSpacing: TextUnit = TextUnit.Unspecified,
    textDecoration: TextDecoration? = null,
    textAlign: TextAlign? = null,
    lineHeight: TextUnit = TextUnit.Unspecified,
    overflow: TextOverflow = TextOverflow.Clip,
    softWrap: Boolean = true,
    maxLines: Int = Int.MAX_VALUE,
    minLines: Int = 1,
    onTextLayout: ((TextLayoutResult) -> Unit)? = null,
    style: TextStyle = LocalTextStyle.current,
) = androidx.compose.material3.Text(
    text = Es.t(text),
    modifier = modifier,
    color = color,
    fontSize = fontSize,
    fontStyle = fontStyle,
    fontWeight = fontWeight,
    fontFamily = fontFamily,
    letterSpacing = letterSpacing,
    textDecoration = textDecoration,
    textAlign = textAlign,
    lineHeight = lineHeight,
    overflow = overflow,
    softWrap = softWrap,
    maxLines = maxLines,
    minLines = minLines,
    onTextLayout = onTextLayout,
    style = style,
)
