extends RefCounted

# Íconos de 12x12 de los efectos de estado del combate, dibujados por código.
# Los usa hud_combate.gd (iconos_estados) para mostrarlos en las placas de vida.
# Los efectos en sí (daño por turno, aturdido, protegido...) están en combate.gd.

const DATOS := {
	"veneno": {"nombre": "Veneno", "negativo": true,
		"texto": "El veneno", "colores": {"a": "6fbf3a", "b": "c7f08a", "c": "3e7a1f"}},
	"quemadura": {"nombre": "Quemadura", "negativo": true,
		"texto": "La quemadura", "colores": {"a": "e0612a", "b": "f2a43a", "y": "ffe27a"}},
	"sangrado": {"nombre": "Sangrado", "negativo": true,
		"texto": "El sangrado", "colores": {"a": "b8222a", "b": "f07070", "c": "6e1016"}},
	"aturdido": {"nombre": "Aturdido", "negativo": true,
		"colores": {"a": "f2d03a", "b": "fff3b0"}},
	"protegido": {"nombre": "Protegido", "negativo": false,
		"colores": {"a": "5f8fd0", "b": "b8d4f5"}},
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
}
const FORMA := {"veneno": "gota", "sangrado": "gota", "quemadura": "llama", "aturdido": "rayo", "protegido": "escudo"}
const COLOR_CONTORNO := Color("1b0e08")

static var _iconos := {}

static func tiene_icono(id: String) -> bool:
	return FORMA.has(id)

static func nombre(id: String) -> String:
	return DATOS[id].nombre if DATOS.has(id) else id.capitalize()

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
