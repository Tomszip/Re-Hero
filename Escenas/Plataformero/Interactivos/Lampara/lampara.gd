extends Area2D

var tipo_interaccion: String = "lampara"

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func interactuar(jugador) -> void:
	# Descansar en una lámpara la convierte en el punto donde se revive al caer.
	EstadoJuego.registrar_descanso(self)
	var menu = get_tree().get_first_node_in_group("menu_subida_nivel")
	if menu:
		menu.abrir(jugador)
		# Descansar revive a los enemigos vencidos (al cerrar el menú).
		if not menu.cerrado.is_connected(EstadoJuego.revivir_enemigos):
			menu.cerrado.connect(EstadoJuego.revivir_enemigos, CONNECT_ONE_SHOT)
	else:
		EstadoJuego.revivir_enemigos()

# Al lado de la lámpara curarse (K) es gratis para cualquier cuerpo y te deja la
# vida llena; eso cuenta como descansar: los enemigos vencidos reviven (menos los
# jefes y el cuerpo del caballero). Solo pasar por la lámpara no revive nada.
func _on_body_entered(body: Node2D) -> void:
	if "interactivo_cercano" in body:
		body.interactivo_cercano = self
	if "en_lampara" in body:
		body.en_lampara += 1

func _on_body_exited(body: Node2D) -> void:
	if "interactivo_cercano" in body and body.interactivo_cercano == self:
		body.interactivo_cercano = null
	if "en_lampara" in body:
		body.en_lampara = maxi(body.en_lampara - 1, 0)
