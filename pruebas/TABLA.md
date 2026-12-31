# Las 10 cosas que no pueden fallar en Exynos

La regla: **con un punto en rojo no se publica versión nueva.** Lo que no se pudo comprobar también cuenta como rojo.

| # | Qué no puede fallar | Cómo se comprueba | Se cumple si |
|---|---|---|---|
| 1 | La app abre sin cerrarse | `smoke` | Llega a la pantalla de inicio |
| 2 | Exportar termina y el video sale completo | `exportar` | 720x1280 a 30 cuadros (opción WhatsApp), máximo 1 cuadro de diferencia, duración exacta y colores correctos |
| 3 | Imagen y sonido van juntos | `exportar` | Un destello y un pitido coinciden (menos de 0.045 s) al inicio y al final del video |
| 4 | La letra entra y sale a tiempo | `exportar` | El texto aparece y se va a menos de 0.04 s de su lugar |
| 5 | Exportar sigue aunque salgas de la app | `exportar` | Se sale a media exportación y el video se guarda |
| 6 | No se pierde trabajo si la app se cierra de golpe | `guardar` | Se mata la app 4 s después de un cambio y el proyecto abre con ese cambio |
| 7 | Cortar y poner letra al ritmo | `comodidad` | Los cortes quedan pegados y las frases en orden, revisado en el proyecto guardado |
| 8 | Las transiciones de proyectos viejos se ven | `transicion` | Cuatro transiciones retiradas del catálogo siguen saliendo en su corte |
| 9 | Un lyric con 230 textos no congela la app | `muchos` | Abre y play responde |
| 10 | La nube no pisa ni pierde nada | `amigable` | Baja, compara y pregunta si hubo cambios en los dos lados (contra una nube falsa) |

Además corren las pruebas internas del motor (Rust). Existían, pero ningún flujo de GitHub las corría hasta ahora.

## Cómo se corren
- Solas, cuando la rama `espanol` cambia de versión: `.github/workflows/criticas.yml`. El semáforo sale en el resumen
  de la corrida: https://github.com/Abrahamx87/capcraft-android/actions/workflows/criticas.yml
- Los escenarios viven en `.github/emulator/scenarios/`. `medir.py` mide el video exportado y `test_medir.py`
  comprueba que esa regla detecte sonido tarde, letra tarde, letra que falta y video mudo.
- **Hoy solo avisan.** No detienen `release.yml`; ese paso lo decide Abraham.

## Solo en tu celular
El emulador no tiene la gráfica del S25 Ultra, así que esto no lo cubre la tabla y se revisa a mano en cada versión.
Ahí tampoco se puede exportar a 1080p ni 4K (ver `decisiones/2026-12-31-exportar-en-el-emulador.md`):
- [ ] Exportar un lyric real en 4K a 60, de principio a fin, y anotar cuánto tardó.
- [ ] Exportar otro en 1080p a 60 (opción Instagram y TikTok).
- [ ] Reproducir ese mismo proyecto sin tirones.
- [ ] Que los efectos de luz y fuego se vean bien.
- [ ] Actualizar desde la versión anterior dentro de la app.

## Al cambiar la tabla
Si aparece una falla que llegó hasta Abraham, se agrega primero la prueba que la detecta y luego el arreglo. No se
afloja un límite para que un punto pase a verde: si el límite estaba mal, se explica en `decisiones/`.
