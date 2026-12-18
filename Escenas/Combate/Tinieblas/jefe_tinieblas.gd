extends JefeCombate

# El Señor de las Tinieblas, jefe final. Diseño cerrado con Thomas (ver DISENO_TINIEBLAS.md):
#
# - Toma las FORMAS de los cuerpos que poseíste (EstadoJuego.cuerpos_poseidos), más el
#   Caballero corrupto siempre. Cada forma usa el kit de ese cuerpo (kits_combate.gd) y su
#   pasiva SOLO mientras está en esa forma: una pasiva a la vez, también en frenesí.
# - N = tipos de cuerpo distintos que poseíste. Daño base 15 + N, vida 900 + 150·N.
# - PUNTOS POR TURNO: 4 en la primera fase y 6 en frenesí. Encadena acciones hasta
#   gastarlos (los que sobran no se guardan):
#     3 = aturdimientos y eventos de rombo
#     2 = habilidades con efecto (Estocada, Zarpazo, Mordisco, Telaraña, Espadas Cruzadas...)
#     1 = las que solo pegan (básico, Golpe Ráfaga, Doble Tajo, Colmillos)
# - Sus enfriamientos son los del kit +10 s (normales), +12 s (defensivas) y +16 s (aturden).
#   Después de aturdirte tiene que pasar un turno suyo completo antes de otro aturdimiento.
# - FORMA: en la primera fase elige forma solo al EMPEZAR su turno (puede quedarse con la
#   misma) y la mantiene todo el turno. En frenesí también puede cambiar en medio del turno
#   si le quedan puntos: cambiar no gasta puntos, pero necesita tener al menos 1.
# - ROMBO de cada forma (3 puntos, como mucho uno cada 2 turnos suyos). Si no elegís a
#   tiempo, sale lo malo ("falla" en EVENTOS).
# - A la mitad de su vida termina la primera fase con el RECLAMO DEL ALMA (una sola vez):
#     0 cuerpos     → "Imponerte": frenesí y, si lo vencés, el final bueno.
#     4 o más       → "Devorarlo": frenesí y, si lo vencés, el final malo.
#     1 a 3         → el combate termina: "El señor no te considera digno de retarlo".
#                     Volver y poseer más (el combate empieza de cero la próxima vez)
#                     o tomar la corona de Malakor (final "Falso Héroe").

# SpriteFrames de combate de cada forma: las hojas corruptas (Herramientas/armar_enemigos.py,
# "tinieblas_*"). Duende y arquero no tienen hoja corrupta: usan la común oscurecida.
const FORMAS := {
	"caballero": "res://Escenas/Combate/Tinieblas/caballero_corrupto_frames.tres",
	"zombi": "res://Escenas/Combate/Tinieblas/zombi_corrupto_frames.tres",
	"esqueleto": "res://Escenas/Combate/Tinieblas/esqueleto_corrupto_frames.tres",
	"guerrero": "res://Escenas/Combate/Tinieblas/guerrero_corrupto_frames.tres",
	"arana": "res://Escenas/Combate/Tinieblas/arana_corrupta_frames.tres",
	"duende": "res://Escenas/Combate/Duende/duende_combate_frames.tres",
	"arquero": "res://Escenas/Combate/Arquero/arquero_combate_frames.tres",
}
const SIN_HOJA_CORRUPTA := ["duende", "arquero"]
const ESCALA_FORMA := 1.15                        # un poco más grande que el cuerpo común
const TINTE_SIN_HOJA := Color(0.45, 0.35, 0.6)   # duende y arquero (self_modulate: no lo pisan los destellos)
const TINTE_FRENESI := Color(1.0, 0.55, 0.6)     # frenesí: rojizo

