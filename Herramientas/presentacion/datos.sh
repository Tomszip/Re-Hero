#!/bin/bash
# Cuenta los datos de la diapositiva "La Necrópolis en números" desde el repo y los deja en datos.json.
# Uso: GODOT=/ruta/a/Godot_v4.7.1-stable_win64_console.exe bash Herramientas/presentacion/datos.sh
P="$(cd "$(dirname "$0")" && pwd)"; R="$(cd "$P/../.." && pwd)"
: "${GODOT:?Definí GODOT con la ruta al ejecutable de consola de Godot 4.7.1}"
cd "$R"
pant=$(ls Escenas/Pantallas/pantalla_*.tscn | wc -l)
lin=$(python -I -c "
import subprocess,io
fs=subprocess.run(['git','ls-files','*.gd'],capture_output=True,text=True).stdout.splitlines()
print(sum(len(io.open(f,encoding='utf-8',errors='ignore').read().splitlines()) for f in fs))")
pru=$(timeout 300 "$GODOT" --headless --path . -s res://Pruebas/correr_pruebas.gd 2>&1 | grep -oE "[0-9]+ casos" | tail -1 | grep -oE "[0-9]+")
echo "{\"pantallas\": $pant, \"lineas\": $lin, \"pruebas\": ${pru:-0}}" | tee "$P/datos.json"
