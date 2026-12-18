extends RefCounted

# Íconos de 12x12 de los efectos de estado del combate, dibujados por código.
# Los usa hud_combate.gd (iconos_estados) para mostrarlos en las placas de vida.
# Los efectos en sí (daño por turno, aturdido, protegido...) están en combate.gd.

const DATOS := {
	"veneno": {"nombre": "Veneno", "negativo": true, "desc": "Pierde 5% de su vida máxima al empezar cada turno.",
		"texto": "El veneno", "colores": {"a": "6fbf3a", "b": "c7f08a", "c": "3e7a1f"}},
	"quemadura": {"nombre": "Quemadura", "negativo": true, "desc": "Sus curaciones rinden la mitad y no le sirve ninguna defensa (armadura, escudo, protección).",
		"texto": "La quemadura", "colores": {"a": "e0612a", "b": "f2a43a", "y": "ffe27a"}},
	"sangrado": {"nombre": "Sangrado", "negativo": true, "desc": "Pierde 4% de su vida máxima al empezar cada turno.",
		"texto": "El sangrado", "colores": {"a": "b8222a", "b": "f07070", "c": "6e1016"}},
	"aturdido": {"nombre": "Aturdido", "negativo": true, "desc": "Pierde su próximo turno.",
		"colores": {"a": "f2d03a", "b": "fff3b0"}},
	"protegido": {"nombre": "Protegido", "negativo": false, "desc": "Los golpes le hacen la mitad de daño.",
		"colores": {"a": "5f8fd0", "b": "b8d4f5"}},
	"muro": {"nombre": "Muro de Hierro", "negativo": false, "desc": "Los golpes le hacen 40% del daño.",
		"colores": {"a": "8a8f99", "b": "d6dbe3"}},
	"frenesi": {"nombre": "Frenesí", "negativo": false, "desc": "Hace 40% más de daño.",
		"colores": {"a": "c8342c", "b": "f28a6a"}},
	"furia": {"nombre": "Furia", "negativo": false, "desc": "Hace 30% más de daño.",
		"colores": {"a": "e0702a", "b": "f7b866"}},
	"contraataque": {"nombre": "Contraataque", "negativo": false, "desc": "Para cada ataque que recibe y lo devuelve con un golpe básico.",
		"colores": {"a": "c9ccd6", "b": "ffffff", "c": "8a6620"}},
	"sentido": {"nombre": "Sentido Arácnido", "negativo": false, "desc": "Mucha más chance de Inspiración (si es un enemigo: esquiva 40% de los golpes).",
		"colores": {"a": "b4385e", "b": "f2c14e"}},
	"tonico": {"nombre": "Tónico de poder", "negativo": false, "desc": "Las habilidades se recargan un 25% más rápido.",
		"colores": {"a": "3a9ad0", "b": "b8e4ff", "c": "8a6620"}},
	"debilidad": {"nombre": "Débil", "negativo": true, "desc": "Hace 30% menos de daño.",
		"colores": {"a": "8a7aa8", "b": "c8bde0"}},
	"vulnerable": {"nombre": "Vulnerable", "negativo": true, "desc": "Recibe 30% más de daño.",
		"colores": {"a": "c86a2a", "b": "f2b080"}},
	"expuesto": {"nombre": "Expuesto", "negativo": true, "desc": "El próximo golpe que recibe es crítico.",
		"colores": {"a": "e8d23a", "b": "8e1f1c"}},
	"anclado": {"nombre": "Anclado", "negativo": true, "desc": "No le puede salir Inspiración.",
		"colores": {"a": "8a8f99", "b": "d6dbe3", "c": "5a5f69"}},
}

