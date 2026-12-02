class_name ControladorNivel
extends Node2D
## Controlador genérico para los 4 niveles del Escape Room.
## Inicializa GameManager, configura terreno nevado en el jugador y coordina
## secuencias de acertijos sin duplicar lógica por nivel.

signal secuencia_completada()

@export var numero_nivel: int = 1
@export_multiline var mensaje_introduccion: String = ""

@export_group("Acertijo de Secuencia (Opcional)")
@export var secuencia_esperada: Array[String] = []
@export var recompensas_secuencia: Array[String] = []
@export_multiline var mensaje_secuencia_completada: String = "¡Has resuelto el mecanismo oculto!"
@export_multiline var mensaje_secuencia_reiniciada: String = "El orden no es correcto. La secuencia se ha reiniciado."

var _progreso_secuencia: int = 0
var _secuencia_resuelta: bool = false
var _paneles_secuencia: Array[PanelAcertijo] = []


func _ready() -> void:
	GameManager.iniciar_nivel(numero_nivel)

	var jugador := get_tree().get_first_node_in_group("jugador") as Jugador
	if jugador != null:
		jugador.establecer_terreno_nieve(GameManager.es_nivel_con_nieve())

	_conectar_paneles_secuencia(self)

	if not mensaje_introduccion.is_empty():
		GameManager.mostrar_mensaje(mensaje_introduccion)


func _conectar_paneles_secuencia(raiz: Node) -> void:
	for hijo: Node in raiz.get_children():
		if hijo is PanelAcertijo:
			var panel: PanelAcertijo = hijo as PanelAcertijo
			if panel.tipo == PanelAcertijo.TipoAcertijo.PASO_SECUENCIA:
				_paneles_secuencia.append(panel)
				if not panel.acertijo_activado.is_connected(_on_paso_secuencia_activado):
					panel.acertijo_activado.connect(_on_paso_secuencia_activado)
		_conectar_paneles_secuencia(hijo)


func _on_paso_secuencia_activado(id_acertijo: String, panel: PanelAcertijo) -> void:
	if _secuencia_resuelta or secuencia_esperada.is_empty():
		return

	if _progreso_secuencia < secuencia_esperada.size() and id_acertijo == secuencia_esperada[_progreso_secuencia]:
		panel.establecer_resuelto(true)
		_progreso_secuencia += 1

		if _progreso_secuencia >= secuencia_esperada.size():
			_secuencia_resuelta = true
			GameManager.mostrar_mensaje(mensaje_secuencia_completada)
			for id_recompensa: String in recompensas_secuencia:
				GameManager.agregar_objeto(id_recompensa)
			secuencia_completada.emit()
	else:
		_progreso_secuencia = 0
		for p: PanelAcertijo in _paneles_secuencia:
			p.establecer_resuelto(false)
		GameManager.mostrar_mensaje(mensaje_secuencia_reiniciada)
