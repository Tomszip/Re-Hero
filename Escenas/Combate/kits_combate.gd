class_name KitsCombate

# Habilidades de cada cuerpo. Las usan el jugador (según el cuerpo que tenga:
# caballero o el enemigo que poseyó) y los enemigos (las elige un bot).
#
# La habilidad 0 de cada kit es el ATAQUE BÁSICO: un golpe simple x1 que cierra cada
# turno (sale solo, no tiene botón ni ícono). Las 1, 2 y 3 son las habilidades del
# cuerpo, con su enfriamiento: se usan durante la ventana del turno.
#
# Tipos de habilidad:
#   "ataque"    multiplica el daño base. mult >= 1.5 cuenta como ataque fuerte
#               (se "carga" con un destello antes, para que se vea venir).
#               mult 0 = no hace daño (sirve para aturdir: la Embestida del zombi).
#   "curacion"  recupera "curacion" puntos de vida.
#   "guardia"   cubre con el escudo: los golpes recibidos hacen 40% del daño
#               hasta que termine el turno siguiente del rival.
#   "evasion"   esquiva por completo el próximo golpe recibido.
#   "mejora"    no ataca: solo se pone los estados de "pone".
# Opcionales en una habilidad:
#   "golpes"      cuántas veces pega (Golpe Ráfaga, Espadas Cruzadas). Cada golpe hace "mult".
#   "aturde"      turnos que el rival queda aturdido (pierde su turno y seguís vos).
#   "veneno" / "sangrado" / "quemadura" / "debilidad" / "vulnerable"
#                 turnos de ese estado que deja en el que recibe el golpe;
#                 "prob" = probabilidad de que entre (1.0 si no está).
#   "pone"        {estado: turnos} que se pone el que la usa (frenesi, contraataque,
#                 protegido, muro, sentido). Ver los estados en combate.gd.
#   "robo_vida"   fracción del daño hecho que el atacante recupera.
#   "cura_pct"    fracción de su vida máxima que se cura al pegar (Mordisco).
#   "doble_envenenado"  true: si el rival está envenenado pega el doble (Colmillos).
#   "a_distancia" pisa el del kit (Colmillos muerde de cerca aunque la araña escupe).
#   "anim"        animación propia en vez de "Ataque"; "impacto" = frame en que pega.
#
# Opcional en un kit: "impacto" = frame de la animación de ataque en que pega el
# golpe (por defecto 4); "proyectil" = qué dispara si es a distancia (ver PROYECTILES);
# "inmune" = estados que no le hacen nada; "coraza" = reducción de daño fija (guerrero);
# "armadura_da_vida" = la armadura le da vida en vez de reducir daño (zombi);
# "pasiva" = texto de su pasiva (se ve al poseerlo); "lema" = quién es (cartel de posesión);
# "esquirlas" = cuántas da al vencerlo;
# "jefe" = script con la lógica propia del jefe (ver jefe_combate.gd);
# "poseible" = false si no se puede poseer al vencerlo (los jefes).
const ICONOS := "res://Sprites/Habilidades/"

# Proyectil de cada kit a distancia: escena del plataformero y sprites del combate.
const PROYECTILES := {
	"flecha":   ["res://Escenas/Plataformero/Proyectiles/flecha.tscn", "res://Escenas/Combate/Arquero/flecha_combate_frames.tres"],
	"telarana": ["res://Escenas/Plataformero/Proyectiles/telarana.tscn", "res://Escenas/Combate/Arana/telarana_combate_frames.tres"],
}