const DANIO_BASE := 15
const DANIO_POR_CUERPO := 1
const VIDA_BASE := 900
const VIDA_POR_CUERPO := 150
const PUNTOS_FASE_1 := 4
const PUNTOS_FRENESI := 6
const EXTRA_NORMAL := 10.0
const EXTRA_DEFENSIVA := 12.0
const EXTRA_ATURDE := 16.0
const COSTO_ATURDE := 3
const COSTO_EVENTO := 3
const COSTO_EFECTO := 2
const COSTO_GOLPE := 1
const TURNOS_ENTRE_ATURDIMIENTOS := 2   # 2 = tiene que pasar un turno suyo entero en el medio
const TURNOS_ENTRE_EVENTOS := 2
const PROB_EVENTO := 0.4                # chance de usar su rombo cuando puede
const PROB_QUEDARSE := 0.45             # primera fase: chance de seguir con la forma que tenía
const PROB_CAMBIO_FRENESI := 0.45       # frenesí: chance de cambiar de forma entre acciones
# Frenesí: se transforma y actúa más rápido (así cambia varias veces por turno).
const VELOCIDAD_TRANSFORMACION := 1.0   # la animación "Transformacion" (forma → sombra → forma nueva)
const VELOCIDAD_TRANSFORMACION_FRENESI := 2.5
const PAUSA_ACCIONES := 0.35            # respiro entre una acción y la siguiente
const PAUSA_ACCIONES_FRENESI := 0.15
const VELOCIDAD_FRENESI := 1.3          # sus animaciones van 30% más rápido
const UMBRAL_RECLAMO := 0.5
const CORTE_MALO := 4                   # 4 o más cuerpos distintos: final malo
const DURACION_EVENTO := 3.0
const DURACION_RECLAMO := 8.0
const CURA_REZO := 0.2                  # caballero: si fallás el rombo se cura 20%
# Las curas por porcentaje de los kits (Mordisco: 15%) se pensaron para cuerpos de ~100 de
# vida: con 900-1500 el jefe se curaría 200 de un mordisco. Al jefe le rinden la cuarta parte.
const MULT_CURA_PCT := 0.25
const CURA_PCT_MORDISCO_FALLA := 0.15 * MULT_CURA_PCT * 2.0   # zombi: si fallás, el Mordisco cura el doble
const DEFENSIVAS := ["guardia", "evasion", "curacion"]
const PONE_DEFENSIVO := ["muro", "protegido", "contraataque"]
const EFECTOS := ["veneno", "sangrado", "quemadura", "debilidad", "vulnerable", "pone", "cura_pct", "robo_vida"]

# Rombo de cada forma: texto, animación del jefe y opciones (dirección → texto y efectos).
# "falla" son los efectos si no elegís a tiempo.
const EVENTOS := {
	"caballero": {
		"texto": "¡SE ARRODILLA A REZAR!", "anim": "Descanso",
		"opciones": {
			"arriba": {"texto": "INTERRUMPIR", "efectos": [["golpe", 1.0, false]]},
			"izquierda": {"texto": "RECUPERARTE", "efectos": [["curar_pct", 0.15]]},
			"derecha": {"texto": "PREPARAR ATAQUE", "efectos": [["jefe", "critico"]]},
		},
		"falla": [["jefe", "rezo"]],
	},
	"guerrero": {
		"texto": "¡LEVANTA EL MURO DE HIERRO!", "anim": "Bloqueo",
		"opciones": {
			"arriba": {"texto": "ROMPER LA GUARDIA", "efectos": [["jefe", "romper_muro"]]},
			"derecha": {"texto": "RODEARLO", "efectos": [["jefe", "rodear"]]},
		},
		"falla": [["jefe", "muro_largo"]],
	},
	"zombi": {
		"texto": "¡SE LANZA A MORDERTE!", "anim": "Ataque Fuerte",
		"opciones": {
			"izquierda": {"texto": "ESQUIVAR", "efectos": [["jefe", "esquivar"]]},
			"derecha": {"texto": "EMPUJARLO", "efectos": [["estado", "enemigo", "debilidad", 2]]},
		},
		"falla": [["jefe", "mordisco"]],
	},
	"esqueleto": {
		"texto": "¡CRUZA LAS ESPADAS!", "anim": "Bloqueo",
		"opciones": {
			"arriba": {"texto": "FINTAR", "efectos": [["jefe", "fintar"]]},
			"izquierda": {"texto": "ESPERAR", "efectos": [["jefe", "esperar"]]},
		},
		"falla": [["jefe", "contra_critico"]],
	},
	"arana": {
		"texto": "¡TE ESCUPE LA TELARAÑA!", "anim": "Ataque",
		"opciones": {
			"izquierda": {"texto": "CORTARLA", "efectos": [["jefe", "cortar"]]},
			"arriba": {"texto": "SALTAR", "efectos": [["jefe", "saltar"]]},
		},
		"falla": [["estado", "jugador", "veneno", 5], ["estado", "jugador", "vulnerable", 2], ["estado", "jugador", "anclado", 2]],
	},
}

