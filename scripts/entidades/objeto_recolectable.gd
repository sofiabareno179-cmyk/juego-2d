class_name ObjetoRecolectable
extends Area2D
## Objeto clave o pista recolectable mediante interacción directa (E / Espacio).
## Dibuja una silueta reconocible (llave, tijeras, gema, rosa) y puede
## resaltarse como pista oculta al usar los auriculares (tecla Q).

signal objeto_recogido(id_objeto: String)

@export var id_objeto: String = "mitad_llave_a"
@export var nombre_mostrar: String = ""
@export_multiline var mensaje_recoleccion: String = ""
@export var mostrar_nombre_en_mundo: bool = true

@export_group("Pista Oculta (Auriculares)")
@export var es_pista_oculta: bool = false
@export var requiere_auriculares_para_ver: bool = false
@export var texto_pista_auriculares: String = ""

@export_group("Apariencia")
@export var color_visual: Color = Color(0.95, 0.78, 0.25, 1.0)
@export var textura_personalizada: Texture2D = null

var _resaltado_activo: bool = false
var _recogido: bool = false

@onready var contenedor_visual: Node2D = $ContenedorVisual
@onready var halo_ambiente: Polygon2D = $ContenedorVisual/HaloAmbiente
@onready var forma_contorno: Polygon2D = $ContenedorVisual/FormaContorno
@onready var forma_principal: Polygon2D = $ContenedorVisual/FormaPrincipal
@onready var detalle_interior: Polygon2D = $ContenedorVisual/DetalleInterior
@onready var sprite_icono: Sprite2D = $ContenedorVisual/SpriteIcono
@onready var brillo_pista: Polygon2D = $BrilloPista
@onready var etiqueta_interaccion: Label = $EtiquetaInteraccion
@onready var etiqueta_nombre: Label = $EtiquetaNombre


func _ready() -> void:
	add_to_group("interactuable")
	if es_pista_oculta:
		add_to_group("pista_oculta")

	if not GameManager.modo_auriculares_cambiado.is_connected(_on_modo_auriculares_cambiado):
		GameManager.modo_auriculares_cambiado.connect(_on_modo_auriculares_cambiado)

	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)

	_configurar_apariencia()
	resaltar_pista(GameManager.modo_auriculares_activo and es_pista_oculta)


func _process(_delta: float) -> void:
	var t: float = Time.get_ticks_msec() * 0.004
	if contenedor_visual:
		contenedor_visual.position.y = sin(t) * 2.5

	if halo_ambiente and halo_ambiente.visible:
		halo_ambiente.modulate.a = 0.55 + 0.25 * sin(t * 1.4)

	if _resaltado_activo and brillo_pista and brillo_pista.visible:
		brillo_pista.modulate.a = 0.7 + 0.3 * sin(t * 3.0)


func interactuar(_jugador: Node) -> void:
	if _recogido:
		return

	if requiere_auriculares_para_ver and not GameManager.modo_auriculares_activo:
		GameManager.mostrar_mensaje("Percibes un aura extraña aquí... usa tus auriculares (Q).")
		return

	var nombre: String = _obtener_nombre()
	var agregado: bool = GameManager.agregar_objeto(id_objeto)
	if not agregado:
		GameManager.mostrar_mensaje("Ya llevas '%s' en tu inventario." % nombre)
		return

	_recogido = true
	var mensaje: String = mensaje_recoleccion
	if mensaje.is_empty():
		mensaje = "Has recogido: %s." % nombre
	GameManager.mostrar_mensaje(mensaje)

	objeto_recogido.emit(id_objeto)
	queue_free()


func resaltar_pista(activo: bool, mostrar_eco: bool = true) -> void:
	_resaltado_activo = activo and es_pista_oculta

	if brillo_pista:
		brillo_pista.visible = _resaltado_activo

	if requiere_auriculares_para_ver and contenedor_visual:
		contenedor_visual.modulate.a = 1.0 if _resaltado_activo else 0.18

	if _resaltado_activo and mostrar_eco and not texto_pista_auriculares.is_empty():
		GameManager.mostrar_mensaje(texto_pista_auriculares)


func _obtener_nombre() -> String:
	if not nombre_mostrar.is_empty():
		return nombre_mostrar
	return GameManager.obtener_nombre_objeto(id_objeto)


