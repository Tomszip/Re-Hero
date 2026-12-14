extends RefCounted

# Efectos de estado del combate (estados_combate.gd) y su uso en los kits.

const NOMBRE := "Efectos de estado en combate"
const ESTADOS := preload("res://Escenas/Combate/estados_combate.gd")
const COMBATE_FALSO := preload("res://Pruebas/combate_falso.gd")

func correr(t) -> void:
	var c = COMBATE_FALSO.new()
	t.root.add_child(c)
	var e = ESTADOS.new()

	e.aplicar(true, "veneno", 3)
	t.afirmar(e.tiene(true, "veneno"), "se puede envenenar al jugador")
	await e.empezar_turno(c, true)
	t.iguales(c.jugador_hp, 96, "el veneno quita 4 al empezar el turno")
	t.iguales(e.activos[true].get("veneno"), 2, "y le queda un turno menos")
	await e.empezar_turno(c, true)
	await e.empezar_turno(c, true)
	t.iguales(c.jugador_hp, 88, "en total el veneno quita 12 en 3 turnos")
	t.afirmar(not e.tiene(true, "veneno"), "después de 3 turnos se va")

	e.aplicar(false, "aturdido", 1)
	t.afirmar(await e.empezar_turno(c, false), "aturdido: el que juega pierde su ventana")
	t.afirmar(not await e.empezar_turno(c, false), "el aturdimiento dura un solo turno")

	e.aplicar(true, "protegido", 1)
	t.iguales(e.modificar_danio(true, 20), 10, "protegido: el golpe hace la mitad")
	t.iguales(e.modificar_danio(false, 20), 20, "al rival sin protección le pega entero")

	e.aplicar(true, "sangrado", 3)
	e.aplicar(true, "quemadura", 2)
	e.quitar_negativos(true)
	t.afirmar(not e.tiene(true, "sangrado") and not e.tiene(true, "quemadura"), "el antídoto saca sangrado y quemadura")
	t.afirmar(e.tiene(true, "protegido"), "pero deja la protección")

	e.aplicar(true, "veneno", 1)
	e.aplicar(true, "veneno", 3)
	e.aplicar(true, "veneno", 2)
	t.iguales(e.activos[true]["veneno"], 3, "reaplicar un efecto deja la duración más larga, no se suma")

	var golpe := {"nombre": "X", "aplica": {"estado": "sangrado", "turnos": 3, "prob": 1.0}}
	e.al_golpear(c, false, golpe, 10)
	t.afirmar(e.tiene(false, "sangrado"), "una habilidad con \"aplica\" deja su efecto al pegar")
	var e2 = ESTADOS.new()
	e2.al_golpear(c, false, golpe, 0)
	t.afirmar(not e2.tiene(false, "sangrado"), "si el golpe no hizo daño (esquiva) no deja efecto")

	c.enemigo_hp = 100
	var e3 = ESTADOS.new()
	await e3.aplicar_efecto_objeto(c, {"danio": 20, "estado": "quemadura", "turnos": 3})
	t.iguales(c.enemigo_hp, 80, "el pergamino de fuego hace 20 de daño")
	t.iguales(e3.activos[false].get("quemadura"), 3, "y deja quemadura 3 turnos")
	c.jugador_hp = 50
	await e3.aplicar_efecto_objeto(c, {"cura": 30})
	t.iguales(c.jugador_hp, 80, "la poción de vida cura 30")
	await e3.aplicar_efecto_objeto(c, {"reduccion_danio": 0.5, "turnos": 1})
	t.afirmar(e3.tiene(true, "protegido"), "el pergamino de protección protege al jugador")

	c.enemigo_hp = 3
	var e4 = ESTADOS.new()
	e4.aplicar(false, "quemadura", 3)
	await e4.empezar_turno(c, false)
	t.afirmar(c.combate_terminado, "un efecto puede terminar el combate si deja al rival en 0")

	var iconos_ok := ESTADOS.DATOS.keys().all(func(id):
		var tex: Texture2D = ESTADOS.icono(id)
		return tex != null and tex.get_size() == Vector2(12, 12))
	t.afirmar(iconos_ok, "cada efecto tiene su ícono de 12x12")

	var validos := true
	for nombre in KitsCombate.KITS:
		for h in KitsCombate.KITS[nombre]["habilidades"]:
			if h.has("aplica") and not ESTADOS.DATOS.has(h["aplica"]["estado"]):
				validos = false
	t.afirmar(validos, "los efectos que nombran los kits existen")
	t.iguales(KitsCombate.kit("arana")["habilidades"][1]["aplica"]["estado"], "veneno", "la Red Venenosa de la araña envenena")
	c.queue_free()
