class_name Jugador
extends CharacterBody2D
## Protagonista controlable en 8 direcciones con ajuste de velocidad sobre nieve,
## zona de interacción frontal (Area2D) y habilidad de auriculares (tecla Q).

signal interaccion_disponible_cambiada(hay_objetivo: bool, objetivo: Node)
signal auriculares_estado_cambiado(activo: bool, cooldown_restante: float)

@export_group("Movimiento")
@export var velocidad_normal: float = 165.0
@export var velocidad_nieve: float = 135.0
@export var en_terreno_nieve: bool = false

@export_group("Auriculares (Modo Concentración)")
@export var duracion_auriculares: float = 4.0
@export var cooldown_auriculares: float = 6.0
@export var radio_deteccion_pistas: float = 280.0

@export_group("Ambientación")
@export var distancia_zona_interaccion: float = 24.0
@export var mostrar_antorcha: bool = true

var ultima_direccion: Vector2 = Vector2.DOWN
var puede_moverse: bool = true
var auriculares_activos: bool = false
var _tiempo_auriculares: float = 0.0
var _tiempo_cooldown: float = 0.0
var _zonas_nieve_activas: int = 0
var _objetivo_actual: Node = null

@onready var zona_interaccion: Area2D = $ZonaInteraccion
@onready var colision_interaccion: CollisionShape2D = $ZonaInteraccion/CollisionShape2D
@onready var visual_cuerpo: Node2D = $VisualProtagonista
@onready var aura_auriculares: Node2D = $AuraAuriculares
@onready var antorcha_visual: Node2D = $AntorchaVisual
@onready var reproductor_auriculares: AudioStreamPlayer2D = $SonidoAuriculares


func _ready() -> void:
	add_to_group("jugador")
	if GameManager.es_nivel_con_nieve():
		en_terreno_nieve = true

	if aura_auriculares:
		aura_auriculares.visible = false

	if antorcha_visual:
		antorcha_visual.visible = mostrar_antorcha and not GameManager.es_nivel_con_nieve()

	if zona_interaccion:
		zona_interaccion.area_entered.connect(_on_zona_interaccion_cambio)
		zona_interaccion.area_exited.connect(_on_zona_interaccion_cambio)
		zona_interaccion.body_entered.connect(_on_zona_interaccion_cambio)
		zona_interaccion.body_exited.connect(_on_zona_interaccion_cambio)

	_actualizar_orientacion_interaccion()


func _physics_process(delta: float) -> void:
	_procesar_temporizadores_auriculares(delta)

	if not puede_moverse or not GameManager.juego_activo:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var direccion: Vector2 = Input.get_vector(
		"mover_izquierda",
		"mover_derecha",
		"mover_arriba",
		"mover_abajo"
	)

	if direccion != Vector2.ZERO:
		ultima_direccion = direccion.normalized()
		_actualizar_orientacion_interaccion()
		_actualizar_visual_direccion()

	var velocidad_actual: float = obtener_velocidad_actual()
	velocity = direccion * velocidad_actual
	move_and_slide()
	_actualizar_objetivo_cercano()


func _unhandled_input(event: InputEvent) -> void:
	if not puede_moverse or not GameManager.juego_activo:
		return

	if event.is_action_pressed("interactuar"):
		intentar_interactuar()
	elif event.is_action_pressed("usar_auriculares"):
		usar_auriculares()


func obtener_velocidad_actual() -> float:
	if en_terreno_nieve or _zonas_nieve_activas > 0:
		return velocidad_nieve
	return velocidad_normal


func establecer_terreno_nieve(activo: bool) -> void:
	en_terreno_nieve = activo


func registrar_zona_nieve(dentro: bool) -> void:
	_zonas_nieve_activas = maxi(0, _zonas_nieve_activas + (1 if dentro else -1))


func intentar_interactuar() -> void:
	var objetivo: Node = _obtener_mejor_interactuable()
	if objetivo != null and objetivo.has_method("interactuar"):
		objetivo.interactuar(self)


func usar_auriculares() -> void:
	if auriculares_activos:
		GameManager.mostrar_mensaje("Los auriculares ya están en Modo Concentración.")
		return

	if _tiempo_cooldown > 0.0:
		GameManager.mostrar_mensaje(
			"Auriculares recargando (%.1fs)." % _tiempo_cooldown
		)
		return

	auriculares_activos = true
	_tiempo_auriculares = duracion_auriculares
	_tiempo_cooldown = 0.0

	if aura_auriculares:
		aura_auriculares.visible = true

	if reproductor_auriculares and reproductor_auriculares.stream != null:
		reproductor_auriculares.play()

	GameManager.establecer_modo_auriculares(true)
	auriculares_estado_cambiado.emit(true, 0.0)
	GameManager.mostrar_mensaje("Modo Concentración activo: detectando frecuencias ocultas...")
	_notificar_pistas_ocultas(true)


