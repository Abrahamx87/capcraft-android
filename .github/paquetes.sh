#!/usr/bin/env bash
# Instala paquetes de Ubuntu sin depender de que su servidor responda: los .deb se guardan en la caché de GitHub
# (carpeta que da el primer argumento) y se reutilizan. Si faltan o no sirven, los baja, y si el servidor de siempre se
# cuelga cambia a otro. Uso: .github/paquetes.sh <carpeta> <paquete>...
set -uo pipefail
debs="$(realpath -m "$1")"
shift
mkdir -p "$debs/partial"

installed() { dpkg -s "$@" >/dev/null 2>&1; }
finish() {
  sudo rm -rf "$debs/partial" "$debs/lock"
  sudo chown -R "$(id -u):$(id -g)" "$debs"
  exit 0
}

if ls "$debs"/*.deb >/dev/null 2>&1; then
  sudo DEBIAN_FRONTEND=noninteractive dpkg -i "$debs"/*.deb >/dev/null 2>&1
  installed "$@" && { echo "Paquetes: de la caché"; finish; }
fi

options=(-o Acquire::http::Timeout=20 -o Acquire::Retries=2 -o "Dir::Cache::archives=$debs" -o APT::Keep-Downloaded-Packages=true)
for n in 1 2 3 4 5 6; do
  timeout -k 10 150 sudo apt-get "${options[@]}" update >/dev/null &&
    timeout -k 10 240 sudo DEBIAN_FRONTEND=noninteractive apt-get "${options[@]}" install -y "$@" >/dev/null
  installed "$@" && { echo "Paquetes: descargados (intento $n)"; finish; }
  sudo killall -q apt-get dpkg || true
  sudo dpkg --configure -a >/dev/null 2>&1 || true
  # el espejo de Azure es el que se cuelga: desde el segundo intento, el servidor principal de Ubuntu
  sudo sed -i 's#azure\.archive\.ubuntu\.com#archive.ubuntu.com#g' /etc/apt/apt-mirrors.txt /etc/apt/sources.list /etc/apt/sources.list.d/* 2>/dev/null || true
  sleep 5
done
echo '::error::El servidor de paquetes no respondió: vuelve a correr la prueba, no es una falla de la app'
exit 1