const KITS := {
	"caballero": {
		"nombre": "Caballero",
		"lema": "Puro e infalible, sigue la senda de la luz y el camino del equilibrio.",
		"vida": 100,
		"danio_base": 10,
		"a_distancia": false,
		"habilidades": [
			{"nombre": "Ataque básico", "tipo": "ataque", "mult": 1.0, "cooldown": 1.0, "embestida": 45.0},
			{"nombre": "Golpe Ráfaga", "tipo": "ataque", "mult": 1.0, "golpes": 2, "cooldown": 6.0, "embestida": 60.0,
			 "icono": "HabilidadDobleTajo.png", "desc": "Dos tajos rápidos seguidos, cada uno con el daño de un básico."},
			{"nombre": "Barrido de Escudo", "tipo": "ataque", "mult": 0.8, "cooldown": 16.0, "embestida": 80.0, "aturde": 1,
			 "pone": {"protegido": 3},
			 "icono": "HabilidadMuroEscudo.png", "desc": "Barre con el escudo: aturde 1 turno y quedás Protegido 2 turnos rivales."},
			{"nombre": "Curación", "tipo": "curacion", "curacion": 20, "cooldown": 18.0,
			 "icono": "HabilidadCuracion.png", "desc": "Bebe una poción y recupera 20 de vida."},
		],
	},
	"duende": {
		"nombre": "Duende Guerrero",
		"lema": "Pequeño y bravo, se cubre tras su escudo y espera el momento de cortar.",
		"esquirlas": 12,               # esquirlas que da al vencerlo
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
	# Zombi: tanque de vida con daño por turno. Pasiva: la armadura le da vida
	# en vez de reducir el daño (ver EstadoJuego.bonus_vida_cuerpo).
	"zombi": {
		"nombre": "Zombi",
		"lema": "Un ser semi inmortal que vive de la carne de sus presas. Implacable, imparable.",
		"esquirlas": 15,               # esquirlas que da al vencerlo
		"vida": 110,
		"danio_base": 10,
		"a_distancia": false,
		"impacto": 3,
		"armadura_da_vida": true,
		"pasiva": "Carne podrida: la armadura no le reduce el daño, le da vida.",
		"habilidades": [
			{"nombre": "Ataque básico", "tipo": "ataque", "mult": 1.0, "cooldown": 1.0, "embestida": 40.0},
			{"nombre": "Zarpazo", "tipo": "ataque", "mult": 0.6, "cooldown": 5.0, "embestida": 45.0,
			 "veneno": 2, "sangrado": 2,
			 "icono": "HabilidadZarpazo.png", "desc": "Rasguña con garras podridas: poco daño, pero envenena y hace sangrar 2 turnos."},
			{"nombre": "Embestida", "tipo": "ataque", "mult": 0.0, "cooldown": 16.0, "embestida": 95.0, "aturde": 1,
			 "icono": "HabilidadEmbestida.png", "desc": "Se abalanza con todo su peso: no hace daño, pero aturde 1 turno."},
			{"nombre": "Mordisco", "tipo": "ataque", "mult": 0.8, "cooldown": 8.0, "embestida": 70.0, "cura_pct": 0.15,
			 "anim": "Ataque Fuerte", "icono": "HabilidadMordisco.png", "desc": "Muerde y recupera el 15% de su vida máxima."},
		],
	},
	# Esqueleto: potenciar el ataque y devolver los golpes.
	"esqueleto": {
		"nombre": "Esqueleto",
		"lema": "Rápido duelista de dos espadas: se basa en contraataques y golpes en combo.",
		"esquirlas": 18,               # esquirlas que da al vencerlo
		"vida": 90,
		"danio_base": 11,
		"inmune": ["veneno", "sangrado"],
		"pasiva": "Sin carne: inmune al veneno y al sangrado.",
		"a_distancia": false,
		"impacto": 3,
		"habilidades": [
			{"nombre": "Ataque básico", "tipo": "ataque", "mult": 1.0, "cooldown": 1.0, "embestida": 45.0},
			{"nombre": "Doble Tajo", "tipo": "ataque", "mult": 1.0, "cooldown": 4.0, "embestida": 50.0,
			 "icono": "HabilidadDobleTajo.png", "desc": "Dos cortes rápidos con sus espadas curvas."},
			{"nombre": "Danza de Huesos", "tipo": "mejora", "pone": {"frenesi": 2}, "cooldown": 8.0,
			 "icono": "HabilidadDanzaHuesos.png", "desc": "Entra en Frenesí: +40% de daño este turno y el siguiente."},
			{"nombre": "Espadas Cruzadas", "tipo": "ataque", "mult": 0.8, "golpes": 2, "cooldown": 14.0, "embestida": 70.0,
			 "pone": {"contraataque": 2},
			 "icono": "HabilidadEspadasCruzadas.png", "desc": "Dos golpes fuertes y queda en Contraataque: el turno rival, cada ataque que recibe lo para y lo devuelve con un básico."},
		],
	},
	# Guerrero esqueleto: tanque de resistencias.
	"guerrero": {
		"nombre": "Guerrero Esqueleto",
		"lema": "Una muralla de hueso, dura como la piedra: desestabiliza con sus estocadas y arremete con su escudo.",
		"esquirlas": 25,               # esquirlas que da al vencerlo
		"vida": 130,
		"danio_base": 9,
		"inmune": ["veneno", "sangrado", "aturdido"],
		"coraza": 0.2,
		"pasiva": "Coraza: inmune al veneno, al sangrado y al aturdimiento, y recibe 20% menos de daño.",
		"a_distancia": false,
		"impacto": 3,
		"habilidades": [
			{"nombre": "Ataque básico", "tipo": "ataque", "mult": 1.0, "cooldown": 1.0, "embestida": 45.0},
			{"nombre": "Estocada", "tipo": "ataque", "mult": 1.2, "cooldown": 6.0, "embestida": 55.0,
			 "debilidad": 2,
			 "icono": "HabilidadEstocada.png", "desc": "Asoma la espada por detrás del escudo y pincha: el rival queda Débil 2 turnos (pega 30% menos)."},
			{"nombre": "Escudazo", "tipo": "ataque", "mult": 0.8, "cooldown": 16.0, "embestida": 90.0, "aturde": 1,
			 "anim": "Ataque Fuerte", "icono": "HabilidadEscudazo.png", "desc": "Embiste con el escudo: poco daño, pero aturde 1 turno."},
			{"nombre": "Muro de Hierro", "tipo": "mejora", "pone": {"muro": 2}, "cooldown": 14.0,
			 "icono": "HabilidadMuroHierro.png", "desc": "Se cubre tras el escudo: los golpes del turno rival hacen 40% del daño (se suma a su Coraza y su armadura)."},
		],
	},
	# Araña: cañón de cristal. Combo: Telaraña Venenosa y después Colmillos.
	"arana": {
		"nombre": "Araña de la Cripta",
		"lema": "Una cazadora rápida y letal: sus presas quedan vulnerables en su telaraña, listas para comer.",
		"esquirlas": 20,               # esquirlas que da al vencerlo
		"vida": 85,
		"danio_base": 10,
		"a_distancia": true,
		"proyectil": "telarana",
		"impacto": 3,
		"habilidades": [
			{"nombre": "Ataque básico", "tipo": "ataque", "mult": 1.0, "cooldown": 1.0},
			{"nombre": "Telaraña Venenosa", "tipo": "ataque", "mult": 0.2, "cooldown": 6.0,
			 "veneno": 5, "vulnerable": 2,
			 "icono": "HabilidadRedVenenosa.png", "desc": "Casi no hace daño, pero envenena 5 turnos y deja Vulnerable 2 turnos (recibe 30% más)."},
			{"nombre": "Colmillos", "tipo": "ataque", "mult": 0.8, "cooldown": 6.0, "a_distancia": false, "embestida": 90.0,
			 "doble_envenenado": true,
			 "icono": "HabilidadColmillos.png", "desc": "Muerde de cerca. Si el rival está envenenado, hace el doble de daño."},
			{"nombre": "Sentido Arácnido", "tipo": "mejora", "pone": {"sentido": 2}, "cooldown": 9.0,
			 "icono": "HabilidadSentidoAracnido.png", "desc": "+60% de chance de Inspiración por 2 turnos: críticos y defensas perfectas a cada rato (si las sabés aprovechar)."},
		],
	},
	# ------------------------------------------------------------ pantano
	"arquero": {
		"nombre": "Duende Arquero",
		"lema": "Ojo certero y pies ligeros: castiga de lejos y se aparta antes de que lo alcancen.",
		"esquirlas": 12,               # esquirlas que da al vencerlo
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
	# ------------------------------------------------------------ jefes
	# Malakor, el Lord Esqueleto (Necrópolis). Su lógica (escudo, furia, muro de
	# huesos y el evento de control) está en Malakor/jefe_malakor.gd. La habilidad 1 es
	# el Golpe de escudo que lanza cuando su FURIA llega a 0; la 2 es el hechizo del
	# evento de control. El bot común no las elige: las usa el script del jefe.
	"malakor": {
		"nombre": "Malakor",
		"esquirlas": 150,               # esquirlas que da al vencerlo
		"vida": 800,
		"danio_base": 18,
		"a_distancia": false,
		"impacto": 3,
		"inmune": ["veneno", "sangrado"],
		"jefe": "res://Escenas/Combate/Malakor/jefe_malakor.gd",
		"poseible": false,
		# Tamaño en el combate (1 = el de la hoja). Subilo o bajalo acá para agrandarlo.
		"escala_combate": 1.6,
		# Música propia del combate (vuelve la del mapa al terminar).
		"musica": "res://Audio/MalakorBM.mp3",
		"volumen_musica_db": -6.0,          # más baja que las demás (0 = normal)
		# Fondo propio del combate (por defecto FondoCombate.png).
		"fondo": "res://Sprites/Combate/MalakorBG.png",
		"subir_personajes": 16.0,           # px: en su fondo el puente queda más arriba
		"habilidades": [
			{"nombre": "Tajo Real", "tipo": "ataque", "mult": 1.0, "cooldown": 1.0, "embestida": 50.0,
			 "icono": "HabilidadTajo.png", "desc": "Un tajo horizontal con la espada del rey."},
			{"nombre": "Golpe de Escudo", "tipo": "ataque", "mult": 2.4, "cooldown": 999.0, "embestida": 70.0, "aturde": 1,
			 "anim": "Ataque 2", "impacto": 4, "icono": "HabilidadFuerte.png",
			 "desc": "Cuando su furia llega a 0: un golpe enorme que hace erupcionar el suelo y aturde."},
			{"nombre": "Orden de Muerte", "tipo": "hechizo", "cooldown": 999.0,
			 "icono": "HabilidadFuerte.png", "desc": "Intenta controlar el cuerpo muerto que poseés."},
		],
	},

	# Señor de las Tinieblas (jefe final). Toma las formas de los cuerpos que poseíste: su
	# vida, daño, habilidades y pasivas las arma Tinieblas/jefe_tinieblas.gd con los kits de
	# arriba. Las habilidades de acá son solo las del arranque (forma de caballero).
	"tinieblas": {
		"nombre": "Señor de las Tinieblas",
		"musica": "res://Audio/TinieblasBM.mp3",
		"vida": 900,
		"danio_base": 15,
		"a_distancia": false,
		"jefe": "res://Escenas/Combate/Tinieblas/jefe_tinieblas.gd",
		"poseible": false,
		# Fondo: oscuridad morada (el color de fondo del proyecto), sin sala: pelean en el vacío.
		"fondo": "res://Sprites/Combate/TinieblasBG.png",
		"habilidades": [
			{"nombre": "Ataque básico", "tipo": "ataque", "mult": 1.0, "cooldown": 1.0, "embestida": 45.0},
		],
	},
}

static func kit(nombre: String) -> Dictionary:
	return KITS.get(nombre, KITS["caballero"])

# Cuánto cambia un cuerpo respecto del caballero en un campo numérico del kit
# ("vida" o "danio_base"). El guerrero tiene 130 de vida → +30; la araña 85 → -15.
# Así las mejoras de la lámpara y el herrero se suman encima del cuerpo poseído.
static func diferencia_con_caballero(nombre: String, campo: String) -> int:
	return int(kit(nombre)[campo]) - int(KITS["caballero"][campo])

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
