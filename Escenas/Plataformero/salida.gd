extends Area2D

@export_group("Configuración de Cámara")
@export var nombre_pantalla_destino: String = "pantalla" 

# Ya no avisa sola: Main (main.gd) revisa cada cuadro qué Salidas de la sala actual
# pisa el jugador y cambia de sala cuando termina de atravesar una.