var n := 0                         # tipos de cuerpo distintos que poseíste
var camino := "neutral"            # "bueno" (0), "neutral" (1 a 3) o "malo" (4+)
var formas: Array = []
var forma := ""
var fase := 1                      # 1 = primera fase, 2 = frenesí
var puntos := 0                    # los que le quedan en este turno (se ven bajo su vida)
var _kits := {}                    # forma -> kit armado para el jefe
var _enfriamientos := {}           # forma -> enfriamientos (siguen corriendo aunque no esté en esa forma)
var _turno := 0
var _ultimo_aturdimiento := -99
var _ultimo_evento := -99
var _reclamo_pendiente := false
var _reclamo_hecho := false
var _rodeado := false              # tu próximo golpe ignora el Muro de Hierro
var _muro_guardado := 0
var _contra_critico := false       # sus contraataques son críticos (fallaste "Cruza las espadas")
var _en_su_turno := false

func _ready() -> void:
	n = EstadoJuego.corrupcion()
	camino = "bueno" if n == 0 else ("malo" if n >= CORTE_MALO else "neutral")
	formas = ["caballero"]
	for k in EstadoJuego.cuerpos_poseidos:
		if FORMAS.has(k) and not formas.has(k):
			formas.append(k)
	c.enemigo_hp_max = VIDA_BASE + VIDA_POR_CUERPO * n
	c.enemigo_hp = c.enemigo_hp_max
	_armar_kits()
	for f in formas:
		_enfriamientos[f] = c._ceros(_kits[f])
	_poner_forma("caballero")

func _process(delta: float) -> void:
	# Los enfriamientos de las formas que no usa también corren (los de la forma actual los baja combate.gd).
	for f in _enfriamientos:
		if f == forma:
			continue
		var lista: Array = _enfriamientos[f]
		for i in lista.size():
			lista[i] = maxf(lista[i] - delta, 0.0)

# ------------------------------------------------------------------ kits y formas
func _armar_kits() -> void:
	for f in formas:
		var k: Dictionary = KitsCombate.kit(f).duplicate(true)
		k["nombre"] = "Señor de las Tinieblas"
		k["forma"] = KitsCombate.kit(f)["nombre"]
		k["danio_base"] = DANIO_BASE + DANIO_POR_CUERPO * n
		k["vida"] = c.enemigo_hp_max
		k["poseible"] = false
		k["jefe"] = get_script().resource_path
		var habs: Array = k["habilidades"]
		habs[0]["costo"] = COSTO_GOLPE
		for i in range(1, habs.size()):
			var h: Dictionary = habs[i]
			h["cooldown"] = float(h["cooldown"]) + extra_enfriamiento(h)
			h["costo"] = costo(h)
			if h.has("cura_pct"):
				h["cura_pct"] = float(h["cura_pct"]) * MULT_CURA_PCT
		_kits[f] = k

