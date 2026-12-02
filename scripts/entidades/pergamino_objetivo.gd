class_name PergaminoObjetivo
extends StaticBody2D
## Pergamino de misión reutilizable al inicio de cada nivel.
## Muestra un indicador luminoso (Sprite2D + animación sutil) para guiar al jugador
## y abre el panel de objetivos del HUD al interactuar con [E].

signal pergamino_leido()

enum TipoSoporte {
	ATRIL,
	MESA,
	PIEDRA_NEVADA
}

@export var tipo_soporte: TipoSoporte = TipoSoporte.ATRIL
@export var titulo_mision: String = "Objetivos del Nivel"
@export_multiline var resumen_objetos: String = ""
@export_multiline var resumen_acertijo: String = ""
@export_multiline var resumen_salida: String = ""
@export var texto_etiqueta: String = "[E] Leer Misión"
@export var nombre_visible: String = "Pergamino"

var leido: bool = false
var _posicion_base_indicador: float = -34.0

@onready var soporte_atril: Node2D = $BaseSoporte/Atril
@onready var soporte_mesa: Node2D = $BaseSoporte/Mesa
@onready var soporte_piedra: Node2D = $BaseSoporte/PiedraNevada
@onready var indicador_atencion: Node2D = $IndicadorAtencion
@onready var indicador_brillo: Sprite2D = $IndicadorAtencion/IndicadorBrillo
@onready var zona_interaccion: Area2D = $ZonaInteraccion
@onready var etiqueta_nombre: Label = $EtiquetaNombre
@onready var etiqueta_interaccion: Label = $EtiquetaInteraccion


func _ready() -> void:
	add_to_group("interactuable")
	add_to_group("pergamino_objetivo")

	if indicador_atencion:
		_posicion_base_indicador = indicador_atencion.position.y

	if zona_interaccion:
		zona_interaccion.area_entered.connect(_on_zona_area_entered)
		zona_interaccion.area_exited.connect(_on_zona_area_exited)

	if etiqueta_interaccion:
		etiqueta_interaccion.text = texto_etiqueta
		etiqueta_interaccion.visible = false

	if etiqueta_nombre:
		etiqueta_nombre.text = nombre_visible
		etiqueta_nombre.visible = not nombre_visible.is_empty()

	_actualizar_soporte()
	GameManager.registrar_objetivos_nivel(obtener_datos_mision())


func _process(_delta: float) -> void:
	var t: float = Time.get_ticks_msec() * 0.001
	var amplitud_salto: float = 2.5 if leido else 4.5
	var alpha_base: float = 0.52 if leido else 0.85

	if indicador_atencion:
		indicador_atencion.position.y = _posicion_base_indicador + sin(t * 3.4) * amplitud_salto

	if indicador_brillo:
		var pulso: float = 0.92 + 0.14 * sin(t * 4.2)
		indicador_brillo.scale = Vector2.ONE * pulso
		indicador_brillo.modulate.a = clampf(alpha_base + 0.15 * sin(t * 4.2), 0.3, 1.0)


func interactuar(_jugador: Node) -> void:
	leido = true
	pergamino_leido.emit()
	GameManager.abrir_panel_objetivos(obtener_datos_mision())


func obtener_datos_mision() -> Dictionary:
	return {
		"titulo": titulo_mision,
		"objetos": resumen_objetos,
		"acertijo": resumen_acertijo,
		"salida": resumen_salida
	}


func _actualizar_soporte() -> void:
	if soporte_atril:
		soporte_atril.visible = tipo_soporte == TipoSoporte.ATRIL
	if soporte_mesa:
		soporte_mesa.visible = tipo_soporte == TipoSoporte.MESA
	if soporte_piedra:
		soporte_piedra.visible = tipo_soporte == TipoSoporte.PIEDRA_NEVADA


func _on_zona_area_entered(area: Area2D) -> void:
	if area.name == "ZonaInteraccion" and etiqueta_interaccion:
		etiqueta_interaccion.visible = true


func _on_zona_area_exited(area: Area2D) -> void:
	if area.name == "ZonaInteraccion" and etiqueta_interaccion:
		etiqueta_interaccion.visible = false
