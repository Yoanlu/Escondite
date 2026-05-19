extends Node2D

var jugadores = ["Jugador 1", "Jugador 2", "Jugador 3", "Buscador"]
var indice_actual = 0
var escondites_elegidos = {}
var fase_busqueda = false
var intentos = 4 # Para que siempre sobre un escondite
var juego_terminado = false # Para bloquear los clics al terminar

# --- RUTAS ---
@onready var texto_turno = $Control/Turno
@onready var nodo_escondites = $Escondites
# Fíjate que aquí hemos borrado la ruta de "encontrado"
@onready var pantalla_transicion = $"Control/PasoTurno"
@onready var texto_transicion = $"Control/PasoTurno/Transicion"
@onready var boton_listo = $"Control/PasoTurno/Button"
@onready var pantalla_fin = $Control/PantallaFin
@onready var resultado = $Control/PantallaFin/Resultado
# ---------------------------------------

func _ready():
	# Ya no ocultamos "encontrado" porque no existe
	pantalla_fin.hide()
	
	for escondite in nodo_escondites.get_children():
		if escondite is BaseButton:
			escondite.pressed.connect(_on_escondite_seleccionado.bind(escondite.name))
			
	boton_listo.pressed.connect(_on_boton_listo_pressed)
	mostrar_transicion()

func mostrar_transicion():
	pantalla_transicion.show()
	nodo_escondites.hide() #Ocultamos los botones
	
	if not fase_busqueda:
		texto_transicion.text = "Turno de: " + jugadores[indice_actual]
		boton_listo.text = "¡Estoy listo para esconderme!" # Texto para los que se esconden
	else:
		var nombre_buscador = jugadores[jugadores.size() - 1]
		texto_transicion.text = "Turno del buscador: " + nombre_buscador
		boton_listo.text = "¡Estoy listo para buscar!" # Texto para el buscador

func _on_boton_listo_pressed():
	pantalla_transicion.hide()
	nodo_escondites.show() #Mostramos los botones
	actualizar_pantalla()

func actualizar_pantalla():
	if not fase_busqueda:
		texto_turno.text = "Turno de esconderse: " + jugadores[indice_actual]
	else:
		var nombre_buscador = jugadores[jugadores.size() - 1]
		texto_turno.text = ""

func siguiente_turno():
	indice_actual += 1
	
	if indice_actual >= jugadores.size() - 1:
		fase_busqueda = true
		
	mostrar_transicion()

func _on_escondite_seleccionado(nombre_escondite: String):
	# Si el juego ya terminó, ignoramos los clics
	if juego_terminado:
		return
		
	if not fase_busqueda:
		var jugador_actual = jugadores[indice_actual]
		escondites_elegidos[jugador_actual] = nombre_escondite
		siguiente_turno()
	else:
		buscar_en(nombre_escondite)

func buscar_en(nombre_escondite: String):
	intentos -= 1
	
	var encontrados_aqui = []
	for jugador in escondites_elegidos:
		if escondites_elegidos[jugador] == nombre_escondite:
			encontrados_aqui.append(jugador)
	
	if encontrados_aqui.size() > 0:
		var texto_encontrados = "¡Ajá! En el " + nombre_escondite + " estaba: " + ", ".join(encontrados_aqui)
		
		for j in encontrados_aqui:
			escondites_elegidos.erase(j)
			
		# --- VICTORIA ---
		if escondites_elegidos.is_empty():
			cerrar_minijuego("¡Fin del juego!\n¡Has encontrado a todos!\n¡EL BUSCADOR GANA!")
		
		# --- ACERTÓ PERO FALTAN JUGADORES ---
		else:
			if intentos > 0:
				texto_turno.text = texto_encontrados + " Te quedan " + str(intentos) + " vidas."
			else:
				cerrar_minijuego("¡Fin del juego!\nEncontraste a alguien, ¡pero te quedaste sin vidas!\n¡LOS QUE SE ESCONDIERON GANAN!")
			
	else:
		# --- FALLO ---
		if intentos > 0:
			texto_turno.text = "Vaya... no hay nadie en el " + nombre_escondite + ". Te quedan " + str(intentos) + " vidas."
		else:
			cerrar_minijuego("¡Fin del juego!\n¡Te has quedado sin vidas!\n¡LOS QUE SE ESCONDIERON GANAN!")
			
func cerrar_minijuego(mensaje_final: String):
	juego_terminado = true
	texto_turno.hide()
	nodo_escondites.hide()
	pantalla_fin.show()
	resultado.text = mensaje_final
	
	# Creamos un temporizador invisible de 5 segundos y esperamos a que termine
	await get_tree().create_timer(5.0).timeout
	
	
	# Para testear el minijuego suelto estoy usando quit() para que se cierre la ventana.
	# ¡CAMBIAR ESTO en la integración final! Usar queue_free() o vuestra señal de 
	# volver al tablero principal para no cerrar el juego entero.
	get_tree().quit()