# Dibujos de 12x12: "o" contorno, el resto según "colores" de cada efecto.
const DIBUJOS := {
	"gota": [
		".....oo.....",
		"....oaao....",
		"....oaao....",
		"...oaaaao...",
		"...obaaao...",
		"..obaaaaao..",
		"..obaaaaao..",
		"..oaaaaaao..",
		"..oaaaaaco..",
		"...oaaaco...",
		"....oooo....",
		"............"],
	"llama": [
		".....o......",
		"....oao.....",
		"....oaao....",
		"...oaaao.o..",
		"...oabaaoao.",
		"..oaabbaaao.",
		"..oabbybaao.",
		"..oabyybbao.",
		"..oabyyybao.",
		"...oabybao..",
		"....oooooo..",
		"............"],
	"rayo": [
		"......oooo..",
		".....oaao...",
		"....oabo....",
		"...oabo.....",
		"..oaaaaoo...",
		"..oooobao...",
		".....oao....",
		"....oao.....",
		"...oao......",
		"...oo.......",
		"............",
		"............"],
	"escudo": [
		"..oooooooo..",
		"..oaaaaaao..",
		"..oabbbbao..",
		"..oabaaaao..",
		"..oabaaaao..",
		"..oaaaaaao..",
		"...oaaaao...",
		"...oaaaao...",
		"....oaao....",
		".....oo.....",
		"............",
		"............"],
	"puno": [
		"............",
		"...oooooo...",
		"..oabababo..",
		"..oabababo..",
		"..oaaaaaaoo.",
		"..obaaaaaabo",
		"..oaaaaaaao.",
		"..oaaaaaao..",
		"...oaaaao...",
		"...oaaaao...",
		"...oooooo...",
		"............"],
	"espadas": [
		"o.........o.",
		"obo......obo",
		".oao....oao.",
		"..oao..oao..",
		"...oaooao...",
		"....oaao....",
		"...oaooao...",
		"..ocoo.ooco.",
		".ocao...oaco",
		"oco.......oc",
		"oo.........o",
		"............"],
	"ojo": [
		"............",
		"............",
		"...oooooo...",
		"..oaaaaaao..",
		".oaaobboaao.",
		"oaaobbbboaao",
		".oaaobboaao.",
		"..oaaaaaao..",
		"...oooooo...",
		"............",
		"............",
		"............"],
	"reloj": [
		"..oooooooo..",
		"..occcccco..",
		"...obbbbo...",
		"...obbbbo...",
		"....obbo....",
		".....oo.....",
		"....oaao....",
		"...oaaaao...",
		"...oaaaao...",
		"..occcccco..",
		"..oooooooo..",
		"............"],
	"abajo": [
		"....oooo....",
		"....oaao....",
		"....oaao....",
		"....oaao....",
		"....oaao....",
		".ooooaaoooo.",
		"..oaaaaaao..",
		"...oaaaao...",
		"....oaao....",
		".....oo.....",
		"............",
		"............"],
	"roto": [
		"..oooo.ooo..",
		"..oaao.oao..",
		"..oabo.oao..",
		"..oaboo.ao..",
		"..oaao.oao..",
		"..oaa.oaao..",
		"...oao.ao...",
		"...oaoo.o...",
		"....oao.....",
		".....oo.....",
		"............",
		"............"],
}
const FORMA := {"veneno": "gota", "sangrado": "gota", "quemadura": "llama", "aturdido": "rayo", "protegido": "escudo",
	"muro": "escudo", "frenesi": "llama", "furia": "puno", "contraataque": "espadas", "sentido": "ojo",
	"tonico": "reloj", "debilidad": "abajo", "vulnerable": "roto", "expuesto": "ojo", "anclado": "reloj"}
const COLOR_CONTORNO := Color("1b0e08")

static var _iconos := {}

static func tiene_icono(id: String) -> bool:
	return FORMA.has(id)

static func nombre(id: String) -> String:
	return DATOS[id].nombre if DATOS.has(id) else id.capitalize()

static func descripcion(id: String) -> String:
	return DATOS[id].get("desc", "") if DATOS.has(id) else ""

static func es_negativo(id: String) -> bool:
	return DATOS[id].get("negativo", false) if DATOS.has(id) else false

static func icono(id: String) -> Texture2D:
	if _iconos.has(id):
		return _iconos[id]
	var dibujo: Array = DIBUJOS[FORMA[id]]
	var colores: Dictionary = DATOS[id].colores
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	for y in 12:
		var fila: String = dibujo[y]
		for x in 12:
			var ch := fila[x]
			if ch == ".":
				continue
			var color := COLOR_CONTORNO if ch == "o" else Color(colores.get(ch, colores["a"]))
			img.set_pixel(x, y, color)
	var tex := ImageTexture.create_from_image(img)
	_iconos[id] = tex
	return tex
