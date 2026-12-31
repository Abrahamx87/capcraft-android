# El video exportado se mide en Linux; el emulador solo revisa que la app siga viva
Estado: vigente
Decidió: la IA
## Qué se decidió
`pruebas/exportar_motor.py` exporta con el motor real de Exynos a 1080p y 4K, a 60, y mide el archivo. El escenario
`exportar` del emulador solo comprueba que la app sigue trabajando al salir de ella y que avisa cómo terminó.
## Por qué
El emulador no tiene chip de video: usa `c2.android.avc.encoder`, el codificador por software de Android, y con FFmpeg
deja de recibir cuadros tras los primeros 8. Exynos se rinde a los 10 s y empieza otra vez con ese mismo codificador.
Pasó igual el 11 de diciembre (corrida 48729250039), así que no viene de un cambio reciente. Las copias ligeras de los
videos fallan ahí por lo mismo.
## Qué no funcionó
- Detener la grabación de pantalla, que usa el mismo codificador: se atoró igual.
- Bajar a 720p a 30: se atoró igual, también en 8 cuadros. No es cuestión de tamaño ni de lentitud.
## Falla abierta: el plan de rescate puede dar un video dañado
Ese mismo codificador es el **plan de rescate** de Exynos en el celular cuando el chip se atora (`again_in_software` en
`concat-export`, `attempts` en `concat-media/src/encode.rs`). En el emulador se vieron dos finales:
- Se atora otra vez y Exynos avisa «No se pudo terminar» (corridas 52901214645 y 52911249951).
- Termina y avisa «Video exportado», pero el archivo está dañado (corrida 52914457676, 1080p a 60). El primer paquete no
  es un cuadro clave: los cuadros clave caen en 1.983, 3.983 y 5.983 s en vez de 0, 2 y 4, así que se perdió el del
  inicio y la imagen quedó recorrida un cuadro. FFmpeg solo pudo leer 241 de 360 cuadros. El sonido salió bien.

Sin confirmar: por qué se pierde ese cuadro, y si pasa en el S25 Ultra (solo importa ahí si el chip se atora). Falta como
mínimo que Exynos revise que el archivo empiece con un cuadro clave antes de decir «Video exportado».
## Cómo se comprueba
Puntos 2 a 5 de `pruebas/TABLA.md`, y la lista «Solo en tu celular».
