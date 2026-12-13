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
# Opcional en un ataque: "aplica" = efecto de estado que deja en el que recibe el golpe,
# {"estado": "veneno"/"quemadura"/"sangrado"/"aturdido", "turnos": N, "prob": 0..1} (ver estados_combate.gd);
# "robo_vida" = fracción del daño hecho que el atacante
# recupera como vida (el Mordisco del zombi); "anim" = animación propia en vez de
# "Ataque" (si la hoja la tiene), p. ej. "Ataque Fuerte".
#
# Opcional en un kit: "impacto" = frame de la animación de ataque en que pega el
# golpe (por defecto 4); "proyectil" = qué dispara si es a distancia (ver PROYECTILES).

const ICONOS := "res://Sprites/Habilidades/"

# Proyectil de cada kit a distancia: escena del plataformero y sprites del combate.
const PROYECTILES := {
	"flecha":   ["res://Escenas/Plataformero/Proyectiles/flecha.tscn", "res://Escenas/Combate/flecha_combate_frames.tres"],
	"telarana": ["res://Escenas/Plataformero/Proyectiles/telarana.tscn", "res://Escenas/Combate/telarana_combate_frames.tres"],
}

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
	# ---------------------------------------------------------- catacumbas
	"zombi": {
		"nombre": "Zombi",
		"vida": 110,
		"danio_base": 10,
		"a_distancia": false,
		"impacto": 3,
		"habilidades": [
			{"nombre": "Zarpazo", "tipo": "ataque", "mult": 1.0, "cooldown": 1.0, "embestida": 40.0,
			 "icono": "HabilidadZarpazo.png", "desc": "Rasguña con sus garras podridas."},
			{"nombre": "Embestida", "tipo": "ataque", "mult": 1.8, "cooldown": 6.0, "embestida": 95.0,
			 "icono": "HabilidadEmbestida.png", "desc": "Se abalanza con todo su peso: casi el doble de daño."},
			{"nombre": "Mordisco", "tipo": "ataque", "mult": 1.2, "cooldown": 8.0, "embestida": 70.0, "robo_vida": 0.5,
			 "anim": "Ataque Fuerte", "icono": "HabilidadMordisco.png", "desc": "Muerde y se cura con la mitad del daño que hace."},
		],
	},
	"esqueleto": {
		"nombre": "Esqueleto",
		"vida": 90,
		"danio_base": 11,
		"a_distancia": false,
		"impacto": 3,
		"habilidades": [
			{"nombre": "Doble Tajo", "tipo": "ataque", "mult": 1.0, "cooldown": 1.0, "embestida": 50.0,
			 "icono": "HabilidadDobleTajo.png", "desc": "Dos cortes rápidos con sus espadas curvas."},
			{"nombre": "Danza de Huesos", "tipo": "ataque", "mult": 1.9, "cooldown": 6.0, "embestida": 100.0,
			 "aplica": {"estado": "sangrado", "turnos": 3, "prob": 0.6},
			 "icono": "HabilidadDanzaHuesos.png", "desc": "Gira con las dos espadas: casi el doble de daño y puede dejar sangrando."},
			{"nombre": "Espadas Cruzadas", "tipo": "guardia", "cooldown": 8.0,
			 "icono": "HabilidadEspadasCruzadas.png", "desc": "Cruza las espadas: el próximo turno rival hace 40% del daño."},
		],
	},
	"guerrero": {
		"nombre": "Guerrero Esqueleto",
		"vida": 130,
		"danio_base": 9,
		"a_distancia": false,
		"impacto": 3,
		"habilidades": [
			{"nombre": "Estocada", "tipo": "ataque", "mult": 1.0, "cooldown": 1.0, "embestida": 45.0,
			 "icono": "HabilidadEstocada.png", "desc": "Asoma la espada por detrás del escudo y pincha."},
			{"nombre": "Escudazo", "tipo": "ataque", "mult": 1.7, "cooldown": 6.0, "embestida": 90.0,
			 "anim": "Ataque Fuerte", "aplica": {"estado": "aturdido", "turnos": 1, "prob": 0.35},
			 "icono": "HabilidadEscudazo.png", "desc": "Embiste con el escudo: casi el doble de daño y a veces aturde."},
			{"nombre": "Muro de Hierro", "tipo": "guardia", "cooldown": 7.0,
			 "icono": "HabilidadMuroHierro.png", "desc": "Se cubre tras el escudo: el próximo turno rival hace 40% del daño."},
		],
	},
	"arana": {
		"nombre": "Araña de la Cripta",
		"vida": 85,
		"danio_base": 10,
		"a_distancia": true,
		"proyectil": "telarana",
		"impacto": 3,
		"habilidades": [
			{"nombre": "Telaraña", "tipo": "ataque", "mult": 0.9, "cooldown": 1.0,
			 "icono": "HabilidadTelarana.png", "desc": "Escupe una bola de telaraña pegajosa."},
			{"nombre": "Red Venenosa", "tipo": "ataque", "mult": 1.5, "cooldown": 6.0, "robo_vida": 0.3,
			 "aplica": {"estado": "veneno", "turnos": 3},
			 "icono": "HabilidadRedVenenosa.png", "desc": "Una red cargada de veneno: envenena 3 turnos y se cura un poco."},
			{"nombre": "Trepar", "tipo": "evasion", "cooldown": 9.0,
			 "icono": "HabilidadTrepar.png", "desc": "Trepa por la pared: esquiva el próximo golpe."},
		],
	},
	# ------------------------------------------------------------ pantano
	"arquero": {
		"nombre": "Duende Arquero",
		"vida": 80,
		"danio_base": 10,
		"a_distancia": true,
		"proyectil": "flecha",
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

# [escena del plataformero, SpriteFrames del combate] del proyectil de un kit.
static func proyectil(kit_o_nombre) -> Array:
	var k: Dictionary = kit_o_nombre if kit_o_nombre is Dictionary else kit(kit_o_nombre)
	var rutas: Array = PROYECTILES.get(k.get("proyectil", "flecha"), PROYECTILES["flecha"])
	return [load(rutas[0]), load(rutas[1])]

static func icono(habilidad: Dictionary) -> Texture2D:
	var ruta: String = ICONOS + habilidad.get("icono", "HabilidadBasico.png")
	if ResourceLoader.exists(ruta):
		return load(ruta)
	return load(ICONOS + "HabilidadBasico.png")
