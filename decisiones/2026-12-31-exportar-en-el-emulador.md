# El video exportado se mide en Linux; el emulador solo revisa que la app siga viva
Estado: vigente
Decidió: la IA
## Qué se decidió
`pruebas/exportar_motor.py` exporta con el motor real de Exynos a 1080p y 4K, a 60, y mide el archivo. El escenario
`exportar` del emulador solo comprueba que la app sigue trabajando al salir de ella y que avisa cómo terminó.
## Por qué
El emulador no tiene chip de video: usa `c2.android.avc.encoder`, el codificador por software de Android, y con FFmpeg
deja de recibir cuadros siempre tras los primeros 8. Exynos se rinde a los 10 s, dos veces, y avisa «No se pudo terminar».
Pasó igual el 11 de diciembre (corrida 48729250039), así que no viene de un cambio reciente. Las copias ligeras de los
videos fallan ahí por lo mismo.
## Qué no funcionó
- Detener la grabación de pantalla, que usa el mismo codificador: se atoró igual.
- Bajar a 720p a 30: se atoró igual, también en 8 cuadros. No es cuestión de tamaño ni de lentitud.
## Pendiente
Ese mismo codificador es el **plan de rescate** de Exynos en el celular cuando el chip se atora (`again_in_software` en
`concat-export`, `attempts` en `concat-media/src/encode.rs`). Si también se atora ahí, el rescate no sirve. Sin confirmar
en el S25 Ultra.
## Cómo se comprueba
Puntos 2 a 5 de `pruebas/TABLA.md`, y la lista «Solo en tu celular».
