# Con el semáforo en rojo no se publica
Estado: vigente
Decidió: Abraham
## Qué se decidió
`release.yml` llama a `criticas.yml` y solo publica si todo sale en verde. Vale para cualquier chat o IA que publique.
## Por qué
Hay más de un chat publicando en este repo, y Abraham ya entrega trabajos a artistas con Exynos.
## Qué cuesta
Cada versión tarda unos 30 minutos en salir, en vez de unos 10. Abraham lo aceptó. El APK y las pruebas corren a la vez
para no sumar los dos tiempos. Descargar la actualización en el celular es igual de rápido.
## Qué no funcionó
Bajar los paquetes de Ubuntu en cada prueba: su servidor se colgó en dos corridas y habría frenado versiones buenas. Ahora
se guardan en la caché de GitHub (`.github/paquetes.sh`) y hay un servidor de respaldo.
## Qué no hacer
No quitar un punto, aflojar un límite ni publicar a mano para saltarse el rojo. Si urge, lo decide Abraham.
## Cómo se comprueba
Una corrida manual de Release es un ensayo: hace todo menos publicar, y «¿Se puede publicar?» dice qué habría pasado.
