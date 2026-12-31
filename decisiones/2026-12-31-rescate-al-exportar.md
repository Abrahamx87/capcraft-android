# El rescate al exportar no usa el cuadro de prueba de FFmpeg
Estado: vigente
Decidió: Abraham aprobó arreglarlo en una rama aparte; la solución la decidió la IA
## Qué se decidió
1. Al codificador por software de Android (`Attempt::Component`) ya no se le piden los encabezados por adelantado
   (`headers_up_front` en `concat-media/src/encode.rs`). Los manda con su primer paquete y ahí los lee el archivo.
2. Con cualquier codificador, si el primer paquete no es un cuadro clave, la exportación falla con aviso. Si era el chip,
   se intenta otra vez con el rescate. Nunca se entrega ese video como terminado.
## Por qué
Para sacar los encabezados, FFmpeg (`mediacodec_generate_extradata`) codifica un cuadro inventado, cierra el video y
reinicia el codificador. El de Android se atoraba tras 8 cuadros o seguía contando desde el inventado: los cuadros clave
caían en 119, 239 y 359 en vez de 0, 120 y 240, y el video empezaba sin el primero.
## Qué no funcionó
Bajar el tamaño o quitar la grabación de pantalla: no era lentitud.
## Qué no se tocó
El chip del celular se abre igual que siempre. En el emulador, el primer intento todavía se atora 10 s y luego entra el
rescate. Sin confirmar: si el S25 Ultra llega a usar el rescate.
## Cómo se comprueba
Punto 5 de `pruebas/TABLA.md`. Corrida 52919102775, exportando desde la app a 1080p y 60: 360 de 360 cuadros, y sonido y
letra en su lugar.
