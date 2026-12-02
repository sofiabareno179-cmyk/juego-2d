extends Node
## Autoload global encargado del inventario, combinaciones automáticas,
## temporizador por nivel y transición entre los 4 niveles.

signal inventario_actualizado(inventario: Array[String])
signal mensaje_mostrado(texto: String)
signal modo_auriculares_cambiado(activo: bool)
signal nivel_completado(nivel: int)
signal tiempo_actualizado(tiempo: float)
signal tiempo_agotado()
signal nivel_iniciado(nivel: int)
signal objeto_combinado(ingredientes: Array[String], resultado: String)
signal objetivos_nivel_actualizados(datos: Dictionary)
signal panel_objetivos_solicitado(datos: Dictionary)

const ESCENAS_NIVELES: Array[String] = [
	"res://scenes/niveles/nivel_1_vestibulo_vampirico.tscn",
	"res://scenes/niveles/nivel_2_jardin_dia_nevado.tscn",
	"res://scenes/niveles/nivel_3_salon_carmesi.tscn",
	"res://scenes/niveles/nivel_4_jardin_nocturno_nevado.tscn"
]
const ESCENA_MENU_PRINCIPAL: String = "res://scenes/menu_principal.tscn"
const ESCENA_PANTALLA_FINAL: String = "res://scenes/pantalla_final.tscn"

const TIEMPOS_POR_NIVEL: Dictionary = {
	1: 180.0,
	2: 210.0,
	3: 240.0,
	4: 270.0
}

const NIVELES_CON_NIEVE: Array[int] = [2, 4]

const NOMBRES_NIVELES: Dictionary = {
	1: "Nivel 1: Gran Vestíbulo Vampírico",
	2: "Nivel 2: Jardín Nevado (Día)",
	3: "Nivel 3: Galería Carmesí",
	4: "Nivel 4: Jardín Nevado (Noche)"
}

const NOMBRES_OBJETOS: Dictionary = {
	"mitad_llave_a": "Mitad de Llave A",
	"mitad_llave_b": "Mitad de Llave B",
	"llave_hierro_vampirica": "Llave de Hierro Vampírica",
	"tijeras_jardin": "Tijeras de Jardín",
	"llave_invernadero": "Llave del Invernadero",
	"medallon_sangre": "Medallón de Sangre",
	"fragmento_lunar": "Fragmento Lunar",
	"llave_reja_norte": "Llave de la Reja Norte",
	"rosa_escarchada": "Rosa Escarchada",
	"gema_nocturna": "Gema Nocturna",
	"llave_escape_final": "Llave de Escape Final"
}

const COMBINACIONES: Array[Dictionary] = [
	{
		"ingredientes": ["mitad_llave_a", "mitad_llave_b"],
		"resultado": "llave_hierro_vampirica",
		"mensaje": "¡Has fusionado ambas mitades en la Llave de Hierro Vampírica!"
	},
	{
		"ingredientes": ["medallon_sangre", "fragmento_lunar"],
		"resultado": "llave_reja_norte",
		"mensaje": "¡El Medallón de Sangre y el Fragmento Lunar formaron la Llave de la Reja Norte!"
	},
	{
		"ingredientes": ["rosa_escarchada", "gema_nocturna"],
		"resultado": "llave_escape_final",
		"mensaje": "¡Has forjado la Llave de Escape Final con la Rosa Escarchada y la Gema Nocturna!"
	}
]

var inventario: Array[String] = []
var tiempo_restante: float = 180.0
var nivel_actual: int = 1
var juego_activo: bool = false
var modo_auriculares_activo: bool = false
var niveles_desbloqueados: int = 1
var progreso_niveles: Dictionary = {}
var objetivos_nivel_actual: Dictionary = {}


func _process(delta: float) -> void:
	if not juego_activo:
		return

	tiempo_restante = maxf(0.0, tiempo_restante - delta)
	tiempo_actualizado.emit(tiempo_restante)

	if tiempo_restante <= 0.0:
		juego_activo = false
		mostrar_mensaje("¡Se acabó el tiempo! Las puertas de la mansión se han sellado.")
		tiempo_agotado.emit()


func iniciar_nivel(numero_nivel: int) -> void:
	nivel_actual = clampi(numero_nivel, 1, ESCENAS_NIVELES.size())
	inventario.clear()
	tiempo_restante = float(TIEMPOS_POR_NIVEL.get(nivel_actual, 180.0))
	modo_auriculares_activo = false
	juego_activo = true

	inventario_actualizado.emit(inventario)
	tiempo_actualizado.emit(tiempo_restante)
	modo_auriculares_cambiado.emit(false)
	nivel_iniciado.emit(nivel_actual)


func pausar_temporizador(pausado: bool) -> void:
	juego_activo = not pausado


