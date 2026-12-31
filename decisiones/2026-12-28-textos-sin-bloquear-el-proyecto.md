# Los textos no se pintan con el proyecto tomado
Estado: vigente
Decidió: la IA
## Qué se decidió
`MobileSession::monitor_list` copia el proyecto, pinta lo que está en pantalla y deja el resto a varios hilos.
## Por qué
La pantalla esperaba a que se pintaran todos los textos.
## Qué no funcionó
Pintarlos con `self.lock()` tomado: en el S25 Ultra, un lyric de 229 textos dejó la app sin responder (0.0.67).
## Cómo se comprueba
Punto 9 de `pruebas/TABLA.md`. La fluidez en el celular real está sin confirmar.
