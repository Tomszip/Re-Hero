extends RefCounted

# Efectos de estado del combate (veneno, quemadura, sangrado, aturdido, protegido).
# combate.gd tiene una instancia ("estados") y la llama en 4 lugares:
#   await estados.empezar_turno(combate, es_jugador) -> bool   al empezar cada turno:
#         hace el daño de veneno/quemadura/sangrado, descuenta un turno a cada efecto y
#         devuelve true si el que juega está ATURDIDO (pierde la ventana de habilidades).
#   estados.modificar_danio(recibe, danio) -> int             PROTEGIDO reduce el golpe.
#   estados.al_golpear(combate, recibe, habilidad, danio)       la habilidad puede dejar un
#         efecto: clave "aplica" del kit, p. ej. {"estado": "veneno", "turnos": 3, "prob": 1.0}.
#   hud.estados(lado, estados.lista(lado))                      íconos en las placas.
#
# Para los objetos (pociones y pergaminos, ver objetos.gd):
#   await estados.aplicar_efecto_objeto(combate, EstadoJuego.usar_objeto(id))
#
# "turnos" = cuántos comienzos de turno del afectado dura el efecto. Un efecto dañino
# que se pone en el turno rival hace su daño al comienzo de cada uno de sus turnos.

const DATOS := {
	"veneno": {"nombre": "Veneno", "danio": 4, "negativo": true,
		"texto": "El veneno", "colores": {"a": "6fbf3a", "b": "c7f08a", "c": "3e7a1f"}},
	"quemadura": {"nombre": "Quemadura", "danio": 5, "negativo": true,
		"texto": "La quemadura", "colores": {"a": "e0612a", "b": "f2a43a", "y": "ffe27a"}},
	"sangrado": {"nombre": "Sangrado", "danio": 3, "negativo": true,
		"texto": "El sangrado", "colores": {"a": "b8222a", "b": "f07070", "c": "6e1016"}},
	"aturdido": {"nombre": "Aturdido", "negativo": true,
		"colores": {"a": "f2d03a", "b": "fff3b0"}},
	"protegido": {"nombre": "Protegido", "reduccion": 0.5, "negativo": false,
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
const PAUSA_TICK := 0.7

static var _iconos := {}

var activos := {true: {}, false: {}}      # es_jugador -> {id_efecto: turnos que quedan}

# ------------------------------------------------------------------ consultas
func tiene(es_jugador: bool, id: String) -> bool:
	return activos[es_jugador].has(id)

# [{"id", "nombre", "turnos", "icono"}] para mostrar en la placa.
func lista(es_jugador: bool) -> Array:
	var out := []
	for id in activos[es_jugador]:
		out.append({"id": id, "nombre": DATOS[id].nombre, "turnos": activos[es_jugador][id], "icono": icono(id)})
	return out

# ------------------------------------------------------------------ cambios
func aplicar(es_jugador: bool, id: String, turnos: int) -> void:
	if not DATOS.has(id) or turnos <= 0:
		return
	activos[es_jugador][id] = maxi(activos[es_jugador].get(id, 0), turnos)

func quitar_negativos(es_jugador: bool) -> void:
	for id in activos[es_jugador].keys():
		if DATOS[id].negativo:
			activos[es_jugador].erase(id)

func modificar_danio(recibe: bool, danio: int) -> int:
	if tiene(recibe, "protegido"):
		return int(danio * (1.0 - DATOS.protegido.reduccion))
	return danio

# La habilidad que acaba de pegar puede dejar un efecto en el que la recibió.
func al_golpear(c, recibe: bool, h: Dictionary, danio: int) -> void:
	if danio <= 0 or not h.has("aplica"):
		return
	var a: Dictionary = h["aplica"]
	if randf() > a.get("prob", 1.0):
		return
	aplicar(recibe, a["estado"], a.get("turnos", 1))
	c._numero_flotante(c._sprite(recibe), DATOS[a["estado"]].nombre.to_upper(), Color(DATOS[a["estado"]].colores["a"]).lightened(0.2))

# Al empezar el turno de "es_jugador": daño de los efectos y un turno menos para cada uno.
func empezar_turno(c, es_jugador: bool) -> bool:
	var efectos: Dictionary = activos[es_jugador]
	var aturdido := efectos.has("aturdido")
	for id in efectos.keys():
		var d: Dictionary = DATOS[id]
		if d.has("danio") and not c.combate_terminado:
			var danio: int = d["danio"]
			if es_jugador:
				c.jugador_hp = maxi(c.jugador_hp - danio, 0)
			else:
				c.enemigo_hp = maxi(c.enemigo_hp - danio, 0)
			c.hud.mensaje("%s te quita %d de vida." % [d.texto, danio] if es_jugador
				else "%s le quita %d de vida a %s." % [d.texto, danio, c.kit_enemigo["nombre"]])
			c._numero_flotante(c._sprite(es_jugador), str(danio), Color(d.colores["a"]).lightened(0.25))
			c._destello(c._sprite(es_jugador), Color(d.colores["a"]) * 1.6, 0.3)
			c._actualizar_hud()
			c._revisar_fin_combate()
			await c.get_tree().create_timer(PAUSA_TICK).timeout
		efectos[id] -= 1
		if efectos[id] <= 0:
			efectos.erase(id)
	if aturdido and not c.combate_terminado:
		c.hud.mensaje("¡Estás aturdido! Sólo te sale el golpe básico." if es_jugador
			else "¡%s está aturdido! Sólo hace su golpe básico." % c.kit_enemigo["nombre"])
		c._numero_flotante(c._sprite(es_jugador), "ATURDIDO", Color(DATOS.aturdido.colores["a"]))
	c._actualizar_hud()
	return aturdido

# Efecto de una poción o pergamino que usa el jugador (dict de objetos.gd).
func aplicar_efecto_objeto(c, efecto: Dictionary) -> void:
	if efecto.is_empty():
		return
	if efecto.has("cura"):
		c._curar(true, efecto["cura"])
	if efecto.get("limpia_estados", false):
		quitar_negativos(true)
		c.hud.mensaje("Te sentís limpio: se fueron los efectos.")
	if efecto.has("reduccion_danio"):
		aplicar(true, "protegido", efecto.get("turnos", 1))
		c.hud.mensaje("Una barrera te protege: el próximo golpe hace la mitad.")
	if efecto.has("danio"):
		var danio: int = modificar_danio(false, efecto["danio"])
		c.enemigo_hp = maxi(c.enemigo_hp - danio, 0)
		c._numero_flotante(c._sprite(false), str(danio))
		c._destello(c._sprite(false), Color(2.0, 0.6, 0.4), 0.25)
		if efecto.has("estado"):
			aplicar(false, efecto["estado"], efecto.get("turnos", 1))
		c.hud.mensaje("El pergamino estalla: %d de daño." % danio)
	c._actualizar_hud()
	c._revisar_fin_combate()

# ------------------------------------------------------------------ íconos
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
