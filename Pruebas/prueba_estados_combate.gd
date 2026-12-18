extends RefCounted

# Efectos de estado del combate (sistema de estados de combate.gd), objetos usados
# en combate, íconos y que los kits usen claves válidas.

const NOMBRE := "Efectos de estado y objetos en combate"
const COMBATE := preload("res://Escenas/Combate/Combate.tscn")
const ICONOS := preload("res://Escenas/Combate/iconos_estados.gd")

func correr(t) -> void:
	var ej = t.estado()
	ej.nueva_partida()
	ej.kit_enemigo = "arana"
	var c = COMBATE.instantiate()
	t.root.add_child(c)
	await t.esperar(2)
	c.jugador_hp = 80
	c.enemigo_hp = c.enemigo_hp_max

	# Daño por turno: fracción de la vida máxima
	c._poner_estado(true, "veneno", 3)
	t.afirmar(c._tiene(true, "veneno"), "se puede envenenar al jugador")
	var antes: int = c.jugador_hp
	await c._danio_por_turno(true)
	t.iguales(c.jugador_hp, antes - maxi(1, int(c.jugador_hp_max * 0.05)), "el veneno quita 5% de la vida máxima al empezar el turno")
	c._bajar_estados(true)
	t.iguales(c.estados[true].get("veneno"), 2, "y le queda un turno menos")
	c.estados[true].clear()
	# La quemadura ya no hace daño por turno
	c._poner_estado(true, "quemadura", 3)
	antes = c.jugador_hp
	await c._danio_por_turno(true)
	t.iguales(c.jugador_hp, antes, "la quemadura no hace daño por turno")
	c.estados[true].clear()

	# Protegido: los golpes hacen la mitad
	c._poner_estado(true, "protegido", 2)
	var hp_antes: int = c.jugador_hp
	var golpe := {"nombre": "Prueba", "mult": 1.0}
	var sin_proteccion: int = c._calcular_danio(false, 1.0)
	c._impacto(false, golpe)
	var hecho: int = hp_antes - c.jugador_hp
	t.afirmar(hecho <= int(sin_proteccion * 0.5) + 1, "protegido: el golpe hace la mitad (%d de %d)" % [hecho, sin_proteccion])
	c.estados[true].clear()
	c.jugador_hp = 80

	# Inmunidad: los esqueletos no se envenenan
	var kit_esq := KitsCombate.kit("esqueleto")
	t.afirmar("veneno" in kit_esq.get("inmune", []), "el esqueleto es inmune al veneno")

	# Objetos desde las ranuras de combate
	ej.inventario = {"pocion_vida": 2, "pocion_furia": 1, "pergamino_fuego": 1, "pergamino_proteccion": 1}
	c._actualizar_consumibles()
	c.enfriamiento_consumible = {}   # sin esperar el enfriamiento de los objetos
	c._usar_consumible("pocion", 0)
	t.iguales(c.jugador_hp, mini(100, c.jugador_hp_max), "la poción de vida cura 20")
	t.iguales(ej.cantidad_objeto("pocion_vida"), 1, "y se gasta una del inventario")
	c._poner_estado(true, "veneno", 3)
	c._poner_estado(true, "sangrado", 3)
	c._poner_estado(true, "aturdido", 1)
	c.enfriamiento_consumible = {}   # sin esperar el enfriamiento de los objetos
	c._usar_consumible("pocion", 0)
	t.afirmar(not c._tiene(true, "veneno") and not c._tiene(true, "sangrado"), "la poción de vida saca el veneno y el sangrado")
	t.afirmar(c._tiene(true, "aturdido"), "pero no el aturdimiento")
	c.estados[true].clear()
	c.enfriamiento_consumible = {}
	c._usar_consumible("pocion", 2)
	t.afirmar(c._tiene(true, "furia"), "la poción de furia te pone en Furia")
	c.estados[true].clear()
	var vida_enemigo: int = c.enemigo_hp
	c.enfriamiento_consumible = {}   # sin esperar el enfriamiento de los objetos
	c._usar_consumible("pergamino", 0)
	t.afirmar(c.enemigo_hp < vida_enemigo, "el pergamino de fuego le saca vida al enemigo")
	t.afirmar(c._tiene(false, "quemadura"), "y lo deja quemado")
	c.enfriamiento_consumible = {}   # sin esperar el enfriamiento de los objetos
	c._usar_consumible("pergamino", 2)
	t.afirmar(c._tiene(true, "protegido"), "el pergamino de protección te deja protegido")
	c.enfriamiento_consumible = {}   # sin esperar el enfriamiento de los objetos
	c._usar_consumible("pergamino", 0)
	t.iguales(ej.cantidad_objeto("pergamino_fuego"), 0, "sin pergaminos no se gasta nada")

	# Íconos
	for id in ICONOS.FORMA:
		var tex: Texture2D = ICONOS.icono(id)
		t.afirmar(tex != null and tex.get_width() == 12, "ícono de %s dibujado (12x12)" % id)

	# Kits: las claves de efectos son válidas
	var validas := ["aturde", "veneno", "sangrado", "quemadura", "debilidad", "vulnerable"]
	for nombre in ["caballero", "zombi", "esqueleto", "guerrero", "arana"]:
		for h in KitsCombate.kit(nombre)["habilidades"]:
			for clave in h:
				if clave in validas:
					t.afirmar(clave in validas and int(h[clave]) > 0, "%s/%s: %s con turnos" % [nombre, h["nombre"], clave])

	c.combate_terminado = true
	c.queue_free()
	await t.esperar(2)
