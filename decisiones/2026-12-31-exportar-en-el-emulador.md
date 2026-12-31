# En el emulador se exporta a 720p; 1080p y 4K se revisan en el celular
Estado: vigente
Decidió: la IA
## Qué se decidió
El escenario `exportar` usa la opción WhatsApp (720p a 30).
## Por qué
El emulador no tiene chip de video: usa `c2.android.avc.encoder`, el codificador por software de Android. En 1080p a 60
deja de recibir cuadros tras los primeros 8 y Exynos se rinde a los 10 s, dos veces. Pasó igual el 11 de diciembre
(corrida 48729250039) y el 30, así que no viene de un cambio reciente. Exynos lo avisa bien: «No se pudo terminar».
## Qué no funcionó
Detener la grabación de pantalla, que usa el mismo codificador: se atoró igual.
## Pendiente
Ese mismo codificador es el **plan de rescate** de Exynos en el celular, cuando el chip se atora
(`again_in_software`, `encode.rs`). Si también se atora ahí, el rescate no sirve en 1080p. Sin confirmar en el S25 Ultra.
## Cómo se comprueba
Puntos 2 a 5 de `pruebas/TABLA.md`, y la lista «Solo en tu celular».
