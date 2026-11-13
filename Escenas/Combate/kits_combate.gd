class_name KitsCombate

# Habilidades de cada cuerpo. Las usan el jugador (según el cuerpo que tenga:
# caballero o el enemigo que poseyó) y los enemigos (las elige un bot).
#
# Cada turno abre con la habilidad 0 (el BÁSICO) de forma automática; después,
# durante la ventana de tiempo, se puede usar cualquiera que no esté en enfriamiento.
#
# Tipos de habilidad:
#   "ataque"    multiplica el daño base. mult >= 1.5 cuenta como ataque fuerte
#               (se "carga" con un destello antes, para que se vea venir).
#   "curacion"  recupera "curacion" puntos de vida.
#   "guardia"   cubre con el escudo: los golpes recibidos hacen 40% del daño
#               hasta que termine el turno siguiente del rival.
#   "evasion"   esquiva por completo el próximo golpe recibido (en el turno
#               siguiente del rival).
# Opcional en un ataque: "robo_vida" = fracción del daño hecho que el atacante
# recupera como vida (el Mordisco del zombi).

const ICONOS := "res://Sprites/Habilidades/"

const KITS := {
	"caballero": {
		"nombre": "Caballero",
		"vida": 100,
		"danio_base": 10,
		"a_distancia": false,
		"habilidades": [
			{"nombre": "Golpe Rápido", "tipo": "ataque", "mult": 1.0, "cooldown": 1.0, "embestida": 45.0,
			 "icono": "HabilidadBasico.png", "desc": "Un tajo veloz con la espada."},
			{"nombre": "Golpe Fuerte", "tipo": "ataque", "mult": 2.0, "cooldown": 6.0, "embestida": 90.0,
			 "icono": "HabilidadFuerte.png", "desc": "Carga y descarga un golpe que hace el doble de daño."},
			{"nombre": "Curación", "tipo": "curacion", "curacion": 15, "cooldown": 10.0,
			 "icono": "HabilidadCuracion.png", "desc": "Bebe una poción y recupera 15 de vida."},
		],
	},
	"duende": {
		"nombre": "Duende Guerrero",
		"vida": 100,
		"danio_base": 10,
		"a_distancia": false,
		"habilidades": [
			{"nombre": "Tajo", "tipo": "ataque", "mult": 1.0, "cooldown": 1.0, "embestida": 45.0,
			 "icono": "HabilidadTajo.png", "desc": "Un tajo rápido con la espada dentada."},
			{"nombre": "Tajo Salvaje", "tipo": "ataque", "mult": 1.8, "cooldown": 6.0, "embestida": 90.0,
			 "icono": "HabilidadTajoSalvaje.png", "desc": "Se lanza con furia: casi el doble de daño."},
			{"nombre": "Muro de Escudo", "tipo": "guardia", "cooldown": 8.0,
			 "icono": "HabilidadMuroEscudo.png", "desc": "Levanta el escudo: el próximo turno rival hace 40% del daño."},
		],
	},
	"zombi": {
		"nombre": "Zombi",
		"vida": 110,
		"danio_base": 10,
		"a_distancia": false,
		"habilidades": [
			{"nombre": "Zarpazo", "tipo": "ataque", "mult": 1.0, "cooldown": 1.0, "embestida": 40.0,
			 "icono": "HabilidadZarpazo.png", "desc": "Rasguña con sus garras podridas."},
			{"nombre": "Embestida", "tipo": "ataque", "mult": 1.8, "cooldown": 6.0, "embestida": 95.0,
			 "icono": "HabilidadEmbestida.png", "desc": "Se abalanza con todo su peso: casi el doble de daño."},
			{"nombre": "Mordisco", "tipo": "ataque", "mult": 1.2, "cooldown": 8.0, "embestida": 70.0, "robo_vida": 0.5,
			 "icono": "HabilidadMordisco.png", "desc": "Muerde y se cura con la mitad del daño que hace."},
		],
	},
	"arquero": {
		"nombre": "Duende Arquero",
		"vida": 80,
		"danio_base": 10,
		"a_distancia": true,
		"habilidades": [
			{"nombre": "Flecha", "tipo": "ataque", "mult": 0.9, "cooldown": 1.0,
			 "icono": "HabilidadFlecha.png", "desc": "Dispara una flecha desde lejos."},
			{"nombre": "Flecha Cargada", "tipo": "ataque", "mult": 2.0, "cooldown": 6.0,
			 "icono": "HabilidadFlechaCargada.png", "desc": "Tensa al máximo el arco: el doble de daño."},
			{"nombre": "Paso Atrás", "tipo": "evasion", "cooldown": 9.0,
			 "icono": "HabilidadPasoAtras.png", "desc": "Se aparta a tiempo: esquiva el próximo golpe."},
		],
	},
}

static func kit(nombre: String) -> Dictionary:
	return KITS.get(nombre, KITS["caballero"])

static func icono(habilidad: Dictionary) -> Texture2D:
	var ruta: String = ICONOS + habilidad.get("icono", "HabilidadBasico.png")
	if ResourceLoader.exists(ruta):
		return load(ruta)
	return load(ICONOS + "HabilidadBasico.png")
