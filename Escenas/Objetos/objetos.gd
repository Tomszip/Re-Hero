extends RefCounted

# Catálogo de consumibles (pociones y pergaminos).
# Las cantidades que tiene el jugador viven en EstadoJuego.inventario (no se
# pierden al morir ni al cambiar de cuerpo: son "del espíritu", como dice el GDD).
#
# En combate (lo programa Tomás): ranuras fijas, en este orden.
#   Pociones   -> POCIONES[0..2]   (Shift + 1/2/3 o las teclas que elija)
#   Pergaminos -> PERGAMINOS[0..2]
# Cada objeto se puede usar hasta 3 veces por combate (USOS_POR_COMBATE).
# Para usarlo: EstadoJuego.usar_objeto(id) gasta uno y devuelve su "efecto":
#   "cura": int                 vida que recupera
#   "limpia": [estados]         estados que saca (la poción de vida: veneno y sangrado)
#   "estado_propio": String, "turnos": int   estado que te ponés (tónico, furia; ver combate.gd)
#   "danio": int                daño al enemigo
#   "estado": String, "turnos": int   efecto de estado que aplica al enemigo
#   "reduccion_danio": float, "turnos": int   el jugador recibe menos daño
const USOS_POR_COMBATE := 3
# Enfriamiento en combate (segundos) de cada objeto por separado: usar uno no
# frena a los demás. Si un objeto no lo trae, usa ENFRIAMIENTO_BASE.
const ENFRIAMIENTO_BASE := 12.0
const MAXIMO_POR_OBJETO := 9

const POCIONES := ["pocion_vida", "tonico_poder", "pocion_furia"]
const PERGAMINOS := ["pergamino_fuego", "pergamino_trueno", "pergamino_proteccion"]
# Objetos que ya no existen en partidas viejas -> el que los reemplazó.
const REEMPLAZOS := {"pocion_vida_mayor": "tonico_poder", "antidoto": "pocion_furia"}

const DATOS := {
	"pocion_vida": {
		"nombre": "Poción de vida", "tipo": "pocion", "precio": 25,
		"desc": "Recupera 20 de vida y cura el veneno y el sangrado. Se puede beber fuera de combate.",
		"efecto": {"cura": 20, "limpia": ["veneno", "sangrado"]}, "enfriamiento": 10.0, "color": Color("d0383a"),
	},
	"tonico_poder": {
		"nombre": "Tónico de poder", "tipo": "pocion", "precio": 45,
		"desc": "Tus habilidades se recargan un 25% más rápido durante 3 turnos. Solo en combate.",
		"efecto": {"estado_propio": "tonico", "turnos": 3}, "enfriamiento": 24.0, "color": Color("3a9ad0"),
	},
	"pocion_furia": {
		"nombre": "Poción de furia", "tipo": "pocion", "precio": 40,
		"desc": "Hacés 30% más de daño durante 3 turnos. Solo en combate.",
		"efecto": {"estado_propio": "furia", "turnos": 3}, "enfriamiento": 18.0, "color": Color("e0702a"),
	},
	"pergamino_fuego": {
		"nombre": "Pergamino de fuego", "tipo": "pergamino", "precio": 50,
		"desc": "20 de daño y lo quema 3 turnos: sus curaciones rinden la mitad y no le sirve ninguna defensa (armadura, escudo, protección).",
		"efecto": {"danio": 20, "estado": "quemadura", "turnos": 3}, "enfriamiento": 14.0, "color": Color("e8702a"),
	},
	"pergamino_trueno": {
		"nombre": "Pergamino de trueno", "tipo": "pergamino", "precio": 60,
		"desc": "15 de daño y aturde al enemigo: pierde su próximo turno.",
		"efecto": {"danio": 15, "estado": "aturdido", "turnos": 1}, "enfriamiento": 20.0, "color": Color("e8d23a"),
	},
	"pergamino_proteccion": {
		"nombre": "Pergamino de protección", "tipo": "pergamino", "precio": 40,
		"desc": "Los golpes del próximo turno rival te hacen la mitad de daño.",
		"efecto": {"reduccion_danio": 0.5, "turnos": 1}, "enfriamiento": 12.0, "color": Color("7fb4e0"),
	},
}

static func todos() -> Array:
	return POCIONES + PERGAMINOS

static func dato(id: String) -> Dictionary:
	return DATOS.get(id, {})

static func enfriamiento(id: String) -> float:
	return dato(id).get("enfriamiento", ENFRIAMIENTO_BASE)

# Ícono del objeto: usa Sprites/Objetos/<id>.png si existe; si no, dibuja uno
# provisorio (frasco o pergamino del color del objeto).
static var _iconos := {}

static func icono(id: String) -> Texture2D:
	if _iconos.has(id):
		return _iconos[id]
	var ruta := "res://Sprites/Objetos/%s.png" % id
	var tex: Texture2D
	if ResourceLoader.exists(ruta):
		tex = load(ruta)
	else:
		tex = _icono_provisorio(dato(id))
	_iconos[id] = tex
	return tex

static func _icono_provisorio(d: Dictionary) -> Texture2D:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var c: Color = d.get("color", Color.WHITE)
	var borde := Color("1b0e08")
	var dibujo: Array
	if d.get("tipo", "") == "pocion":
		dibujo = [
			"......OOOO......",
			"......OCCO......",
			".......OO.......",
			"......OGGO......",
			".....OGGGGO.....",
			"....OGLLLLGO....",
			"...OLLLLLLLLO...",
			"...OLWLLLLLLO...",
			"...OLWLLLLLLO...",
			"...OLLLLLLLLO...",
			"...OLLLLLLLDO...",
			"....OLLLLLDO....",
			".....OOOOOO.....",
		]
	else:
		dibujo = [
			"..OOOOOOOOOOO...",
			".OPPPPPPPPPPPO..",
			".OPOOOOOOOOOPO..",
			"..OPPPPPPPPPO...",
			"..OPLLLLLLLPO...",
			"..OPPPPPPPPPO...",
			"..OPLLLLLLPPO...",
			"..OPPPPPPPPPO...",
			"..OPLLLLLLLPO...",
			"..OPPPPPPPPPO...",
			".OPOOOOOOOOOPO..",
			".OPPPPPPPPPPPO..",
			"..OOOOOOOOOOO...",
		]
	var colores := {
		"O": borde, "C": Color("8a5a2b"), "G": Color("c9d6e0"), "W": Color(1, 1, 1, 0.85),
		"L": c, "D": c.darkened(0.4), "P": Color("ebd9b0"),
	}
	for y in dibujo.size():
		var fila: String = dibujo[y]
		for x in fila.length():
			if colores.has(fila[x]):
				img.set_pixel(x, y + 2, colores[fila[x]])
	return ImageTexture.create_from_image(img)