func _configurar_apariencia() -> void:
	if etiqueta_interaccion:
		etiqueta_interaccion.visible = false

	if brillo_pista:
		brillo_pista.visible = false

	if etiqueta_nombre:
		etiqueta_nombre.text = _obtener_nombre()
		etiqueta_nombre.visible = mostrar_nombre_en_mundo

	if textura_personalizada != null and sprite_icono != null:
		sprite_icono.texture = textura_personalizada
		sprite_icono.visible = true
		if forma_contorno:
			forma_contorno.visible = false
		if forma_principal:
			forma_principal.visible = false
		if detalle_interior:
			detalle_interior.visible = false
		return

	if sprite_icono:
		sprite_icono.visible = false

	var poligono: PackedVector2Array = _obtener_poligono_icono()
	var detalle: PackedVector2Array = _obtener_poligono_detalle()

	if forma_principal:
		forma_principal.visible = true
		forma_principal.color = color_visual
		forma_principal.polygon = poligono

	if forma_contorno:
		forma_contorno.visible = true
		forma_contorno.polygon = poligono
		forma_contorno.scale = Vector2(1.16, 1.16)

	if detalle_interior:
		detalle_interior.visible = not detalle.is_empty()
		detalle_interior.polygon = detalle

	if halo_ambiente:
		halo_ambiente.color = Color(color_visual.r, color_visual.g, color_visual.b, 0.24)


func _obtener_poligono_icono() -> PackedVector2Array:
	if id_objeto.contains("llave_a"):
		return PackedVector2Array([
			Vector2(-13, -6), Vector2(-4, -6), Vector2(-2, -3),
			Vector2(10, -3), Vector2(10, 2), Vector2(-2, 2),
			Vector2(-4, 6), Vector2(-13, 6)
		])
	if id_objeto.contains("llave_b"):
		return PackedVector2Array([
			Vector2(-10, -3), Vector2(12, -3), Vector2(12, 5),
			Vector2(8, 5), Vector2(8, 1), Vector2(4, 1),
			Vector2(4, 6), Vector2(0, 6), Vector2(0, 1),
			Vector2(-10, 1)
		])
	if id_objeto.contains("llave"):
		return PackedVector2Array([
			Vector2(-14, -6), Vector2(-5, -6), Vector2(-3, -2),
			Vector2(14, -2), Vector2(14, 5), Vector2(10, 5),
			Vector2(10, 2), Vector2(6, 2), Vector2(6, 6),
			Vector2(2, 6), Vector2(2, 2), Vector2(-3, 2),
			Vector2(-5, 6), Vector2(-14, 6)
		])
	if id_objeto.contains("tijeras"):
		return PackedVector2Array([
			Vector2(-12, -8), Vector2(-4, -3), Vector2(12, -8),
			Vector2(2, 0), Vector2(12, 8), Vector2(-4, 3),
			Vector2(-12, 8), Vector2(-6, 0)
		])
	if id_objeto.contains("rosa"):
		return PackedVector2Array([
			Vector2(0, -13), Vector2(9, -7), Vector2(12, 2),
			Vector2(6, 10), Vector2(0, 13), Vector2(-6, 10),
			Vector2(-12, 2), Vector2(-9, -7)
		])
	return PackedVector2Array([
		Vector2(0, -13), Vector2(10, -4), Vector2(7, 10),
		Vector2(0, 13), Vector2(-7, 10), Vector2(-10, -4)
	])


func _obtener_poligono_detalle() -> PackedVector2Array:
	if id_objeto.contains("llave_a") or id_objeto.contains("llave"):
		return PackedVector2Array([
			Vector2(-10, -2), Vector2(-7, -2), Vector2(-7, 2), Vector2(-10, 2)
		])
	if id_objeto.contains("rosa") or id_objeto.contains("gema") or id_objeto.contains("fragmento"):
		return PackedVector2Array([
			Vector2(0, -6), Vector2(5, 0), Vector2(0, 6), Vector2(-5, 0)
		])
	return PackedVector2Array()


func _on_modo_auriculares_cambiado(activo: bool) -> void:
	if not es_pista_oculta:
		return
	if not activo:
		resaltar_pista(false)


func _on_area_entered(area: Area2D) -> void:
	if area.name == "ZonaInteraccion" and etiqueta_interaccion:
		etiqueta_interaccion.visible = true


func _on_area_exited(area: Area2D) -> void:
	if area.name == "ZonaInteraccion" and etiqueta_interaccion:
		etiqueta_interaccion.visible = false
