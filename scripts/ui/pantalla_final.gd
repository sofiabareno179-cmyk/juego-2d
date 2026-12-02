extends Control
## Pantalla de victoria final tras escapar de los 4 niveles de la mansión.

@onready var boton_menu: Button = %BotonMenu
@onready var boton_rejugar: Button = %BotonRejugar


func _ready() -> void:
	GameManager.juego_activo = false
	if boton_menu:
		boton_menu.pressed.connect(_on_boton_menu_pressed)
	if boton_rejugar:
		boton_rejugar.pressed.connect(_on_boton_rejugar_pressed)


func _on_boton_menu_pressed() -> void:
	if ResourceLoader.exists(GameManager.ESCENA_MENU_PRINCIPAL):
		get_tree().change_scene_to_file(GameManager.ESCENA_MENU_PRINCIPAL)


func _on_boton_rejugar_pressed() -> void:
	GameManager.cargar_nivel(1)