static func extra_enfriamiento(h: Dictionary) -> float:
	if h.has("aturde"):
		return EXTRA_ATURDE
	if h["tipo"] in DEFENSIVAS:
		return EXTRA_DEFENSIVA
	for e in h.get("pone", {}):
		if e in PONE_DEFENSIVO:
			return EXTRA_DEFENSIVA
	return EXTRA_NORMAL

static func costo(h: Dictionary) -> int:
	if h.has("aturde"):
		return COSTO_ATURDE
	if h["tipo"] != "ataque":
		return COSTO_EFECTO                  # mejoras, guardias, curaciones
	for e in EFECTOS:
		if h.has(e):
			return COSTO_EFECTO
	return COSTO_GOLPE

func _poner_forma(f: String) -> void:
	forma = f
	c.kit_enemigo = _kits[f]
	c.enfriamiento[false] = _enfriamientos[f]
	var s := sprite()
	var frames: SpriteFrames = load(FORMAS[f])
	s.sprite_frames = frames
	s.scale = Vector2.ONE * ESCALA_FORMA
	s.offset.y = Enemigo.offset_pies(frames)
	s.set_meta("kit", c.kit_enemigo)
	var tinte := TINTE_SIN_HOJA if f in SIN_HOJA_CORRUPTA else Color.WHITE
	s.self_modulate = tinte * TINTE_FRENESI if fase == 2 else tinte
	s.speed_scale = velocidad_anim()
	s.play(anim_idle())

# Se deshace en sombra (la animación "Transformacion" al revés) y toma la forma nueva
# (la de la forma nueva hacia adelante). En frenesí va mucho más rápido.
func _transformarse(f: String) -> void:
	if f == forma or c.combate_terminado:
		return
	var s := sprite()
	var vel := VELOCIDAD_TRANSFORMACION_FRENESI if fase == 2 else VELOCIDAD_TRANSFORMACION
	if s.sprite_frames.has_animation("Transformacion"):
		s.speed_scale = vel
		s.play_backwards("Transformacion")
		await s.animation_finished
	else:
		await _fundido_sombra(s, Color(0.05, 0.0, 0.1, 1.0), 0.25 / vel)
	if c.combate_terminado:
		return
	_poner_forma(f)
	c.hud.mensaje("El Señor de las Tinieblas toma la forma de %s." % c.kit_enemigo["forma"])
	c._numero_flotante(s, c.kit_enemigo["forma"].to_upper(), Color(0.8, 0.6, 1.0), 12)
	if s.sprite_frames.has_animation("Transformacion"):
		s.speed_scale = vel
		s.play("Transformacion")
		await s.animation_finished
		s.speed_scale = velocidad_anim()
		if not c.combate_terminado:
			s.play(anim_idle())
	else:
		s.modulate = Color(0.05, 0.0, 0.1, 1.0)
		await _fundido_sombra(s, Color.WHITE, 0.25 / vel)

func _fundido_sombra(s: AnimatedSprite2D, color: Color, segundos: float) -> void:
	var t := create_tween()
	t.tween_property(s, "modulate", color, segundos)
	await t.finished

# ------------------------------------------------------------------ ganchos
func al_iniciar() -> void:
	c.hud.cartel("SEÑOR DE LAS TINIEBLAS")
	if n == 0:
		c.hud.mensaje("Tu alma está intacta. La oscuridad solo tiene tu propia sombra.")
	else:
		c.hud.mensaje("La oscuridad conoce los cuerpos que tomaste: tiene %d formas." % formas.size())
	await c._pausa(1.8)
	c.hud.ocultar_cartel()

