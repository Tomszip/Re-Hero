extends RefCounted

# Enemigos del plataformero: ubicación, detección, persecución, vuelta, disparo,
# alerta "!" y tregua al volver de un combate.

const NOMBRE := "Enemigos del plataformero"
const ESTADO_QUIETO := 0
const ESTADO_PERSIGUIENDO := 2
const ESTADO_EN_COMBATE := 5

func correr(t) -> void:
	var mundo = await t.cargar_mundo()
	var j = t.jugador_quieto(mundo)
	var ej = t.estado()
	var lista: Array = t.enemigos(mundo)
	t.afirmar(lista.size() >= 7, "hay enemigos en el mapa (%d)" % lista.size())

	for e in lista:
		var pantalla = t.pantalla_de(e)
		var nombre := "%s/%s" % [pantalla.name, e.name]
		mundo.mostrar_pantalla(pantalla.name)
		j.estado_muerto = false
		j.estado_herido = false            # el jugador está quieto: el golpe anterior no se termina solo
		j.hp_actual = j.hp_maximo
		j.global_position = e.global_position + Vector2(0, -400)
		await t.esperar(20)
		t.afirmar(e.is_on_floor(), "%s está apoyado en el piso" % nombre)
		e.zona_contacto.monitoring = false          # que no arranque un combate de verdad
		var inicio: Vector2 = e.global_position
		var lado := 1.0 if e.mira_a_la_derecha else -1.0
		if e.ataque_a_distancia:
			j.global_position = inicio + Vector2(lado * 90, 0)
			await t.esperar(3)
			t.afirmar(e._ve_al_jugador(), "%s ve al jugador delante suyo" % nombre)
			var vida_antes: int = j.hp_actual
			await t.esperar_segundos(4.0)
			t.afirmar(j.hp_actual < vida_antes, "%s le dispara y le saca vida" % nombre)
		else:
			j.global_position = Vector2(inicio.x + lado * (e.tamano_zona_deteccion.x / 2.0 - 8.0), inicio.y - 4)
			await t.esperar(60)
			t.afirmar(e.estado == ESTADO_PERSIGUIENDO or absf(e.global_position.x - inicio.x) > 5.0,
				"%s detecta al jugador y lo persigue" % nombre)
			t.afirmar(e.global_position.y <= inicio.y + 6.0, "%s no se cae de su plataforma" % nombre)
			j.global_position = inicio + Vector2(0, -400)
			await t.esperar(400)
			t.afirmar(e.estado == ESTADO_QUIETO and absf(e.global_position.x - inicio.x) < 1.0,
				"%s vuelve a su lugar al perderlo" % nombre)
		e.zona_contacto.monitoring = true

	# Alerta "!"
	var zombi = lista.filter(func(e): return not e.ataque_a_distancia)[0]
	mundo.mostrar_pantalla(t.pantalla_de(zombi).name)   # las pantallas ocultas no se procesan
	zombi._ultima_alerta = -10.0
	zombi.mostrar_alerta()
	var marca: Node = null
	for hijo in zombi.anim.get_children():
		if hijo is Label and hijo.text == "!":
			marca = hijo
	t.afirmar(marca != null, "al descubrir al jugador aparece un \"!\" sobre el enemigo")
	await t.esperar_segundos(1.5)
	t.afirmar(not is_instance_valid(marca), "el \"!\" se va solo")

	# Gracia tras un combate (2 s en que ningún enemigo puede empezar otro)
	j.global_position = zombi.global_position + Vector2(0, -400)
	await t.esperar(5)
	ej._dar_gracia()
	t.afirmar(not ej.puede_iniciar_combate(), "durante la gracia no se puede empezar un combate")
	zombi._al_tocar(j)
	t.afirmar(zombi.estado != ESTADO_EN_COMBATE, "durante la gracia un enemigo no te puede atacar")
	await t.esperar_segundos(ej.GRACIA_AL_VOLVER + 0.2)
	t.afirmar(ej.puede_iniciar_combate(), "la gracia termina sola")
