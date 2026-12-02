class_name PuertaSalida
extends StaticBody2D
## Puerta o reja de salida de cada nivel. Valida llave requerida (consumiéndola)
## y/o código numérico de seguridad antes de abrir y avanzar de nivel.

signal puerta_abierta_senal()
signal puerta_bloqueada(motivo: String)
signal codigo_incorrecto()

@export_group("Requisitos de Apertura")
@export var llave_requerida: String = ""
@export var codigo_requerido: String = ""
@export var consumir_llave_al_abrir: bool = true
@export var titulo_panel: String = "Panel de Seguridad"

## Alias de compatibilidad para consultar/asignar el código correcto de la salida.
var codigo_correcto: String:
	get:
		return codigo_requerido
	set(valor):
		codigo_requerido = valor

@export_group("Transición")
@export var auto_avanzar_nivel: bool = true
@export var nivel_destino: int = 0
@export var retardo_transicion: float = 0.8

@export_group("Apariencia")
@export var color_cerrada: Color = Color(0.45, 0.12, 0.16, 1.0)
@export var color_desbloqueada: Color = Color(0.7, 0.52, 0.18, 1.0)
@export var color_abierta: Color = Color(0.18, 0.55, 0.32, 1.0)

var cerradura_desbloqueada: bool = false
var codigo_validado: bool = false
var puerta_abierta: bool = false

var _panel_codigo_capa: CanvasLayer = null
var _pantalla_codigo: Label = null
var _codigo_actual: String = ""
var _jugador_activo: Node = null

@onready var colision_fisica: CollisionShape2D = $CollisionShape2D
@onready var zona_interaccion: Area2D = $ZonaPuerta
@onready var visual_puerta: ColorRect = $VisualPuerta
@onready var etiqueta_interaccion: Label = $EtiquetaInteraccion


func _ready() -> void:
	add_to_group("interactuable")
	cerradura_desbloqueada = llave_requerida.is_empty()
	codigo_validado = codigo_requerido.is_empty()

	if zona_interaccion:
		zona_interaccion.area_entered.connect(_on_zona_area_entered)
		zona_interaccion.area_exited.connect(_on_zona_area_exited)

	if etiqueta_interaccion:
		etiqueta_interaccion.visible = false

	_actualizar_visual()


func interactuar(jugador: Node) -> void:
	if puerta_abierta:
		return

	_jugador_activo = jugador

	if not cerradura_desbloqueada and not llave_requerida.is_empty():
		if GameManager.tiene_objeto(llave_requerida):
			if consumir_llave_al_abrir:
				GameManager.consumir_objeto(llave_requerida)
			cerradura_desbloqueada = true
			_actualizar_visual()

			if codigo_requerido.is_empty():
				abrir_puerta()
				return

			GameManager.mostrar_mensaje(
				"Llave usada con éxito. Ingresa el código de %d dígitos." % codigo_requerido.length()
			)
		else:
			var nombre_llave: String = GameManager.obtener_nombre_objeto(llave_requerida)
			GameManager.mostrar_mensaje("La salida está cerrada. Necesitas: %s." % nombre_llave)
			puerta_bloqueada.emit("falta_llave")
			return

	if not codigo_validado and not codigo_requerido.is_empty():
		_abrir_panel_codigo()
	else:
		abrir_puerta()


func validar_codigo(codigo_ingresado: String) -> bool:
	if codigo_ingresado == codigo_requerido:
		codigo_validado = true
		_cerrar_panel_codigo()
		abrir_puerta()
		return true

	codigo_incorrecto.emit()
	GameManager.mostrar_mensaje("Código incorrecto. Revisa las pistas de la habitación.")
	return false


func abrir_puerta() -> void:
	if puerta_abierta:
		return

	puerta_abierta = true
	_actualizar_visual()

	if colision_fisica:
		colision_fisica.set_deferred("disabled", true)
	if etiqueta_interaccion:
		etiqueta_interaccion.visible = false

	GameManager.mostrar_mensaje("¡Salida desbloqueada!")
	puerta_abierta_senal.emit()

	if auto_avanzar_nivel:
		await get_tree().create_timer(retardo_transicion).timeout
		if not is_inside_tree():
			return
		if nivel_destino > 0:
			GameManager.completar_nivel(false)
			GameManager.cargar_nivel(nivel_destino)
		else:
			GameManager.completar_nivel(true)


func _actualizar_visual() -> void:
	if visual_puerta == null:
		return

	if puerta_abierta:
		visual_puerta.color = color_abierta
	elif cerradura_desbloqueada:
		visual_puerta.color = color_desbloqueada
	else:
		visual_puerta.color = color_cerrada