func turno_enemigo() -> void:
	c.hud.turno(false)
	c.hud.ventana_fraccion(1.0)
	_turno += 1
	_en_su_turno = true
	if not c._tiene(false, "contraataque"):
		_contra_critico = false
	if _reclamo_pendiente:
		await _reclamo_del_alma()
	if c.combate_terminado:
		_en_su_turno = false
		return
	c._tal_vez_inspiracion(false)
	var pensar: float = randf_range(c.PAUSA_BOT.x, c.PAUSA_BOT.y)
	await c._pausa(pensar * (0.5 if fase == 2 else 1.0))
	if c.combate_terminado:
		_en_su_turno = false
		return
	# Al empezar el turno elige forma (puede quedarse con la que tenía).
	await _transformarse(elegir_forma(true))
	puntos = PUNTOS_FRENESI if fase == 2 else PUNTOS_FASE_1
	while puntos > 0 and not c.combate_terminado and not _reclamo_pendiente:
		# Frenesí: puede cambiar de forma entre acciones si le quedan puntos (no los gasta).
		if fase == 2 and puntos >= 1:
			await _transformarse(elegir_forma(false))
			if c.combate_terminado:
				break
		var i := elegir_accion()
		if i == -2:
			puntos -= COSTO_EVENTO
			_ultimo_evento = _turno
			await _evento_de_forma()
		else:
			var h: Dictionary = c.kit_enemigo["habilidades"][i]
			puntos -= int(h.get("costo", COSTO_GOLPE))
			if h.has("aturde"):
				_ultimo_aturdimiento = _turno
			await c._ejecutar(false, i, i == 0)
		if c.combate_terminado:
			break
		await c._pausa(PAUSA_ACCIONES_FRENESI if fase == 2 else PAUSA_ACCIONES)
	puntos = 0
	_en_su_turno = false
	if _reclamo_pendiente and not c.combate_terminado:
		await _reclamo_del_alma()

# Contraataque crítico (fallaste el rombo del esqueleto). combate.gd pasa su contraataque por acá.
func ajustar_habilidad(_indice: int, h: Dictionary) -> Dictionary:
	if _contra_critico and h.get("contra", false):
		var h2 := h.duplicate()
		h2["critico"] = true
		return h2
	return h

# No bloquea nada: lo usa "Rodearlo" para que tu próximo golpe ignore el Muro de Hierro
# (se lo saca antes de calcular el daño y se lo devuelve en al_impactar).
func bloquea(_h: Dictionary) -> bool:
	if _rodeado and c._tiene(false, "muro"):
		_muro_guardado = c.estados[false]["muro"]
		c.estados[false].erase("muro")
		_rodeado = false
		c._numero_flotante(sprite(), "¡RODEADO!", Color(0.7, 0.9, 1.0), 11, -18.0)
	return false

func al_impactar(atacante_es_jugador: bool, _h: Dictionary) -> void:
	if atacante_es_jugador and _muro_guardado > 0:
		c.estados[false]["muro"] = _muro_guardado
		_muro_guardado = 0

# A la mitad de su vida te juzga: no baja de ahí hasta el Reclamo del Alma.
func despues_de_danio() -> void:
	if fase != 1 or _reclamo_hecho:
		return
	var mitad := ceili(c.enemigo_hp_max * UMBRAL_RECLAMO)
	if c.enemigo_hp <= mitad:
		c.enemigo_hp = mitad
		if not _reclamo_pendiente:
			_reclamo_pendiente = true
			if c.puede_actuar:
				c._cerrar_turno = true         # tu ventana termina: el Señor se alza

func velocidad_anim() -> float:
	return VELOCIDAD_FRENESI if fase == 2 else 1.0

func texto_estados() -> String:
	var partes: Array = ["FRENESÍ" if fase == 2 else "FASE 1", c.kit_enemigo.get("forma", "").to_upper()]
	if _en_su_turno and puntos > 0:
		partes.append("PUNTOS %d" % puntos)
	return " · ".join(partes)

