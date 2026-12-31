# Los textos siguen a su toma uno por uno
Estado: vigente
Decidió: la IA
## Qué se decidió
`linkage.rs` ignora movimientos de menos de 2 ms y acomoda cada texto por separado.
## Por qué
Al dividir una toma, la pista se recorre millonésimas de segundo y los textos la seguían.
## Qué no funcionó
Mover todos los textos en grupo: si uno chocaba, todos se iban al primer hueco libre (7:05 en vez de 3:47).
## Cómo se comprueba
Las pruebas de `linkage.rs`, que ahora corren con las del motor.