func _desactivar_auriculares() -> void:
	auriculares_activos = false
	_tiempo_auriculares = 0.0
	_tiempo_cooldown = cooldown_auriculares

	if aura_auriculares:
		aura_auriculares.visible = false

	GameManager.establecer_modo_auriculares(false)
	_notificar_pistas_ocultas(false)
	auriculares_estado_cambiado.emit(false, _tiempo_cooldown)


func _procesar_temporizadores_auriculares(delta: float) -> void:
	if auriculares_activos:
		_tiempo_auriculares = maxf(0.0, _tiempo_auriculares - delta)
		if aura_auriculares:
			var pulso: float = 0.85 + 0.15 * sin(Time.get_ticks_msec() * 0.01)
			aura_auriculares.scale = Vector2.ONE * pulso
		if _tiempo_auriculares <= 0.0:
			_desactivar_auriculares()
	elif _tiempo_cooldown > 0.0:
		_tiempo_cooldown = maxf(0.0, _tiempo_cooldown - delta)
		auriculares_estado_cambiado.emit(false, _tiempo_cooldown)


func _notificar_pistas_ocultas(activo: bool) -> void:
	var pistas: Array[Node] = get_tree().get_nodes_in_group("pista_oculta")
	var mas_cercana: Node = null
	var menor_distancia: float = INF

	if activo:
		for nodo: Node in pistas:
			if nodo is Node2D:
				var distancia: float = global_position.distance_to((nodo as Node2D).global_position)
				if distancia <= radio_deteccion_pistas and _pista_tiene_eco(nodo) and distancia < menor_distancia:
					menor_distancia = distancia
					mas_cercana = nodo

	for nodo: Node in pistas:
		if not nodo.has_method("resaltar_pista"):
			continue
		if nodo is Node2D:
			var distancia: float = global_position.distance_to((nodo as Node2D).global_position)
			var dentro_de_rango: bool = activo and distancia <= radio_deteccion_pistas
			nodo.resaltar_pista(dentro_de_rango, dentro_de_rango and nodo == mas_cercana)
		else:
			nodo.resaltar_pista(activo, activo)


func _pista_tiene_eco(nodo: Node) -> bool:
	if "mensaje_auriculares" in nodo:
		return not String(nodo.get("mensaje_auriculares")).is_empty()
	if "texto_pista_auriculares" in nodo:
		return not String(nodo.get("texto_pista_auriculares")).is_empty()
	return false


func _actualizar_orientacion_interaccion() -> void:
	if zona_interaccion:
		zona_interaccion.position = ultima_direccion * distancia_zona_interaccion


func _actualizar_visual_direccion() -> void:
	if visual_cuerpo == null:
		return
	if absf(ultima_direccion.x) > 0.1:
		visual_cuerpo.scale.x = -1.0 if ultima_direccion.x < 0.0 else 1.0


func _obtener_mejor_interactuable() -> Node:
	if zona_interaccion == null:
		return null

	var candidatos: Array[Node] = []
	for area: Area2D in zona_interaccion.get_overlapping_areas():
		var candidato: Node = _resolver_nodo_interactuable(area)
		if candidato != null and not candidatos.has(candidato):
			candidatos.append(candidato)

	for cuerpo: Node2D in zona_interaccion.get_overlapping_bodies():
		if cuerpo == self:
			continue
		var candidato: Node = _resolver_nodo_interactuable(cuerpo)
		if candidato != null and not candidatos.has(candidato):
			candidatos.append(candidato)

	if candidatos.is_empty():
		return null

	var mejor: Node = null
	var mejor_distancia: float = INF
	for candidato: Node in candidatos:
		var pos: Vector2 = (candidato as Node2D).global_position if candidato is Node2D else global_position
		var dist: float = global_position.distance_squared_to(pos)
		if dist < mejor_distancia:
			mejor_distancia = dist
			mejor = candidato
	return mejor


func _resolver_nodo_interactuable(nodo: Node) -> Node:
	if nodo.has_method("interactuar"):
		return nodo
	var padre: Node = nodo.get_parent()
	if padre != null and padre.has_method("interactuar"):
		return padre
	return null


func _actualizar_objetivo_cercano() -> void:
	var nuevo_objetivo: Node = _obtener_mejor_interactuable()
	if nuevo_objetivo != _objetivo_actual:
		_objetivo_actual = nuevo_objetivo
		interaccion_disponible_cambiada.emit(_objetivo_actual != null, _objetivo_actual)


func _on_zona_interaccion_cambio(_nodo: Node) -> void:
	_actualizar_objetivo_cercano()
