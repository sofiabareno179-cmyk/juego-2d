extends Control
## Menú principal de Escape Room 2D: Sinfonía de Sangre y Nieve.

@onready var boton_jugar: Button = %BotonJugar
@onready var boton_salir: Button = %BotonSalir
@onready var etiqueta_estado: Label = %EtiquetaEstado


func _ready() -> void:
	GameManager.juego_activo = false
	if boton_jugar:
		boton_jugar.pressed.connect(_on_boton_jugar_pressed)
	if boton_salir:
		boton_salir.pressed.connect(_on_boton_salir_pressed)
	if etiqueta_estado:
		etiqueta_estado.text = ""


func _on_boton_jugar_pressed() -> void:
	var primera_escena: String = GameManager.ESCENAS_NIVELES[0]
	if ResourceLoader.exists(primera_escena):
		GameManager.cargar_nivel(1)
	elif etiqueta_estado:
		etiqueta_estado.text = "Aún falta crear las escenas de los niveles (%s)." % primera_escena


func _on_boton_salir_pressed() -> void:
	get_tree().quit()
