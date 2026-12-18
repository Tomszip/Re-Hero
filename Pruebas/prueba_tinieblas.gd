extends RefCounted

# Señor de las Tinieblas (jefe final): puntos por habilidad, enfriamientos extra, escala con
# los cuerpos poseídos, formas, una pasiva a la vez (la de su forma) y el Reclamo del Alma a la mitad.

const NOMBRE := "Señor de las Tinieblas"
const COMBATE := preload("res://Escenas/Combate/Combate.tscn")
const JEFE := preload("res://Escenas/Combate/Tinieblas/jefe_tinieblas.gd")

func correr(t) -> void:
	var ej = t.estado()

	# Puntos: 3 aturden, 2 hacen algo más que pegar, 1 solo pegan.
	var costos := {"Golpe Ráfaga": 1, "Doble Tajo": 1, "Colmillos": 1, "Estocada": 2, "Zarpazo": 2,
		"Mordisco": 2, "Telaraña Venenosa": 2, "Espadas Cruzadas": 2, "Barrido de Escudo": 3,
		"Embestida": 3, "Escudazo": 3, "Muro de Hierro": 2, "Curación": 2}
	var extras := {"Golpe Ráfaga": 10.0, "Estocada": 10.0, "Escudazo": 16.0, "Muro de Hierro": 12.0,
		"Curación": 12.0, "Espadas Cruzadas": 12.0, "Embestida": 16.0}
	for cuerpo in ["caballero", "zombi", "esqueleto", "guerrero", "arana"]:
		for h in KitsCombate.kit(cuerpo)["habilidades"]:
			if costos.has(h["nombre"]):
				t.iguales(JEFE.costo(h), costos[h["nombre"]], "cuesta %d puntos: %s" % [costos[h["nombre"]], h["nombre"]])
			if extras.has(h["nombre"]):
				t.iguales(JEFE.extra_enfriamiento(h), extras[h["nombre"]], "+%d s de enfriamiento: %s" % [extras[h["nombre"]], h["nombre"]])

	# Sin cuerpos: 900 de vida, 15 de daño, solo el caballero y camino bueno.
	ej.nueva_partida()
	var c = await _combate(t, ej)
	t.iguales(c.enemigo_hp_max, 900, "sin cuerpos tiene 900 de vida")
	t.iguales(c.kit_enemigo["danio_base"], 15, "sin cuerpos pega con base 15")
	t.iguales(c.jefe.formas, ["caballero"], "sin cuerpos solo tiene la forma de caballero")
	t.iguales(c.jefe.camino, "bueno", "0 cuerpos: camino bueno")
	await _cerrar(t, c)

	# Dos cuerpos: neutral, 1200 de vida, 17 de daño, 3 formas.
	ej.nueva_partida()
	ej.registrar_posesion("zombi")
	ej.registrar_posesion("guerrero")
	c = await _combate(t, ej)
	var j = c.jefe
	t.iguales(c.enemigo_hp_max, 1200, "con 2 cuerpos tiene 900 + 300 de vida")
	t.iguales(c.kit_enemigo["danio_base"], 17, "con 2 cuerpos pega con base 17")
	t.iguales(j.formas, ["caballero", "zombi", "guerrero"], "toma las formas de los cuerpos poseídos")
	t.iguales(j.camino, "neutral", "1 a 3 cuerpos: camino neutral")
	# Pasiva solo en su forma.
	j._poner_forma("guerrero")
	t.afirmar("aturdido" in c.kit_enemigo.get("inmune", []) and c.kit_enemigo.get("coraza", 0.0) > 0.0, "en forma de guerrero tiene su coraza e inmunidades")
	j._poner_forma("caballero")
	t.afirmar(c.kit_enemigo.get("inmune", []).is_empty() and c.kit_enemigo.get("coraza", 0.0) == 0.0, "en forma de caballero no tiene la pasiva del guerrero")
	t.cerca(c.kit_enemigo["habilidades"][1]["cooldown"], KitsCombate.kit("caballero")["habilidades"][1]["cooldown"] + 10.0, "sus habilidades tardan 10 s más")
	# Los enfriamientos de cada forma se guardan al cambiar.
	j._poner_forma("zombi")
	c.enfriamiento[false][1] = 5.0
	j._poner_forma("caballero")
	j._poner_forma("zombi")
	t.afirmar(c.enfriamiento[false][1] > 4.0, "el enfriamiento de una forma sigue al volver a ella")
	# El Mordisco del jefe cura la cuarta parte (15% → 3,75% de su vida).
	j._poner_forma("zombi")
	t.cerca(c.kit_enemigo["habilidades"][3]["cura_pct"], 0.0375, "el Mordisco del jefe cura 3,75%")
	# Aturdimientos: necesita un turno suyo entero en el medio.
	var escudazo: Dictionary = j._kits["guerrero"]["habilidades"][2]
	j._turno = 5
	j._ultimo_aturdimiento = 5
	t.afirmar(not j._puede_aturdir(escudazo), "no aturde dos turnos seguidos")
	j._turno = 7
	t.afirmar(j._puede_aturdir(escudazo), "aturde de nuevo después de un turno entero")
	# Rombo: 3 puntos y como mucho uno cada 2 turnos.
	j._ultimo_evento = 6
	t.afirmar(not j._puede_evento(4), "no repite el rombo al turno siguiente")
	t.afirmar(not j._puede_evento(2), "el rombo necesita 3 puntos")
	j._turno = 8
	t.afirmar(j._puede_evento(3), "rombo disponible cada 2 turnos con 3 puntos")
	# A la mitad no baja más: queda pendiente el Reclamo del Alma.
	c.danio_directo(false, 900, "")
	t.iguales(c.enemigo_hp, 600, "en la primera fase no baja de la mitad")
	t.afirmar(j._reclamo_pendiente and not c.combate_terminado, "a la mitad queda pendiente el Reclamo del Alma")
	await _cerrar(t, c)

	# Cuatro cuerpos: camino malo; en frenesí tiene todas las pasivas juntas.
	ej.nueva_partida()
	for k in ["zombi", "esqueleto", "guerrero", "arana"]:
		ej.registrar_posesion(k)
	c = await _combate(t, ej)
	j = c.jefe
	t.iguales(j.camino, "malo", "4 cuerpos: camino malo")
	t.iguales(c.enemigo_hp_max, 1500, "con 4 cuerpos tiene 1500 de vida")
	await j._entrar_en_frenesi("")
	j._poner_forma("arana")
	t.afirmar(c.kit_enemigo.get("inmune", []).is_empty() and c.kit_enemigo.get("coraza", 0.0) == 0.0, "en frenesí también tiene solo la pasiva de su forma (la araña, ninguna)")
	j._poner_forma("guerrero")
	t.afirmar("aturdido" in c.kit_enemigo["inmune"] and c.kit_enemigo["coraza"] > 0.0, "en frenesí, en forma de guerrero, tiene la coraza del guerrero")
	j.al_morir()
	t.iguales(ej.final_pendiente, "malo", "vencerlo por el camino malo da el final malo")
	ej.final_pendiente = ""
	await _cerrar(t, c)
	ej.nueva_partida()

func _combate(t, ej):
	ej.kit_enemigo = "tinieblas"
	ej.frames_combate_enemigo = load("res://Escenas/Combate/Tinieblas/caballero_corrupto_frames.tres")
	var c = COMBATE.instantiate()
	t.root.add_child(c)
	await t.esperar(2)
	return c

func _cerrar(t, c) -> void:
	c.combate_terminado = true
	c.queue_free()
	await t.esperar(2)
