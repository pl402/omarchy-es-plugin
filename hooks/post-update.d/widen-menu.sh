#!/bin/bash
# Ensancha la tarjeta del menú de Omarchy.
#
# El menú que usa la barra y el comando `omarchy-menu` es el plugin de primera
# parte /usr/share/omarchy/shell/plugins/menu, no el clon omarchy-es.menu de
# este repositorio: PluginRegistry.qml rechaza cualquier plugin de usuario cuyo
# id empiece con "omarchy.", porque ese espacio de nombres está reservado.
# Por eso el ancho se parchea en el archivo del sistema, y por eso
# `omarchy update` lo revierte y hace falta este hook.
#
# El ancho vive en menu-width.conf, en la raíz del repositorio, para que
# persista con el resto de la configuración.
#
# Uso: widen-menu.sh [ancho]   (sin argumento toma el de menu-width.conf)
set -euo pipefail

# El hook se instala como enlace simbólico, así que hay que resolverlo para
# encontrar el repositorio.
self=$(readlink -f "${BASH_SOURCE[0]}")
repo=$(cd "$(dirname "$self")/../.." && pwd)
conf="$repo/menu-width.conf"

width="${1-}"
if [[ -z $width && -f $conf ]]; then
  # shellcheck source=/dev/null
  source "$conf"
  width="${MENU_WIDTH-}"
fi
width="${width:-300}"

[[ $width =~ ^[0-9]+$ ]] || { echo "widen-menu: ancho inválido: $width" >&2; exit 1; }

target=/usr/share/omarchy/shell/plugins/menu/Menu.qml
[[ -f $target ]] || exit 0

current=$(sed -n 's/.*: Style\.space(\([0-9]\+\))), panel\.width.*/\1/p' "$target")
[[ -n $current ]] || { echo "widen-menu: no encontré el ancho en $target" >&2; exit 1; }
[[ $current != "$width" ]] || { echo "widen-menu: el menú ya está en $width"; exit 0; }

expr="s/: Style\.space($current)), panel\.width/: Style.space($width)), panel.width/"

# Durante `omarchy update` sudo ya está en caché. Fuera de una terminal no puede
# pedir contraseña, así que se recurre al agente gráfico de polkit.
if sudo -n true 2>/dev/null; then
  sudo sed -i "$expr" "$target"
elif [[ -t 0 ]]; then
  sudo sed -i "$expr" "$target"
else
  pkexec /usr/bin/sed -i "$expr" "$target"
fi

echo "widen-menu: ancho del menú $current -> $width"

# Si se pasó un ancho a mano, se guarda para que el hook lo respete después.
if [[ -n ${1-} && -f $conf ]]; then
  sed -i "s/^MENU_WIDTH=.*/MENU_WIDTH=$width/" "$conf"
  echo "widen-menu: guardado MENU_WIDTH=$width en menu-width.conf"
fi

command -v omarchy-restart-shell >/dev/null && omarchy-restart-shell || true
