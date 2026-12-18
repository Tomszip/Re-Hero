extends RefCounted

# Pausa con Esc, inventario con Tab y teclas reasignables.

const NOMBRE := "Pausa, inventario y controles"

func correr(t) -> void:
	var mundo = await t.cargar_mundo()
	var j = t.jugador_quieto(mundo)
	var ej = t.estado()

	t.afirmar(ej.puede_pausar(), "en el plataformero se puede pausar")
	ej.abrir_pausa()
	await t.esperar(3)
	t.afirmar(t.paused and Engine.time_scale < 0.001, "la pausa congela el juego y el tiempo")
	t.afirmar(not ej.puede_pausar(), "no se abre una segunda pausa encima")
	ej.cerrar_pausa()
	await t.esperar(3)
	t.afirmar(not t.paused and Engine.time_scale == 1.0, "continuar devuelve el juego y el tiempo")

	j.estado_muerto = true
	t.afirmar(not ej.puede_pausar(), "con el héroe caído no se puede pausar")
	j.estado_muerto = false

	j.hp_actual = 40
	ej.agregar_objeto("pocion_vida")
	ej.abrir_inventario()
	await t.esperar(3)
	var inventario = null
	for n in t.root.get_children():
		if n.get_script() and n.get_script().resource_path.ends_with("menu_inventario.gd"):
			inventario = n
	t.afirmar(inventario != null and t.paused, "Tab abre el inventario y pausa")
	if inventario:
		inventario._usar("pocion_vida")
		t.iguales(j.hp_actual, 60, "beber una poción de vida fuera de combate cura 20")
		t.iguales(ej.cantidad_objeto("pocion_vida"), 0, "y la gasta")
		inventario._cerrar()
		await t.esperar(3)
	t.afirmar(not t.paused, "cerrar el inventario despausa")

	var saltar: int = ej.tecla_de("saltar")
	var curarse: int = ej.tecla_de("curarse")
	ej.cambiar_tecla("saltar", curarse)
	t.iguales(ej.tecla_de("saltar"), curarse, "se puede cambiar la tecla de una acción")
	t.iguales(ej.tecla_de("curarse"), saltar, "si la tecla ya era de otra acción, se intercambian")
	ej.restablecer_controles()
	t.iguales(ej.tecla_de("saltar"), saltar, "restablecer vuelve a las teclas originales")
