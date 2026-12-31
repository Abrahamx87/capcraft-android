# Al reproducir, nada compite con la imagen y los cortes se abren antes
Estado: vigente
Decidió: la IA; Abraham mandó un video: «otra vez se traba y no puedo ver el edit»
## Qué se decidió
- Mientras se reproduce no empieza ningún trabajo de fondo, y las copias ligeras se detienen entre cuadros
  (`Prefetcher::playing`, `yield_to_playback`). Siguen solas 2 s después de parar.
- `Monitor::prefetch` abre **todos** los archivos de los próximos 2 s, uno por trabajo, y después de mover el cursor.
- Los lectores de clips que ya pasaron se cierran (`close_passed`): el chip del celular solo atiende unos cuantos a la vez.
- Se decodifican 16 cuadros por adelantado (eran 8) con 3 o 4 hilos (eran 2), y la app dibuja 1/6 de segundo por adelantado a
  cualquier velocidad de cuadros (`framesAhead`; antes 4 cuadros fijos, que a 60 son 1/15).
## Por qué
En su video la línea de tiempo iba a 120 y la imagen caía a 4-17 cuadros, con pausas de hasta 0.4 s. Su proyecto (Psycho, 29
tomas de hasta 3414x1920 en 31 s, a 60) reproducido en la nube, 2 núcleos, solo lectura de video:

| Caso | Antes | Ahora |
|---|---|---|
| En pausa y luego play, 16 s | 21-22 perdidos, 374 ms | 0 de 960 cuadros perdidos, pausa mayor 24 ms |
| Play en frío, 16 s | 49-54 perdidos, 400 ms | 11-21 perdidos, 117 ms |
| Play mientras se hacen las copias, 17 s | 485 de 1020 perdidos, 957 ms | 43 perdidos, 142 ms |
## Qué no funcionó
- Mirar solo el instante de 2 s adelante: tras dar play, todo corte antes de eso se abría tarde.
- Pedir ese archivo **antes** de mover el cursor: un cursor que salta vacía la fila y el pedido se perdía, pero contaba como hecho.
- Al acabarse un video, buscar el último cuadro rebobinando: leía el archivo entero otra vez (577 ms) en cada corte.
- Adivinar por el cursor que se está reproduciendo: un equipo que tarda segundos por cuadro salta como si buscara, y las copias volvían.
  La app lo dice (`mark_playing`).
## Cómo se comprueba
`cargo run --release -p concat-host --features gpu --example pace -- CARPETA 15 16 plain paused`, pruebas de `prefetch.rs` y
`pool.rs`, y el escenario `fluido`. Sin confirmar: el S25 Ultra, sobre todo cuántos videos a la vez atiende su chip (4 lectores).
