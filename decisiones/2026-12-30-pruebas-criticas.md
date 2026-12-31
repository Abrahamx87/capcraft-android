# Diez pruebas críticas y una carpeta de decisiones
Estado: vigente. Lo de publicar quedó en `2026-12-31-semaforo-frena-la-publicacion.md`
Decidió: Abraham aprobó la tabla y esta carpeta
## Qué se decidió
Una tabla corta (`pruebas/TABLA.md`) con semáforo, y memoria escrita dentro del repo.
## Por qué
Había buenos escenarios, pero en cada cambio corría solo uno, ninguno revisaba el video exportado y las pruebas del
motor no corrían en GitHub. Abraham ya recibe encargos de artistas y necesita Exynos sin errores.
## Qué no funcionó
Se descartó rsc-brain: pide un servidor con Docker siempre encendido, y Abraham trabaja casi siempre desde el celular.
## Cómo se comprueba
La corrida «Criticas» de GitHub Actions.
