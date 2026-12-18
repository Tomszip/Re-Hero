extends RefCounted

# Inventario de consumibles (EstadoJuego) y catálogo de objetos (objetos.gd).

const NOMBRE := "Inventario y objetos"
const OBJETOS := preload("res://Escenas/Objetos/objetos.gd")

func correr(t) -> void:
	var ej = t.estado()
	ej.nueva_partida()
	t.iguales(ej.inventario.size(), 0, "una partida nueva arranca sin objetos")

	t.iguales(ej.agregar_objeto("pocion_vida", 12), OBJETOS.MAXIMO_POR_OBJETO, "agregar 12 pociones sólo suma hasta el máximo")
	t.iguales(ej.cantidad_objeto("pocion_vida"), 9, "se puede llevar hasta 9 de cada objeto")
	t.iguales(ej.agregar_objeto("pocion_vida"), 0, "con el máximo lleno no entra ninguna más")

	t.iguales(ej.usar_objeto("pocion_vida"), {"cura": 20, "limpia": ["veneno", "sangrado"]}, "usar una poción de vida devuelve su efecto")
	t.iguales(ej.cantidad_objeto("pocion_vida"), 8, "usar un objeto lo descuenta")
	t.iguales(ej.usar_objeto("antidoto"), {}, "usar un objeto que no se tiene devuelve {}")

	ej.agregar_objeto("pergamino_fuego")
	var fuego: Dictionary = ej.usar_objeto("pergamino_fuego")
	t.iguales(fuego.get("estado"), "quemadura", "el pergamino de fuego deja quemadura")
	t.iguales(fuego.get("danio"), 20, "sin Inteligencia el pergamino hace su daño base")
	t.iguales(OBJETOS.dato("pergamino_fuego").efecto.danio, 20, "usar el objeto no cambia el catálogo")

	t.iguales(OBJETOS.todos().size(), 6, "hay 6 objetos (3 pociones y 3 pergaminos)")
	var con_icono := OBJETOS.todos().all(func(id): return OBJETOS.icono(id) != null)
	t.afirmar(con_icono, "todos los objetos tienen ícono")

	# Slix: precios según la confianza
	for caso in [[0, 1.0, 25], [3, 0.8, 20], [6, 0.6, 15]]:
		ej.confianza_slix = caso[0]
		t.cerca(ej.descuento_slix(), caso[1], "con %d compras Slix cobra x%s" % [caso[0], caso[1]])
		t.iguales(ej.precio_slix("pocion_vida"), caso[2], "con %d compras la poción de vida cuesta %d" % [caso[0], caso[2]])
	ej.nueva_partida()
	t.iguales(ej.confianza_slix, 0, "la confianza de Slix vuelve a 0 en una partida nueva")