func cargar_nivel(numero_nivel: int) -> void:
	objetivos_nivel_actual.clear()
	if numero_nivel > ESCENAS_NIVELES.size():
		juego_activo = false
		if ResourceLoader.exists(ESCENA_PANTALLA_FINAL):
			get_tree().change_scene_to_file(ESCENA_PANTALLA_FINAL)
		else:
			mostrar_mensaje("¡Has escapado de los 4 escenarios! (Falta crear pantalla_final.tscn)")
		return

	var nivel_destino: int = clampi(numero_nivel, 1, ESCENAS_NIVELES.size())
	var ruta_escena: String = ESCENAS_NIVELES[nivel_destino - 1]
	iniciar_nivel(nivel_destino)

	if ResourceLoader.exists(ruta_escena):
		get_tree().change_scene_to_file(ruta_escena)
	else:
		push_warning("Escena de nivel aún no encontrada: %s" % ruta_escena)
		mostrar_mensaje("Nivel %d listo (escena pendiente: %s)" % [nivel_destino, ruta_escena])


func reiniciar_nivel_actual() -> void:
	objetivos_nivel_actual.clear()
	var ruta_escena: String = ESCENAS_NIVELES[nivel_actual - 1]
	iniciar_nivel(nivel_actual)
	if ResourceLoader.exists(ruta_escena):
		get_tree().change_scene_to_file(ruta_escena)
	elif get_tree().current_scene != null:
		get_tree().reload_current_scene()


func completar_nivel(auto_avanzar: bool = true) -> void:
	if not juego_activo and progreso_niveles.get(nivel_actual, false):
		return

	juego_activo = false
	progreso_niveles[nivel_actual] = true
	niveles_desbloqueados = maxi(niveles_desbloqueados, mini(nivel_actual + 1, ESCENAS_NIVELES.size()))
	nivel_completado.emit(nivel_actual)

	if auto_avanzar:
		avanzar_siguiente_nivel()


func avanzar_siguiente_nivel() -> void:
	cargar_nivel(nivel_actual + 1)


func agregar_objeto(id_objeto: String) -> bool:
	if id_objeto.is_empty() or tiene_objeto(id_objeto):
		return false

	inventario.append(id_objeto)
	_verificar_combinaciones_automaticas()
	inventario_actualizado.emit(inventario)
	return true


func consumir_objeto(id_objeto: String) -> bool:
	var indice: int = inventario.find(id_objeto)
	if indice == -1:
		return false

	inventario.remove_at(indice)
	inventario_actualizado.emit(inventario)
	return true


func tiene_objeto(id_objeto: String) -> bool:
	return inventario.has(id_objeto)


func limpiar_inventario() -> void:
	inventario.clear()
	inventario_actualizado.emit(inventario)


func mostrar_mensaje(texto: String) -> void:
	mensaje_mostrado.emit(texto)


func registrar_objetivos_nivel(datos: Dictionary) -> void:
	objetivos_nivel_actual = datos.duplicate(true)
	objetivos_nivel_actualizados.emit(objetivos_nivel_actual)


func abrir_panel_objetivos(datos: Dictionary = {}) -> void:
	if not datos.is_empty():
		registrar_objetivos_nivel(datos)
	if not objetivos_nivel_actual.is_empty():
		panel_objetivos_solicitado.emit(objetivos_nivel_actual)


func establecer_modo_auriculares(activo: bool) -> void:
	if modo_auriculares_activo == activo:
		return
	modo_auriculares_activo = activo
	modo_auriculares_cambiado.emit(activo)


func es_nivel_con_nieve() -> bool:
	return NIVELES_CON_NIEVE.has(nivel_actual)


func obtener_nombre_nivel(numero_nivel: int = -1) -> String:
	var n: int = nivel_actual if numero_nivel < 0 else numero_nivel
	return str(NOMBRES_NIVELES.get(n, "Nivel %d" % n))


func obtener_nombre_objeto(id_objeto: String) -> String:
	if NOMBRES_OBJETOS.has(id_objeto):
		return str(NOMBRES_OBJETOS[id_objeto])
	return id_objeto.replace("_", " ").capitalize()


func formatear_tiempo(segundos: float = -1.0) -> String:
	var total: int = ceili(tiempo_restante if segundos < 0.0 else segundos)
	total = maxi(0, total)
	@warning_ignore("integer_division")
	var minutos: int = total / 60
	var segs: int = total % 60
	return "%02d:%02d" % [minutos, segs]


func _verificar_combinaciones_automaticas() -> void:
	var hubo_combinacion: bool = true
	while hubo_combinacion:
		hubo_combinacion = false
		for receta: Dictionary in COMBINACIONES:
			var ingredientes: Array = receta.get("ingredientes", [])
			if ingredientes.is_empty():
				continue

			var tiene_todos: bool = true
			for req in ingredientes:
				if not inventario.has(String(req)):
					tiene_todos = false
					break

			if tiene_todos:
				var ingredientes_tipados: Array[String] = []
				for req in ingredientes:
					var id_req: String = String(req)
					ingredientes_tipados.append(id_req)
					inventario.erase(id_req)

				var resultado: String = String(receta.get("resultado", ""))
				if not resultado.is_empty() and not inventario.has(resultado):
					inventario.append(resultado)

				var mensaje: String = String(receta.get("mensaje", "¡Objetos combinados!"))
				objeto_combinado.emit(ingredientes_tipados, resultado)
				mostrar_mensaje(mensaje)
				hubo_combinacion = true
				break
