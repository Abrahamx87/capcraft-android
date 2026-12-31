# Al exportar, lo que no se mueve se lee una sola vez
Estado: vigente
Decidió: la IA; Abraham pidió exportar mucho más rápido con la misma calidad
## Qué se decidió
Títulos, imágenes y figuras se entregan como el mismo cuadro y la gráfica no los vuelve a subir. Cada clip se lee por
adelantado en su propio hilo (`concat-export/src/ahead.rs`).
## Por qué
Medido en la nube a 1080p y 60: un lyric con 8 títulos bajó de 126.7 a 69.3 s, con 0 cuadros distintos.
## Qué no funcionó
Usar `.repeating()`: convertía y subía cada imagen fija en cada cuadro.
## Cómo se comprueba
Puntos 2 a 4 de `pruebas/TABLA.md`. Cuánto gana el S25 Ultra está sin confirmar.
