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
# Uso: widen-menu.sh [--width N] [--config RUTA]
#
# Sin --width toma el valor de menu-width.conf. Con --width lo aplica y lo
# guarda ahí, para que la próxima actualización respete el mismo ancho.
#
# El ancho NO se lee de $1: omarchy-hook invoca cada script como
# `bash "$hook" "$@"` y a otros eventos les pasa datos posicionales, como el
# nombre del tema. Una bandera explícita evita confundir un argumento del
# evento con un ancho.
set -euo pipefail

target=/usr/share/omarchy/shell/plugins/menu/Menu.qml
fallback_width=300

# El hook se instala como copia, siguiendo lo que documenta Omarchy en
# hooks.md y hace `omarchy hook install`. Como la copia ya no está dentro del
# repositorio, install.sh sustituye este marcador por la ruta real para que el
# ancho siga viviendo en un solo lugar: menu-width.conf del repositorio.
repo="__REPO_DIR__"
# El marcador se parte en dos para que el sed de install.sh no lo sustituya
# también aquí; si lo hiciera, la comparación siempre sería verdadera y la
# ruta inyectada se descartaría.
placeholder='__REPO''_DIR__'
# Sin sustituir (al correrlo desde el repositorio) se deduce de la propia ruta.
if [[ $repo == "$placeholder" ]]; then
  repo=$(cd "$(dirname "$(readlink -f "$0")")/../.." && pwd)
fi
conf="$repo/menu-width.conf"

width=""
explicit=false
while (( $# )); do
  case "$1" in
    --width) width="${2-}"; explicit=true; shift 2 ;;
    --width=*) width="${1#*=}"; explicit=true; shift ;;
    --config) conf="${2-}"; shift 2 ;;
    --config=*) conf="${1#*=}"; shift ;;
    -h|--help) sed -n '2,18p' "$0"; exit 0 ;;
    # Los argumentos del evento se ignoran a propósito.
    *) shift ;;
  esac
done

if [[ -z $width && -n $conf && -f $conf ]]; then
  # shellcheck source=/dev/null
  source "$conf"
  width="${MENU_WIDTH-}"
fi
width="${width:-$fallback_width}"

[[ $width =~ ^[0-9]+$ ]] || { echo "widen-menu: ancho inválido: $width" >&2; exit 1; }

[[ -f $target ]] || exit 0

current=$(sed -n 's/.*: Style\.space(\([0-9]\+\))), panel\.width.*/\1/p' "$target")
[[ -n $current ]] || { echo "widen-menu: no encontré el ancho en $target" >&2; exit 1; }

if [[ $current == "$width" ]]; then
  echo "widen-menu: el menú ya está en $width"
else
  expr="s/: Style\.space($current)), panel\.width/: Style.space($width)), panel.width/"

  # Durante `omarchy update` sudo ya está en caché. Fuera de una terminal no
  # puede pedir contraseña, así que se recurre al agente gráfico de polkit.
  if sudo -n true 2>/dev/null; then
    sudo sed -i "$expr" "$target"
  elif [[ -t 0 ]]; then
    sudo sed -i "$expr" "$target"
  else
    pkexec /usr/bin/sed -i "$expr" "$target"
  fi

  echo "widen-menu: ancho del menú $current -> $width"
  command -v omarchy-restart-shell >/dev/null && omarchy-restart-shell || true
fi

# Un ancho dado a mano se guarda para que el hook lo respete en la siguiente
# actualización.
if $explicit && [[ -n $conf && -f $conf ]]; then
  sed -i "s/^MENU_WIDTH=.*/MENU_WIDTH=$width/" "$conf"
  echo "widen-menu: guardado MENU_WIDTH=$width en $conf"
fi