func efecto(nombre: String) -> void:
	var s := sprite()
	match nombre:
		# --- caballero
		"critico":
			c._critico_listo = true
			c._numero_flotante(c.anim_jugador, "¡PREPARADO!", Color(1.0, 0.95, 0.6))
		"rezo":
			c.hud.mensaje("Termina su rezo: la oscuridad lo cura.")
			c._curar(false, maxi(1, int(c.enemigo_hp_max * CURA_REZO)))
		# --- guerrero
		"romper_muro":
			c.estados[false].erase("muro")
			c._poner_estado(false, "vulnerable", 2)
			c._numero_flotante(s, "¡GUARDIA ROTA!", Color(1.0, 0.85, 0.4))
		"rodear":
			c._poner_estado(false, "muro", 2)
			_rodeado = true
			c.hud.mensaje("Lo rodeás: tu próximo golpe ignora su Muro de Hierro.")
		"muro_largo":
			c._poner_estado(false, "muro", 4)       # +1: sus estados bajan al final de este turno
			c.hud.mensaje("El Muro de Hierro le dura 3 turnos.")
		# --- zombi
		"esquivar":
			c._paso_atras(true)
			c._numero_flotante(c.anim_jugador, "ESQUIVA", Color(0.8, 0.9, 1.0))
		"mordisco":
			await _golpe_de_evento({"nombre": "Mordisco", "tipo": "ataque", "mult": 0.8,
				"cura_pct": CURA_PCT_MORDISCO_FALLA, "sangrado": 2}, "Ataque Fuerte")
		# --- esqueleto
		"fintar":
			c.estados[false].erase("contraataque")
			c._poner_estado(false, "expuesto", 2)
			c._numero_flotante(s, "¡EXPUESTO!", Color(1.0, 0.85, 0.4))
		"esperar":
			c._poner_estado(false, "contraataque", 2)
			if c.estados[false].has("frenesi"):
				c.estados[false].erase("frenesi")
				c.hud.mensaje("Esperás: se le pasa el frenesí.")
		"contra_critico":
			c._poner_estado(false, "contraataque", 2)
			_contra_critico = true
			c.hud.mensaje("Sus contraataques van a ser críticos.")
		# --- araña
		"cortar":
			c._numero_flotante(c.anim_jugador, "¡CORTADA!", Color(0.8, 0.9, 1.0))
		"saltar":
			c._paso_atras(true)
			c._critico_listo = true
			c._numero_flotante(c.anim_jugador, "¡SALTÁS!", Color(1.0, 0.95, 0.6))
		# --- Reclamo del Alma
		"imponerte":
			await _entrar_en_frenesi("Te imponés. El Señor de las Tinieblas entra en frenesí.")
		"devorarlo":
			await _entrar_en_frenesi("Vas a devorarlo... y él lo sabe. Entra en frenesí.")
		"volver":
			await _terminar("Volvés a las sombras a buscar más cuerpos...", "retirada")
		"corona":
			await _terminar("Tomás la corona de Malakor.", "falso_heroe")

func al_morir() -> void:
	if fase == 2:
		EstadoJuego.final_pendiente = "bueno" if camino == "bueno" else "malo"

# ------------------------------------------------------------------ IA
# Qué forma tomar. Al empezar el turno (primera fase) puede quedarse con la misma; en
# frenesí cambia entre acciones si la forma actual ya no tiene nada listo, o a veces de puro gusto.
func elegir_forma(al_empezar: bool) -> String:
	if formas.size() <= 1:
		return forma
	if al_empezar:
		if randf() < PROB_QUEDARSE and _puntaje_forma(forma) > 0.0:
			return forma
	else:
		var nada_listo := _puntaje_forma(forma) <= 0.0
		if not nada_listo and randf() >= PROB_CAMBIO_FRENESI:
			return forma
	var mejor := forma
	var mejor_puntaje := -1.0
	for f in formas:
		if not al_empezar and f == forma:
			continue
		var p := _puntaje_forma(f) + randf()
		if p > mejor_puntaje:
			mejor_puntaje = p
			mejor = f
	return mejor

