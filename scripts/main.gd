extends Node2D

# Escena del asteroide para instanciar
@export var escena_asteroide: PackedScene

# Tiempo entre asteroides (segundos)
@export var tiempo_entre_asteroides: float = 2.0

# Referencia a la nave
@onready var nave: Node2D = $Nave

# Tiempo restante para el próximo asteroide
var tiempo_restante: float = 0.0

# Contador de asteroides destruidos (para puntuación)
var puntuacion: int = 0

func _ready():
	# Cargar la escena del asteroide si no está asignada
	if escena_asteroide == null:
		escena_asteroide = load("res://scenes/asteroide.tscn")
	
	# Conectar la señal de game over
	if nave.has_node("Nave"):
		var nave_body = nave.get_node("Nave")
		if nave_body:
			nave_body.connect("game_over", _on_game_over)
	
	tiempo_restante = tiempo_entre_asteroides
	
	# Iniciar el fondo de espacio
	var espacio = $Espacio
	if espacio:
		_crear_fondo_espacio(espacio)

func _crear_fondo_espacio(espacio: Node2D):
	# Crear estrellas lejanas (puntos blancos)
	var estrellas_lejanas = espacio.get_node("EstrellasLejanas")
	if estrellas_lejanas:
		for i in range(50):
			var estrella = Sprite2D.new()
			estrella.texture = _crear_textura_estrella()
			estrella.position = Vector2(
				randf_range(0, 1024),
				randf_range(0, 768)
			)
			estrella.scale = Vector2(randf_range(0.1, 0.3), randf_range(0.1, 0.3))
			estrellas_lejanas.add_child(estrella)
	
	# Crear estrellas cercanas (más grandes)
	var estrellas_cercanas = espacio.get_node("EstrellasCercanas")
	if estrellas_cercanas:
		for i in range(30):
			var estrella = Sprite2D.new()
			estrella.texture = _crear_textura_estrella()
			estrella.position = Vector2(
				randf_range(0, 1024),
				randf_range(0, 768)
			)
			estrella.scale = Vector2(randf_range(0.3, 0.6), randf_range(0.3, 0.6))
			estrellas_cercanas.add_child(estrella)

func _crear_textura_estrella() -> Texture2D:
	var image = Image.create(4, 4, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	image.set_pixel(1, 1, Color.WHITE)
	image.set_pixel(2, 1, Color.WHITE)
	image.set_pixel(1, 2, Color.WHITE)
	image.set_pixel(2, 2, Color.WHITE)
	return ImageTexture.create_from_image(image)

func _process(delta):
	# Generar asteroides periódicamente
	tiempo_restante -= delta
	if tiempo_restante <= 0 and escena_asteroide:
		_crear_asteroide()
		tiempo_restante = tiempo_entre_asteroides

func _crear_asteroide():
	if escena_asteroide == null:
		return
	
	var asteroide = escena_asteroide.instantiate()
	
	# Posición aleatoria en los bordes de la pantalla
	var viewport_size = get_viewport_rect().size
	var lado = randi_range(0, 3)  # 0: arriba, 1: derecha, 2: abajo, 3: izquierda
	
	match lado:
		0:  # Arriba
			asteroide.position = Vector2(randf_range(0, viewport_size.x), 0)
			asteroide.linear_velocity = Vector2(randf_range(-50, 50), randf_range(50, 150))
		1:  # Derecha
			asteroide.position = Vector2(viewport_size.x, randf_range(0, viewport_size.y))
			asteroide.linear_velocity = Vector2(randf_range(-150, -50), randf_range(-50, 50))
		2:  # Abajo
			asteroide.position = Vector2(randf_range(0, viewport_size.x), viewport_size.y)
			asteroide.linear_velocity = Vector2(randf_range(-50, 50), randf_range(-150, -50))
		3:  # Izquierda
			asteroide.position = Vector2(0, randf_range(0, viewport_size.y))
			asteroide.linear_velocity = Vector2(randf_range(50, 150), randf_range(-50, 50))
	
	add_child(asteroide)

func _on_game_over():
	# Mostrar mensaje de Game Over
	var mensaje = Label.new()
	mensaje.text = "GAME OVER\nPuntuación: %d" % puntuacion
	mensaje.position = Vector2(400, 300)
	mensaje.horizontal_alignment = Label.HORIZONTAL_ALIGNMENT_CENTER
	add_child(mensaje)
	
	# Pausar el juego
	get_tree().paused = true
