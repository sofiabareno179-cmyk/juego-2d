class_name HudController
extends CanvasLayer
## Controlador del HUD principal: reloj superior, estado de auriculares,
## inventario visual inferior, cuadro de mensajes/diálogos y aviso de tiempo agotado.

@export var duracion_mensaje: float = 4.5
@export var maximo_slots_visibles: int = 6
@export var umbral_tiempo_critico: float = 30.0

const COLORES_OBJETOS: Dictionary = {
	"mitad_llave_a": Color(0.85, 0.72, 0.3, 1.0),
	"mitad_llave_b": Color(0.75, 0.58, 0.25, 1.0),
	"llave_hierro_vampirica": Color(0.85, 0.2, 0.25, 1.0),
	"tijeras_jardin": Color(0.72, 0.8, 0.88, 1.0),
	"llave_invernadero": Color(0.35, 0.82, 0.52, 1.0),
	"medallon_sangre": Color(0.78, 0.1, 0.18, 1.0),
	"fragmento_lunar": Color(0.68, 0.84, 1.0, 1.0),
	"llave_reja_norte": Color(0.9, 0.35, 0.55, 1.0),
	"rosa_escarchada": Color(0.55, 0.9, 0.98, 1.0),
	"gema_nocturna": Color(0.45, 0.32, 0.85, 1.0),
	"llave_escape_final": Color(1.0, 0.85, 0.35, 1.0)
}

@onready var etiqueta_nivel: Label = %EtiquetaNivel
@onready var etiqueta_reloj: Label = %EtiquetaReloj
@onready var etiqueta_auriculares: Label = %EtiquetaAuriculares
@onready var cuadro_mensajes: PanelContainer = %CuadroMensajes
@onready var etiqueta_mensaje: Label = %EtiquetaMensaje
@onready var contenedor_slots: HBoxContainer = %ContenedorSlots
@onready var panel_derrota: PanelContainer = %PanelDerrota
@onready var boton_reintentar: Button = %BotonReintentar
@onready var boton_objetivos: Button = %BotonObjetivos
@onready var fondo_mision: ColorRect = %FondoMision
@onready var etiqueta_titulo_mision: Label = %EtiquetaTituloMision
@onready var etiqueta_resumen_objetos: Label = %EtiquetaResumenObjetos
@onready var etiqueta_resumen_acertijo: Label = %EtiquetaResumenAcertijo
@onready var etiqueta_resumen_salida: Label = %EtiquetaResumenSalida
@onready var boton_cerrar_mision: Button = %BotonCerrarMision
@onready var temporizador_mensaje: Timer = $TemporizadorMensaje

var _frame_apertura_mision: int = -1
var _movimiento_bloqueado_por_mision: bool = false


func _ready() -> void:
	GameManager.inventario_actualizado.connect(_on_inventario_actualizado)
	GameManager.mensaje_mostrado.connect(_on_mensaje_mostrado)
	GameManager.tiempo_actualizado.connect(_on_tiempo_actualizado)
	GameManager.tiempo_agotado.connect(_on_tiempo_agotado)
	GameManager.nivel_iniciado.connect(_on_nivel_iniciado)
	GameManager.modo_auriculares_cambiado.connect(_on_modo_auriculares_cambiado)
	GameManager.objetivos_nivel_actualizados.connect(_on_objetivos_nivel_actualizados)
	GameManager.panel_objetivos_solicitado.connect(_on_panel_objetivos_solicitado)

	if temporizador_mensaje:
		temporizador_mensaje.one_shot = true
		temporizador_mensaje.wait_time = duracion_mensaje
		temporizador_mensaje.timeout.connect(_on_temporizador_mensaje_timeout)

	if boton_reintentar:
		boton_reintentar.pressed.connect(_on_boton_reintentar_pressed)
	if boton_objetivos:
		boton_objetivos.pressed.connect(_on_boton_objetivos_pressed)
	if boton_cerrar_mision:
		boton_cerrar_mision.pressed.connect(cerrar_panel_mision)

	if cuadro_mensajes:
		cuadro_mensajes.visible = false
	if panel_derrota:
		panel_derrota.visible = false
	if fondo_mision:
		fondo_mision.visible = false

	_actualizar_nivel_y_reloj()
	_actualizar_inventario(GameManager.inventario)
	_on_modo_auriculares_cambiado(GameManager.modo_auriculares_activo)
	_actualizar_disponibilidad_objetivos()


