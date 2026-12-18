extends RefCounted

# Rework de habilidades (2026-12-18): básico aparte + 3 habilidades por cuerpo, estados
# nuevos (Frenesí, Contraataque, Débil, Vulnerable, Muro, Sentido, Tónico), la quemadura
# que rompe defensas, las reducciones multiplicadas con tope y las pasivas.

const NOMBRE := "Habilidades y estados (rework)"
const COMBATE := preload("res://Escenas/Combate/Combate.tscn")
const CUERPOS := ["caballero", "zombi", "esqueleto", "guerrero", "arana"]

func correr(t) -> void:
	var ej = t.estado()
	ej.nueva_partida()

	# Cada cuerpo: un básico (habilidad 0) y 3 habilidades.
	for nombre in CUERPOS:
		var k: Dictionary = KitsCombate.kit(nombre)
		t.iguales(k["habilidades"].size(), 4, "%s tiene básico + 3 habilidades" % nombre)
		t.iguales(k["habilidades"][0]["mult"], 1.0, "%s: el básico pega x1" % nombre)
	t.afirmar("aturdido" in KitsCombate.kit("guerrero")["inmune"], "el guerrero es inmune al aturdimiento")

	var c = await _combate(t, ej, "guerrero")
	c.bonus_armadura = 0
	var golpe := {"nombre": "Prueba", "mult": 1.0}
	var crudo: int = c._calcular_danio(true, 1.0)

	# Coraza del guerrero (20%).
	c.enemigo_hp = c.enemigo_hp_max
	c._impacto(true, golpe)
	t.iguales(c.enemigo_hp_max - c.enemigo_hp, int(crudo * 0.8), "la Coraza del guerrero le saca 20%")

	# Muro de Hierro + Coraza + Débil: se multiplican (0.8 x 0.4 x 0.7 = 0.224).
	c.enemigo_hp = c.enemigo_hp_max
	c._poner_estado(false, "muro", 2)
	c._poner_estado(true, "debilidad", 2)
	c._impacto(true, golpe)
	t.iguales(c.enemigo_hp_max - c.enemigo_hp, int(crudo * 0.8 * 0.4 * 0.7), "las reducciones se multiplican")
	# Con Protegido encima llega al tope: 90%.
	c.enemigo_hp = c.enemigo_hp_max
	c._poner_estado(false, "protegido", 2)
	c._impacto(true, {"nombre": "Fuerte", "mult": 3.0})
	t.iguales(c.enemigo_hp_max - c.enemigo_hp, int(c._calcular_danio(true, 3.0) * 0.1), "nunca se reduce más del 90%")
	# Quemado: no le sirve ninguna defensa (solo queda la Debilidad del que pega).
	c.enemigo_hp = c.enemigo_hp_max
	c._poner_estado(false, "quemadura", 3)
	c._impacto(true, golpe)
	t.iguales(c.enemigo_hp_max - c.enemigo_hp, int(crudo * 0.7), "quemado: se le caen coraza, muro y protegido")
	c.estados[true].clear()
	c.estados[false].clear()
	# Quemado: las curaciones rinden la mitad.
	c.enemigo_hp = 50
	c._poner_estado(false, "quemadura", 3)
	c._curar(false, 20)
	t.iguales(c.enemigo_hp, 60, "quemado: se cura la mitad")
	c.estados[false].clear()
	# Vulnerable: +30%.
	c.enemigo_hp = c.enemigo_hp_max
	c._poner_estado(false, "vulnerable", 2)
	c._impacto(true, golpe)
	t.iguales(c.enemigo_hp_max - c.enemigo_hp, int(crudo * 0.8 * 1.3), "Vulnerable recibe 30% más")
	c.estados[false].clear()
	# Inmune al aturdimiento.
	c._poner_estado(false, "aturdido", 1)
	t.afirmar(not c._tiene(false, "aturdido"), "al guerrero no se lo puede aturdir")
	# Frenesí y Furia.
	t.iguales(c._calcular_danio(true, 1.0), crudo, "sin buffs")
	c._poner_estado(true, "frenesi", 2)
	t.iguales(c._calcular_danio(true, 1.0), int(crudo * 1.4), "Frenesí: +40% de daño")
	c.estados[true].clear()
	c._poner_estado(true, "furia", 2)
	t.iguales(c._calcular_danio(true, 1.0), int(crudo * 1.3), "Furia: +30% de daño")
	c.estados[true].clear()
	await _cerrar(t, c)

	# Contraataque: para el golpe y responde.
	c = await _combate(t, ej, "esqueleto")
	c._poner_estado(false, "contraataque", 2)
	var hp_esq: int = c.enemigo_hp
	var hp_j: int = c.jugador_hp
	c._impacto(true, golpe)
	t.iguales(c.enemigo_hp, hp_esq, "Contraataque: el golpe no le hace nada")
	await t.esperar_segundos(1.0)
	t.afirmar(c.jugador_hp < hp_j, "y te devuelve un básico")
	await _cerrar(t, c)

	# Araña: Colmillos pega el doble si está envenenado (y el veneno sigue).
	c = await _combate(t, ej, "zombi")
	var colmillos: Dictionary = KitsCombate.kit("arana")["habilidades"][2]
	c._poner_estado(false, "veneno", 4)
	c.enemigo_hp = c.enemigo_hp_max
	c._impacto(true, colmillos)
	t.iguales(c.enemigo_hp_max - c.enemigo_hp, c._calcular_danio(true, 1.6), "Colmillos envenenado: x1.6 (el doble)")
	t.afirmar(c._tiene(false, "veneno"), "y el veneno sigue")
	# Embestida del zombi: sin daño pero aturde.
	var embestida: Dictionary = KitsCombate.kit("zombi")["habilidades"][2]
	c.enemigo_hp = c.enemigo_hp_max
	c._impacto(true, embestida)
	t.iguales(c.enemigo_hp, c.enemigo_hp_max, "Embestida no hace daño")
	t.afirmar(c._tiene(false, "aturdido"), "pero aturde")
	c.estados[false].clear()
	# Mordisco: cura 15% de la vida máxima.
	c.jugador_hp = 40
	c._impacto(true, KitsCombate.kit("zombi")["habilidades"][3])
	t.iguales(c.jugador_hp, 40 + int(c.jugador_hp_max * 0.15), "Mordisco cura 15% de la vida máxima")
	# Tónico: los enfriamientos corren más rápido.
	c.enfriamiento[true][1] = 3.0
	c._poner_estado(true, "tonico", 5)
	c._process(1.0)
	t.cerca(c.enfriamiento[true][1], 1.75, "Tónico: 1 s recarga 1.25 s", 0.01)
	c.estados[true].clear()
	await _cerrar(t, c)

	# Zombi: la armadura le da vida.
	ej.poseido = true
	ej.kit_poseido = "zombi"
	t.afirmar(ej.armadura_da_vida(), "el zombi convierte armadura en vida")
	t.iguales(ej.vida_por_armadura(10, 10), 100, "armadura 10 y Resistencia 10: +100 de vida")
	ej.kit_poseido = "guerrero"
	t.afirmar(not ej.armadura_da_vida(), "el guerrero no")
	ej.poseido = false
	ej.kit_poseido = ""

	# Partidas viejas: el antídoto y la poción mayor pasan a los objetos nuevos.
	ej.inventario = {}
	ej._cargar_inventario({"antidoto": 2, "pocion_vida_mayor": 1})
	t.iguales(ej.cantidad_objeto("pocion_furia"), 2, "antídoto viejo -> poción de furia")
	t.iguales(ej.cantidad_objeto("tonico_poder"), 1, "poción mayor vieja -> tónico de poder")

func _combate(t, ej, enemigo: String):
	ej.kit_enemigo = enemigo
	var c = COMBATE.instantiate()
	t.root.add_child(c)
	await t.esperar(2)
	c.combate_terminado = false
	return c

func _cerrar(t, c) -> void:
	c.combate_terminado = true
	c.queue_free()
	await t.esperar(2)
