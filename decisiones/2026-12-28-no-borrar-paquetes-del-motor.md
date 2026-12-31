# Los efectos y transiciones viejos se ocultan, no se borran
Estado: vigente
Decidió: Abraham pidió un catálogo solo con lo nuevo; ocultar en vez de borrar lo decidió la IA
## Qué se decidió
El panel ofrece solo las transiciones nuevas. Las viejas siguen dentro de `concat-effects/packages`, sin mostrarse.
## Por qué
Cada proyecto guarda el nombre interno de sus transiciones. Si el paquete no existe, el corte sale en seco.
## Qué no funcionó
La 0.0.31 borró 100 transiciones, y en «1125-01» cuatro de seis cortes se quedaron sin la suya. Regresaron en la 0.0.68.
## Cómo se comprueba
Punto 8 de `pruebas/TABLA.md` y la prueba `transitions_out_of_the_picker_still_resolve`.
