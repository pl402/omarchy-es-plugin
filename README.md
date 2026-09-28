# Omarchy Spanish Plugin 🇲🇽 ✨

Este repositorio contiene los plugins personalizados de **Omarchy** (`io.github.pl402.es-clock` y `io.github.pl402.es-menu`) y la traducción completa al Español Mexicano del menú que se despliega con `Super + Space` (ubicado en `omarchy-menu.jsonc`).

## ¿Qué incluye? 📦

1. **`io.github.pl402.es-clock`**: Plugin de reloj modificado para traducir automáticamente los nombres de los días de la semana y los meses al español en la barra superior.
2. **`io.github.pl402.es-menu`**: Lanzador de aplicaciones y menú del sistema de Omarchy que carga las traducciones del usuario.
3. **`extensions/omarchy-menu.jsonc`**: Archivo de traducción de los menús del sistema de Omarchy, traduciendo opciones como Sistema, Atajos, Configuración, Emojis, Capturas, etc., al español, conservando todos los iconos y acciones nativas.

---

## Instalación y Configuración rápida 🚀

Para instalar estos plugins en tu sistema Omarchy, sigue estos sencillos pasos:

1. **Clona este repositorio** en tu carpeta de Proyectos (o donde prefieras):
   ```bash
   git clone git@github.com:pl402/omarchy-es-plugin.git ~/Proyectos/omarchy-es-plugin
   cd ~/Proyectos/omarchy-es-plugin
   ```

2. **Dale permisos de ejecución al script instalador**:
   ```bash
   chmod +x install.sh
   ```

3. **Ejecuta el script de instalación**:
   ```bash
   ./install.sh
   ```

El script de instalación se encargará de:
* Respaldar de manera segura cualquier versión anterior que no sea un enlace simbólico.
* Crear los enlaces simbólicos (`symlinks`) adecuados apuntando a tu repositorio local en:
  * `~/.config/omarchy/plugins/io.github.pl402.es-clock`
  * `~/.config/omarchy/plugins/io.github.pl402.es-menu`
  * `~/.config/omarchy/extensions/omarchy-menu.jsonc`
* Reiniciar automáticamente el shell de Omarchy (`omarchy restart shell`) para aplicar las traducciones de inmediato.

---

## Activar en la barra de Omarchy 🛠️

Si es la primera vez que los usas, asegúrate de que tu archivo `~/.config/omarchy/shell.json` tenga habilitados los plugins `io.github.pl402.es-clock` y `io.github.pl402.es-menu`. Debería verse similar a esto:

```json
{
  "bar": {
    "layout": {
      "center": [
        {
          "id": "io.github.pl402.es-clock",
          "format": "ddd d MMM HH:mm",
          "formatAlt": "d MMMM 'W'ww yyyy"
        }
      ],
      "left": [
        {
          "id": "io.github.pl402.es-menu"
        }
      ]
    }
  }
}
```

---

## Contribuir o Personalizar 🎨

Gracias a los enlaces simbólicos creados por `install.sh`, cualquier modificación que realices dentro de este repositorio local se reflejará instantáneamente en tu barra de Omarchy y menús cuando guardes los archivos. 

Si deseas subir nuevas mejoras, solo haz:
```bash
git add .
git commit -m "feat: mi nueva mejora"
git push origin main
```