# Suma de lo que puede hacer en esa forma con los puntos que tiene (o tendrá).
func _puntaje_forma(f: String) -> float:
	var disponibles: int = puntos if puntos > 0 else (PUNTOS_FRENESI if fase == 2 else PUNTOS_FASE_1)
	var k: Dictionary = _kits[f]
	var total := 0.0
	for i in range(1, k["habilidades"].size()):
		var h: Dictionary = k["habilidades"][i]
		if _enfriamientos[f][i] <= 0.0 and int(h["costo"]) <= disponibles and _puede_aturdir(h):
			total += _peso(h, k)
	if EVENTOS.has(f) and _puede_evento(disponibles):
		total += 1.5
	return total

func _puede_aturdir(h: Dictionary) -> bool:
	if not h.has("aturde"):
		return true
	return _turno - _ultimo_aturdimiento >= TURNOS_ENTRE_ATURDIMIENTOS and not c._tiene(true, "aturdido")

func _puede_evento(disponibles: int) -> bool:
	return disponibles >= COSTO_EVENTO and _turno - _ultimo_evento >= TURNOS_ENTRE_EVENTOS

# -2 = el rombo de su forma, si no el índice de la habilidad (0 = básico).
func elegir_accion() -> int:
	if EVENTOS.has(forma) and _puede_evento(puntos) and c._puede_estimular() and randf() < PROB_EVENTO:
		return -2
	var opciones: Array = []
	var total := 0.0
	var habs: Array = c.kit_enemigo["habilidades"]
	for i in range(1, habs.size()):
		var h: Dictionary = habs[i]
		if c.enfriamiento[false][i] > 0.0 or int(h["costo"]) > puntos or not _puede_aturdir(h):
			continue
		var peso := _peso(h, c.kit_enemigo)
		if peso > 0.0:
			opciones.append([i, peso])
			total += peso
	if opciones.is_empty():
		return 0
	var tirada := randf() * total
	for o in opciones:
		tirada -= o[1]
		if tirada <= 0.0:
			return o[0]
	return opciones[-1][0]

# Ganas de usar una habilidad (la misma idea que el bot común de combate.gd).
func _peso(h: Dictionary, _k: Dictionary) -> float:
	var herido: bool = c.enemigo_hp < c.enemigo_hp_max * 0.6
	var muy_herido: bool = c.enemigo_hp < c.enemigo_hp_max * 0.45
	var inmunes: Array = c.kit_jugador.get("inmune", [])
	match h["tipo"]:
		"ataque":
			var peso := 2.0
			if h.has("aturde"):
				peso = 3.0
			if h.has("cura_pct") and herido:
				peso = 3.5
			if h.get("doble_envenenado", false):
				peso = 4.0 if c._tiene(true, "veneno") else 0.5
			elif h.has("veneno") and not h.has("sangrado"):
				peso = 0.6 if c._tiene(true, "veneno") else 2.5
			for e in c.ESTADOS_DE_GOLPE + ["aturdido"]:
				if (h.has(e) or (e == "aturdido" and h.has("aturde"))) and e in inmunes and h["mult"] < 0.7:
					peso = 0.0
			return peso
		"mejora":
			var pone: Dictionary = h.get("pone", {})
			if pone.has("muro") or pone.has("contraataque"):
				return 3.5 if muy_herido else 1.2
			return 1.8
		"guardia", "evasion":
			if c.defensa[false] == "":
				return 3.5 if muy_herido else 1.2
		"curacion":
			if herido:
				return 2.5
	return 0.0

# ------------------------------------------------------------------ rombos
func _evento_de_forma() -> void:
	var datos: Dictionary = EVENTOS[forma]
	var s := sprite()
	var anim: String = datos.get("anim", "Idle")
	if s.sprite_frames.has_animation(anim):
		s.play(anim)
	var evento := {"texto": datos["texto"], "opciones": datos["opciones"], "por_defecto": ""}
	await c._mostrar_evento(evento, DURACION_EVENTO)
	if c.combate_terminado:
		return
	if c._eleccion_evento == "":                  # no elegiste a tiempo
		c.hud.mensaje("¡Tarde!")
		await c._aplicar_efectos(datos["falla"])
	if not c.combate_terminado:
		s.play(anim_idle())

