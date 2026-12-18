# Presentación de Re:Hero

- `ReHero_Presentacion.pptx`: la presentación final (8 diapositivas, estilo del juego).
- `Resumen_Tomas_Lucero.md`: resumen del proyecto y de la parte de Tomás Lucero.
- `Prompts_Arte_y_Sonido.md`: prompts para que Sofía y Fabrizio pidan su resumen a una IA adjuntando el repo.

## Regenerarla (por ejemplo, si cambian las pantallas o las pruebas)
1. `GODOT=<ruta al Godot de consola> bash Herramientas/presentacion/datos.sh` → actualiza `datos.json`.
2. En esta carpeta: `npm install` (instala pptxgenjs).
3. `SKILL_DIR=<carpeta del skill pptx de Claude> NODE_PATH=./node_modules node build.js ReHero_Presentacion.pptx`
   (usa `scripts/apply_theme.js` del skill para escribir los colores del tema).
4. Vista previa sin PowerPoint: `pip install python-pptx` y `python preview.py ReHero_Presentacion.pptx prev`
   (genera `prev-N.png`; no commitearlos).

Las imágenes de `img/` son capturas del juego, sprites agrandados y las ilustraciones de la introducción.
