# Las 10 cosas que no pueden fallar en Exynos

La regla: **con un punto en rojo no se publica versión nueva.** Lo que no se pudo comprobar también cuenta como rojo.

| # | Qué no puede fallar | Cómo se comprueba | Se cumple si |
|---|---|---|---|
| 1 | La app abre sin cerrarse | `smoke` | Llega a la pantalla de inicio |
| 2 | Exportar da un video completo | `pruebas/exportar_motor.py` | En 1080p y en 4K, a 60: 360 cuadros (máximo 1 de diferencia), duración exacta y colores correctos |
| 3 | Imagen y sonido van juntos | `pruebas/exportar_motor.py` | Un destello y un pitido coinciden (menos de 0.045 s) al inicio y al final del video |
| 4 | La letra entra y sale a tiempo | `pruebas/exportar_motor.py` | El texto aparece y se va a menos de 0.04 s de su lugar |
| 5 | Si sales mientras exporta, sigue viva y avisa | `exportar` | Android la deja trabajando, avisa cómo terminó y no se cierra; si dice «Video exportado», ese video está completo |
| 6 | No se pierde trabajo si la app se cierra de golpe | `guardar` | Se mata la app 4 s después de un cambio y el proyecto abre con ese cambio |
| 7 | Cortar y poner letra al ritmo | `comodidad` | Los cortes quedan pegados y las frases en orden, revisado en el proyecto guardado |
| 8 | Las transiciones de proyectos viejos se ven | `transicion` | Cuatro transiciones retiradas del catálogo siguen saliendo en su corte |
| 9 | Un lyric con 230 textos no congela la app | `muchos` | Abre y play responde |
| 10 | La nube no pisa ni pierde nada | `amigable` | Baja, compara y pregunta si hubo cambios en los dos lados (contra una nube falsa) |

Además corren las pruebas internas del motor (Rust). Existían, pero ningún flujo de GitHub las corría hasta ahora.

## Cómo se corren
- Antes de unir un arreglo: en una rama que empiece con `pruebas-`, al cambiar algo de `pruebas/`.
- Con cada versión nueva en `espanol`: `release.yml` arma el APK y corre esta tabla al mismo tiempo. El semáforo sale en
  el resumen de la corrida: https://github.com/Abrahamx87/capcraft-android/actions/workflows/release.yml
- Los escenarios viven en `.github/emulator/scenarios/`, y el video de prueba se arma en `.github/emulator/proyecto.py`. `medir.py` mide el video exportado y `test_medir.py`
  comprueba que esa regla detecte sonido tarde, letra tarde, letra que falta y video mudo.
- **En rojo no se publica.** La versión anterior se queda como estaba. Al subir el arreglo a `espanol` se intenta otra
  vez, sin cambiar el número de versión.
- Si el rojo fue de GitHub y no de Exynos (un servidor que no respondió), en la corrida: «Re-run failed jobs».

## Solo en tu celular
Los puntos 2 a 4 usan el motor de Exynos en una computadora de GitHub, con otro codificador. El chip de video y la
gráfica del S25 Ultra solo se prueban en el S25 Ultra (ver `decisiones/2026-12-31-exportar-en-el-emulador.md`):
- [ ] Exportar un lyric real en 4K a 60, saliendo de la app a la mitad, y anotar cuánto tardó.
- [ ] Exportar otro en 1080p a 60 (opción Instagram y TikTok).
- [ ] Reproducir ese mismo proyecto sin tirones.
- [ ] Que los efectos de luz y fuego se vean bien.
- [ ] Actualizar desde la versión anterior dentro de la app.

## Al cambiar la tabla
Si aparece una falla que llegó hasta Abraham, se agrega primero la prueba que la detecta y luego el arreglo. No se
afloja un límite para que un punto pase a verde: si el límite estaba mal, se explica en `decisiones/`.