# Golpe de un evento con su animación (el Mordisco del zombi si fallás).
func _golpe_de_evento(h: Dictionary, anim: String) -> void:
	var s := sprite()
	s.play(anim if s.sprite_frames.has_animation(anim) else "Ataque")
	s.frame = 0
	await c._esperar_frame(s, c._frame_impacto(false, h))
	c._impacto(false, h)
	c._revisar_fin_combate()
	if s.is_playing():
		await s.animation_finished
	if not c.combate_terminado:
		s.play(anim_idle())

# ------------------------------------------------------------------ Reclamo del Alma
func _reclamo_del_alma() -> void:
	_reclamo_pendiente = false
	_reclamo_hecho = true
	if c._inspiracion_restante > 0.0:
		c._resolver_inspiracion("")
	while c._evento_activo and not c.combate_terminado:
		await get_tree().process_frame
	if c.combate_terminado:
		return
	var s := sprite()
	c.hud.cartel("El Señor de las Tinieblas se alza\nEl abismo se cierne sobre ti")
	c.hud.mensaje("EL SEÑOR DE LAS TINIEBLAS SE ALZA, EL ABISMO SE CIERNE SOBRE TI")
	var t := create_tween()
	t.tween_property(s, "modulate", Color(1.8, 0.5, 1.4), 0.6)
	t.tween_property(s, "modulate", Color.WHITE, 0.6)
	await c._pausa(2.4)
	c.hud.ocultar_cartel()
	if c.combate_terminado:
		return
	var evento: Dictionary
	match camino:
		"bueno":
			evento = {"texto": "EL ABISMO SE CIERNE SOBRE TI", "por_defecto": "arriba",
				"opciones": {"arriba": {"texto": "IMPONERTE", "efectos": [["jefe", "imponerte"]]}}}
		"malo":
			evento = {"texto": "EL ABISMO SE CIERNE SOBRE TI", "por_defecto": "arriba",
				"opciones": {"arriba": {"texto": "DEVORARLO", "efectos": [["jefe", "devorarlo"]]}}}
		_:
			evento = {"texto": "EL SEÑOR NO TE CONSIDERA DIGNO DE RETARLO", "por_defecto": "izquierda",
				"opciones": {
					"izquierda": {"texto": "VOLVER Y POSEER MÁS", "efectos": [["jefe", "volver"]]},
					"derecha": {"texto": "TOMAR LA CORONA DE MALAKOR", "efectos": [["jefe", "corona"]]},
				}}
	await c._mostrar_evento(evento, DURACION_RECLAMO)

func _entrar_en_frenesi(texto: String) -> void:
	fase = 2
	_armar_kits()
	_poner_forma(forma)
	c.hud.ocultar_cartel()
	c.hud.cartel("¡FRENESÍ!")
	c.hud.mensaje(texto)
	c._numero_flotante(sprite(), "FRENESÍ", Color(1.0, 0.4, 0.5), 16)
	await c._pausa(1.4)
	c.hud.ocultar_cartel()

# Fin del combate sin vencerlo: "retirada" (volver al mapa) o un final.
func _terminar(texto: String, como: String) -> void:
	c.combate_terminado = true
	c.puede_actuar = false
	c.hud.cartel(texto)
	var t := create_tween()
	t.tween_property(sprite(), "modulate:a", 0.0, 1.2)
	await c._pausa(1.8)
	if como == "retirada":
		EstadoJuego.terminar_combate("retirada", c.jugador_hp)
	else:
		EstadoJuego.mostrar_final(como)