func _unhandled_input(event: InputEvent) -> void:
	if fondo_mision != null and fondo_mision.visible:
		if Engine.get_process_frames() == _frame_apertura_mision:
			return
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("interactuar"):
			cerrar_panel_mision()
			get_viewport().set_input_as_handled()
			return
		if event is InputEventKey:
			var key_event: InputEventKey = event as InputEventKey
			if key_event.pressed and not key_event.echo and key_event.keycode == KEY_M:
				cerrar_panel_mision()
				get_viewport().set_input_as_handled()
		return

	if not GameManager.juego_activo:
		return

	if event is InputEventKey:
		var key_event: InputEventKey = event as InputEventKey
		if key_event.pressed and not key_event.echo and key_event.keycode == KEY_M:
			var jugador := _obtener_jugador()
			if jugador != null and "puede_moverse" in jugador and not bool(jugador.get("puede_moverse")):
				return
			_on_boton_objetivos_pressed()
			get_viewport().set_input_as_handled()


func mostrar_mensaje_hud(texto: String) -> void:
	if cuadro_mensajes == null or etiqueta_mensaje == null:
		return

	etiqueta_mensaje.text = texto
	cuadro_mensajes.visible = true

	if temporizador_mensaje:
		temporizador_mensaje.stop()
		temporizador_mensaje.wait_time = duracion_mensaje
		temporizador_mensaje.start()


func _actualizar_nivel_y_reloj() -> void:
	if etiqueta_nivel:
		etiqueta_nivel.text = GameManager.obtener_nombre_nivel()
	_on_tiempo_actualizado(GameManager.tiempo_restante)


func _actualizar_inventario(items: Array[String]) -> void:
	if contenedor_slots == null:
		return

	for hijo: Node in contenedor_slots.get_children():
		hijo.queue_free()

	var total_slots: int = maxi(maximo_slots_visibles, items.size())
	for i: int in range(total_slots):
		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(148, 56)

		var estilo := StyleBoxFlat.new()
		estilo.corner_radius_top_left = 6
		estilo.corner_radius_top_right = 6
		estilo.corner_radius_bottom_left = 6
		estilo.corner_radius_bottom_right = 6
		estilo.border_width_left = 1
		estilo.border_width_top = 1
		estilo.border_width_right = 1
		estilo.border_width_bottom = 1

		var tiene_item: bool = i < items.size()
		if tiene_item:
			estilo.bg_color = Color(0.14, 0.08, 0.12, 0.92)
			estilo.border_color = Color(0.76, 0.24, 0.3, 0.9)
		else:
			estilo.bg_color = Color(0.08, 0.08, 0.11, 0.72)
			estilo.border_color = Color(0.28, 0.28, 0.34, 0.55)
		slot.add_theme_stylebox_override("panel", estilo)

		var margen := MarginContainer.new()
		margen.add_theme_constant_override("margin_left", 8)
		margen.add_theme_constant_override("margin_right", 8)
		margen.add_theme_constant_override("margin_top", 6)
		margen.add_theme_constant_override("margin_bottom", 6)
		slot.add_child(margen)

		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 8)
		fila.alignment = BoxContainer.ALIGNMENT_CENTER
		margen.add_child(fila)

		if tiene_item:
			var id_item: String = items[i]
			var insignia := ColorRect.new()
			insignia.custom_minimum_size = Vector2(18, 18)
			insignia.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			insignia.color = COLORES_OBJETOS.get(id_item, Color(0.85, 0.85, 0.9, 1.0))
			fila.add_child(insignia)

			var nombre := Label.new()
			nombre.text = GameManager.obtener_nombre_objeto(id_item)
			nombre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			nombre.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			nombre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			nombre.add_theme_font_size_override("font_size", 12)
			fila.add_child(nombre)
		else:
			var vacio := Label.new()
			vacio.text = "— Vacío —"
			vacio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			vacio.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			vacio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			vacio.add_theme_color_override("font_color", Color(0.55, 0.55, 0.62, 0.6))
			vacio.add_theme_font_size_override("font_size", 12)
			fila.add_child(vacio)

		contenedor_slots.add_child(slot)


func _on_inventario_actualizado(inventario: Array[String]) -> void:
	_actualizar_inventario(inventario)


func _on_mensaje_mostrado(texto: String) -> void:
	mostrar_mensaje_hud(texto)