func _abrir_panel_codigo() -> void:
	if _panel_codigo_capa != null:
		return

	if _jugador_activo != null and "puede_moverse" in _jugador_activo:
		_jugador_activo.set("puede_moverse", false)

	_codigo_actual = ""
	_panel_codigo_capa = CanvasLayer.new()
	_panel_codigo_capa.layer = 20
	_panel_codigo_capa.process_mode = Node.PROCESS_MODE_ALWAYS

	var fondo := ColorRect.new()
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.color = Color(0.03, 0.02, 0.05, 0.72)
	_panel_codigo_capa.add_child(fondo)

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel_codigo_capa.add_child(centro)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(280, 340)
	centro.add_child(panel)

	var margen := MarginContainer.new()
	margen.add_theme_constant_override("margin_left", 16)
	margen.add_theme_constant_override("margin_right", 16)
	margen.add_theme_constant_override("margin_top", 16)
	margen.add_theme_constant_override("margin_bottom", 16)
	panel.add_child(margen)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margen.add_child(vbox)

	var titulo := Label.new()
	titulo.text = titulo_panel
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(titulo)

	_pantalla_codigo = Label.new()
	_pantalla_codigo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pantalla_codigo.add_theme_font_size_override("font_size", 24)
	_actualizar_pantalla_codigo()
	vbox.add_child(_pantalla_codigo)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	vbox.add_child(grid)

	var teclas: Array[String] = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "C", "0", "OK"]
	for t: String in teclas:
		var boton := Button.new()
		boton.text = t
		boton.custom_minimum_size = Vector2(72, 42)
		boton.pressed.connect(_on_tecla_panel.bind(t))
		grid.add_child(boton)

	var boton_cerrar := Button.new()
	boton_cerrar.text = "Cerrar"
	boton_cerrar.pressed.connect(_cerrar_panel_codigo)
	vbox.add_child(boton_cerrar)

	add_child(_panel_codigo_capa)


func _unhandled_key_input(event: InputEvent) -> void:
	if _panel_codigo_capa == null or not event.is_pressed() or event.is_echo():
		return

	if event is InputEventKey:
		var key_event: InputEventKey = event as InputEventKey
		var keycode: Key = key_event.keycode
		if keycode == KEY_ESCAPE:
			_cerrar_panel_codigo()
			get_viewport().set_input_as_handled()
		elif keycode == KEY_BACKSPACE:
			if not _codigo_actual.is_empty():
				_codigo_actual = _codigo_actual.substr(0, _codigo_actual.length() - 1)
				_actualizar_pantalla_codigo()
			get_viewport().set_input_as_handled()
		elif keycode == KEY_ENTER or keycode == KEY_KP_ENTER:
			_on_tecla_panel("OK")
			get_viewport().set_input_as_handled()
		elif keycode >= KEY_0 and keycode <= KEY_9:
			_on_tecla_panel(str(keycode - KEY_0))
			get_viewport().set_input_as_handled()
		elif keycode >= KEY_KP_0 and keycode <= KEY_KP_9:
			_on_tecla_panel(str(keycode - KEY_KP_0))
			get_viewport().set_input_as_handled()


func _on_tecla_panel(tecla: String) -> void:
	match tecla:
		"C":
			_codigo_actual = ""
			_actualizar_pantalla_codigo()
		"OK":
			if not validar_codigo(_codigo_actual):
				_codigo_actual = ""
				_actualizar_pantalla_codigo()
		_:
			if _codigo_actual.length() < codigo_requerido.length():
				_codigo_actual += tecla
				_actualizar_pantalla_codigo()


func _actualizar_pantalla_codigo() -> void:
	if _pantalla_codigo == null:
		return
	var longitud: int = maxi(1, codigo_requerido.length())
	var mostrado: String = _codigo_actual
	while mostrado.length() < longitud:
		mostrado += "_"
	_pantalla_codigo.text = mostrado


func _cerrar_panel_codigo() -> void:
	if _panel_codigo_capa != null:
		_panel_codigo_capa.queue_free()
		_panel_codigo_capa = null
		_pantalla_codigo = null

	if _jugador_activo != null and is_instance_valid(_jugador_activo) and "puede_moverse" in _jugador_activo:
		_jugador_activo.set("puede_moverse", true)


func _on_zona_area_entered(area: Area2D) -> void:
	if not puerta_abierta and area.name == "ZonaInteraccion" and etiqueta_interaccion:
		etiqueta_interaccion.visible = true


func _on_zona_area_exited(area: Area2D) -> void:
	if area.name == "ZonaInteraccion" and etiqueta_interaccion:
		etiqueta_interaccion.visible = false
