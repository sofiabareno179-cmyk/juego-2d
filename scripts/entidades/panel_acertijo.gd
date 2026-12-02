class_name PanelAcertijo
extends StaticBody2D
## Elemento interactivo reutilizable para pistas, placas, retratos con susurros,
## obstáculos que requieren un objeto y pasos de acertijos en secuencia.

signal acertijo_activado(id_acertijo: String, panel: PanelAcertijo)
signal obstaculo_despejado(id_acertijo: String)

enum TipoAcertijo {
	PISTA_EXAMEN,
	OBSTACULO_OBJETO,
	PASO_SECUENCIA
}

@export var id_acertijo: String = "pista_1"
@export var tipo: TipoAcertijo = TipoAcertijo.PISTA_EXAMEN
@export var texto_etiqueta: String = "[E] Examinar"
@export var nombre_visible: String = ""

@export_group("Mensajes")
@export_multiline var mensaje_examen: String = "Una inscripción antigua..."
@export_multiline var mensaje_auriculares: String = ""
@export_multiline var mensaje_resuelto: String = ""

@export_group("Pista Oculta (Auriculares)")
@export var es_pista_oculta: bool = false

@export_group("Requisito de Objeto (para Obstáculos)")
@export var objeto_requerido: String = ""
@export var consumir_objeto: bool = false
@export var desactivar_al_resolver: bool = true

@export_group("Apariencia")
@export var color_base: Color = Color(0.42, 0.3, 0.25, 1.0)
@export var color_resuelto: Color = Color(0.25, 0.55, 0.35, 1.0)
@export var color_brillo: Color = Color(0.45, 0.9, 1.0, 0.45)

var resuelto: bool = false
var _resaltado_activo: bool = false

@onready var colision_fisica: CollisionShape2D = $CollisionShape2D
@onready var zona_interaccion: Area2D = $ZonaInteraccion
@onready var visual_base: ColorRect = $VisualBase
@onready var brillo_pista: Polygon2D = $BrilloPista
@onready var etiqueta_interaccion: Label = $EtiquetaInteraccion
@onready var etiqueta_nombre: Label = $EtiquetaNombre


func _ready() -> void:
	add_to_group("interactuable")
	if es_pista_oculta:
		add_to_group("pista_oculta")

	if not GameManager.modo_auriculares_cambiado.is_connected(_on_modo_auriculares_cambiado):
		GameManager.modo_auriculares_cambiado.connect(_on_modo_auriculares_cambiado)

	if zona_interaccion:
		zona_interaccion.area_entered.connect(_on_zona_area_entered)
		zona_interaccion.area_exited.connect(_on_zona_area_exited)

	if etiqueta_interaccion:
		etiqueta_interaccion.text = texto_etiqueta
		etiqueta_interaccion.visible = false

	if etiqueta_nombre:
		etiqueta_nombre.text = nombre_visible
		etiqueta_nombre.visible = not nombre_visible.is_empty()

	if brillo_pista:
		brillo_pista.color = color_brillo
		brillo_pista.visible = false

	_actualizar_visual()


func _process(_delta: float) -> void:
	if _resaltado_activo and brillo_pista and brillo_pista.visible:
		brillo_pista.modulate.a = 0.7 + 0.3 * sin(Time.get_ticks_msec() * 0.012)


func interactuar(_jugador: Node) -> void:
	match tipo:
		TipoAcertijo.PISTA_EXAMEN:
			if es_pista_oculta and GameManager.modo_auriculares_activo and not mensaje_auriculares.is_empty():
				GameManager.mostrar_mensaje(mensaje_auriculares)
			else:
				GameManager.mostrar_mensaje(mensaje_examen)
			acertijo_activado.emit(id_acertijo, self)

		TipoAcertijo.OBSTACULO_OBJETO:
			if resuelto:
				if not mensaje_resuelto.is_empty():
					GameManager.mostrar_mensaje(mensaje_resuelto)
				return

			if not objeto_requerido.is_empty() and not GameManager.tiene_objeto(objeto_requerido):
				GameManager.mostrar_mensaje(mensaje_examen)
				return

			if consumir_objeto and not objeto_requerido.is_empty():
				GameManager.consumir_objeto(objeto_requerido)

			establecer_resuelto(true)
			var msg: String = mensaje_resuelto if not mensaje_resuelto.is_empty() else "Camino despejado."
			GameManager.mostrar_mensaje(msg)
			obstaculo_despejado.emit(id_acertijo)
			acertijo_activado.emit(id_acertijo, self)

		TipoAcertijo.PASO_SECUENCIA:
			if resuelto:
				var msg_listo: String = mensaje_resuelto if not mensaje_resuelto.is_empty() else "Este mecanismo ya está activado."
				GameManager.mostrar_mensaje(msg_listo)
				return
			if not mensaje_examen.is_empty():
				GameManager.mostrar_mensaje(mensaje_examen)
			acertijo_activado.emit(id_acertijo, self)


func resaltar_pista(activo: bool, mostrar_eco: bool = true) -> void:
	_resaltado_activo = activo and es_pista_oculta
	if brillo_pista:
		brillo_pista.visible = _resaltado_activo

	if _resaltado_activo and mostrar_eco and not mensaje_auriculares.is_empty():
		GameManager.mostrar_mensaje(mensaje_auriculares)


func establecer_resuelto(valor: bool) -> void:
	resuelto = valor
	_actualizar_visual()

	if desactivar_al_resolver and tipo == TipoAcertijo.OBSTACULO_OBJETO and valor:
		if colision_fisica:
			colision_fisica.set_deferred("disabled", true)
		if zona_interaccion:
			zona_interaccion.set_deferred("monitoring", false)
			zona_interaccion.set_deferred("monitorable", false)
		if etiqueta_interaccion:
			etiqueta_interaccion.visible = false
		if visual_base:
			visual_base.visible = false
		if etiqueta_nombre:
			etiqueta_nombre.visible = false


func _actualizar_visual() -> void:
	if visual_base == null:
		return
	visual_base.color = color_resuelto if resuelto else color_base


func _on_modo_auriculares_cambiado(activo: bool) -> void:
	if es_pista_oculta and not activo:
		resaltar_pista(false)


func _on_zona_area_entered(area: Area2D) -> void:
	if area.name == "ZonaInteraccion" and etiqueta_interaccion and not (resuelto and desactivar_al_resolver):
		etiqueta_interaccion.visible = true


func _on_zona_area_exited(area: Area2D) -> void:
	if area.name == "ZonaInteraccion" and etiqueta_interaccion:
		etiqueta_interaccion.visible = false
