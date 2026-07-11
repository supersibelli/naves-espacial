extends Node2D

# Tiempo entre asteroides (segundos)
@export var tiempo_entre_asteroides: float = 2.0

# Referencias
var nave: CharacterBody2D
var tiempo_restante: float = 0.0
var puntuacion: int = 0

func _ready():
	# Cargar escenas dinámicamente (sin preload)
	var escena_espacio = load("res://scenes/espacio.tscn")
	var escena_nave = load("res://scenes/nave.tscn")
	var escena_cabina = load("res://scenes/cabina.tscn")
	var escena_asteroide = load("res://scenes/asteroide.tscn")
	
	# Instanciar espacio
	if escena_espacio:
		var espacio = escena_espacio.instantiate()
		$Espacio.add_child(espacio)
		_crear_fondo_espacio(espacio)
	
	# Instanciar nave
	if escena_nave:
		var nave_instancia = escena_nave.instantiate()
		$Nave.add_child(nave_instancia)
		nave = nave_instancia
		nave.connect("game_over", _on_game_over)
	
	# Instanciar cabina
	if escena_cabina:
		var cabina = escena_cabina.instantiate()
		$Cabina.add_child(cabina)
	
	tiempo_restante = tiempo_entre_asteroides

func _crear_fondo_espacio(espacio: Node2D):
	var estrellas_lejanas = espacio.get_node("EstrellasLejanas")
	if estrellas_lejanas:
		for i in range(50):
			var estrella = Sprite2D.new()
			estrella.texture = _crear_textura_estrella()
			estrella.position = Vector2(randf_range(0, 1024), randf_range(0, 768))
			estrella.scale = Vector2(randf_range(0.1, 0.3), randf_range(0.1, 0.3))
			estrellas_lejanas.add_child(estrella)
	
	var estrellas_cercanas = espacio.get_node("EstrellasCercanas")
	if estrellas_cercanas:
		for i in range(30):
			var estrella = Sprite2D.new()
			estrella.texture = _crear_textura_estrella()
			estrella.position = Vector2(randf_range(0, 1024), randf_range(0, 768))
			estrella.scale = Vector2(randf_range(0.3, 0.6), randf_range(0.3, 0.6))
			estrellas_cercanas.add_child(estrella)

func _crear_textura_estrella():
	var image = Image.create(4, 4, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	image.set_pixel(1, 1, Color.WHITE)
	image.set_pixel(2, 1, Color.WHITE)
	image.set_pixel(1, 2, Color.WHITE)
	image.set_pixel(2, 2, Color.WHITE)
	return ImageTexture.create_from_image(image)

func _process(delta):
	tiempo_restante -= delta
	if tiempo_restante <= 0:
		_crear_asteroide()
		tiempo_restante = tiempo_entre_asteroides

func _crear_asteroide():
	var escena_asteroide = load("res://scenes/asteroide.tscn")
	if escena_asteroide == null:
		return
	
	var asteroide = escena_asteroide.instantiate()
	var viewport_size = get_viewport_rect().size
	var lado = randi_range(0, 3)
	
	match lado:
		0:
			asteroide.position = Vector2(randf_range(0, viewport_size.x), 0)
			asteroide.linear_velocity = Vector2(randf_range(-50, 50), randf_range(50, 150))
		1:
			asteroide.position = Vector2(viewport_size.x, randf_range(0, viewport_size.y))
			asteroide.linear_velocity = Vector2(randf_range(-150, -50), randf_range(-50, 50))
		2:
			asteroide.position = Vector2(randf_range(0, viewport_size.x), viewport_size.y)
			asteroide.linear_velocity = Vector2(randf_range(-50, 50), randf_range(-150, -50))
		3:
			asteroide.position = Vector2(0, randf_range(0, viewport_size.y))
			asteroide.linear_velocity = Vector2(randf_range(50, 150), randf_range(-50, 50))
	
	add_child(asteroide)

func _on_game_over():
	var mensaje = Label.new()
	mensaje.text = "GAME OVER\nPuntuación: %d" % puntuacion
	mensaje.position = Vector2(400, 300)
	mensaje.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(mensaje)
	get_tree().paused = true
