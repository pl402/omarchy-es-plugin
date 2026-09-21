#!/bin/bash

# --- CONFIGURACIÓN DE COLORES ---
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${YELLOW}🚀 Iniciando instalación de Omarchy Spanish Plugin (io.github.pl402.es-clock y io.github.pl402.es-menu)...${NC}"

# Directorios origen (dentro del repositorio)
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLOCK_SRC="$REPO_DIR/io.github.pl402.es-clock"
MENU_SRC="$REPO_DIR/io.github.pl402.es-menu"
EXT_SRC="$REPO_DIR/extensions/omarchy-menu.jsonc"
HOOK_SRC="$REPO_DIR/hooks/post-update.d/widen-menu.sh"

# Directorios destino en la configuración del usuario
OMARCHY_CONFIG_DIR="$HOME/.config/omarchy"
CLOCK_DEST="$OMARCHY_CONFIG_DIR/plugins/io.github.pl402.es-clock"
MENU_DEST="$OMARCHY_CONFIG_DIR/plugins/io.github.pl402.es-menu"
EXT_DEST="$OMARCHY_CONFIG_DIR/extensions/omarchy-menu.jsonc"
HOOK_DEST="$OMARCHY_CONFIG_DIR/hooks/post-update.d/widen-menu.sh"

# Asegurar que existan las carpetas destino en .config
mkdir -p "$OMARCHY_CONFIG_DIR/plugins"
mkdir -p "$OMARCHY_CONFIG_DIR/extensions"
mkdir -p "$OMARCHY_CONFIG_DIR/hooks/post-update.d"

# Limpieza de enlaces heredados (versiones anteriores)
for legacy in "$OMARCHY_CONFIG_DIR/plugins/elias.clock" "$OMARCHY_CONFIG_DIR/plugins/elias.menu"; do
    if [ -L "$legacy" ]; then
        echo -e "🧹 Limpiando enlace simbólico anterior: ${YELLOW}$(basename "$legacy")${NC}"
        rm "$legacy"
    fi
done

# Función para enlazar/copiar de forma segura con respaldo
instalar_componente() {
    local src="$1"
    local dest="$2"
    local nombre="$3"

    echo -e "\n📦 Instalando: ${YELLOW}$nombre${NC}"

    if [ -e "$dest" ] || [ -L "$dest" ]; then
        if [ -L "$dest" ]; then
            echo "   -> Removiendo enlace simbólico existente..."
            rm "$dest"
        else
            local backup="${dest}_backup_$(date +%Y%m%d_%H%M%S)"
            echo -e "   -> ${YELLOW}¡Advertencia!${NC} Ya existe un archivo/directorio real en $dest."
            echo "   -> Creando respaldo en: $backup"
            mv "$dest" "$backup"
        fi
    fi

    echo "   -> Creando enlace simbólico..."
    ln -s "$src" "$dest"
    echo -e "   -> ${GREEN}✅ $nombre enlazado correctamente.${NC}"
}

# Ejecutar instalaciones
instalar_componente "$CLOCK_SRC" "$CLOCK_DEST" "Plugin de Reloj (io.github.pl402.es-clock)"
instalar_componente "$MENU_SRC" "$MENU_DEST" "Plugin de Menú de Aplicaciones (io.github.pl402.es-menu)"
instalar_componente "$EXT_SRC" "$EXT_DEST" "Traducción de Menú (omarchy-menu.jsonc)"
instalar_componente "$HOOK_SRC" "$HOOK_DEST" "Hook de ancho del menú (widen-menu.sh)"

# Aplicar el ancho del menú de inmediato. Pide autenticación porque parchea
# /usr/share/omarchy, que es donde vive el menú real de Omarchy.
echo -e "\n📐 Aplicando el ancho del menú..."
"$HOOK_SRC" || echo -e "${YELLOW}⚠️  No se pudo aplicar el ancho del menú. Corre $HOOK_SRC a mano.${NC}"

# Reiniciar omarchy-shell para aplicar cambios si el comando existe
echo -e "\n🔄 Actualizando el shell de Omarchy..."
if command -v omarchy &> /dev/null; then
    echo "   -> Reiniciando omarchy-shell..."
    omarchy restart shell
    echo -e "${GREEN}✅ ¡Shell de Omarchy reiniciado con éxito!${NC}"
else
    echo -e "${YELLOW}⚠️  No se encontró el comando 'omarchy'. Reinicia el shell de forma manual para aplicar cambios.${NC}"
fi

echo -e "\n${GREEN}🎉 ¡Instalación completada con éxito!${NC}"
echo -e "Disfruta de la fecha y menús de Omarchy en Español Mexicano. 🇲🇽 ✨"