func _on_tiempo_actualizado(tiempo: float) -> void:
	if etiqueta_reloj == null:
		return

	etiqueta_reloj.text = GameManager.formatear_tiempo(tiempo)
	if tiempo <= umbral_tiempo_critico:
		etiqueta_reloj.add_theme_color_override("font_color", Color(1.0, 0.28, 0.32, 1.0))
	else:
		etiqueta_reloj.add_theme_color_override("font_color", Color(0.95, 0.94, 0.98, 1.0))


func _on_tiempo_agotado() -> void:
	cerrar_panel_mision()
	if panel_derrota:
		panel_derrota.visible = true


func _on_nivel_iniciado(_nivel: int) -> void:
	cerrar_panel_mision()
	if panel_derrota:
		panel_derrota.visible = false
	_actualizar_nivel_y_reloj()
	_actualizar_disponibilidad_objetivos()


func abrir_panel_mision(datos: Dictionary = {}) -> void:
	if fondo_mision == null:
		return

	var info: Dictionary = datos
	if info.is_empty():
		info = _obtener_datos_objetivos_actuales()
	if info.is_empty():
		return

	if etiqueta_titulo_mision:
		etiqueta_titulo_mision.text = str(info.get("titulo", GameManager.obtener_nombre_nivel()))
	if etiqueta_resumen_objetos:
		etiqueta_resumen_objetos.text = str(info.get("objetos", "Explora la habitación."))
	if etiqueta_resumen_acertijo:
		etiqueta_resumen_acertijo.text = str(info.get("acertijo", "Inspecciona las pistas del entorno."))
	if etiqueta_resumen_salida:
		etiqueta_resumen_salida.text = str(info.get("salida", "Abre la puerta de salida."))

	var jugador := _obtener_jugador()
	if jugador != null and "puede_moverse" in jugador and bool(jugador.get("puede_moverse")):
		jugador.set("puede_moverse", false)
		_movimiento_bloqueado_por_mision = true

	_frame_apertura_mision = Engine.get_process_frames()
	fondo_mision.visible = true


func cerrar_panel_mision() -> void:
	if fondo_mision != null:
		fondo_mision.visible = false

	if _movimiento_bloqueado_por_mision:
		_movimiento_bloqueado_por_mision = false
		var jugador := _obtener_jugador()
		if jugador != null and is_instance_valid(jugador) and "puede_moverse" in jugador:
			jugador.set("puede_moverse", true)


func _obtener_datos_objetivos_actuales() -> Dictionary:
	if not GameManager.objetivos_nivel_actual.is_empty():
		return GameManager.objetivos_nivel_actual
	var pergamino := get_tree().get_first_node_in_group("pergamino_objetivo")
	if pergamino != null and pergamino.has_method("obtener_datos_mision"):
		return pergamino.obtener_datos_mision()
	return {}


func _actualizar_disponibilidad_objetivos() -> void:
	if boton_objetivos:
		boton_objetivos.visible = not _obtener_datos_objetivos_actuales().is_empty()


func _obtener_jugador() -> Node:
	return get_tree().get_first_node_in_group("jugador")


func _on_objetivos_nivel_actualizados(_datos: Dictionary) -> void:
	_actualizar_disponibilidad_objetivos()


func _on_panel_objetivos_solicitado(datos: Dictionary) -> void:
	abrir_panel_mision(datos)


func _on_boton_objetivos_pressed() -> void:
	if fondo_mision != null and fondo_mision.visible:
		cerrar_panel_mision()
	else:
		var jugador := _obtener_jugador()
		if jugador != null and "puede_moverse" in jugador and not bool(jugador.get("puede_moverse")):
			return
		abrir_panel_mision()


func _on_modo_auriculares_cambiado(activo: bool) -> void:
	if etiqueta_auriculares == null:
		return

	if activo:
		etiqueta_auriculares.text = "[Q] Auriculares: CONCENTRACIÓN"
		etiqueta_auriculares.add_theme_color_override("font_color", Color(0.45, 0.9, 1.0, 1.0))
	else:
		etiqueta_auriculares.text = "[Q] Auriculares: Listos"
		etiqueta_auriculares.add_theme_color_override("font_color", Color(0.82, 0.84, 0.9, 1.0))


func _on_temporizador_mensaje_timeout() -> void:
	if cuadro_mensajes:
		cuadro_mensajes.visible = false


func _on_boton_reintentar_pressed() -> void:
	if panel_derrota:
		panel_derrota.visible = false
	GameManager.reiniciar_nivel_actual()
