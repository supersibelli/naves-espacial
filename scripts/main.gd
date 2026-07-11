extends Node2D

# Tiempo entre asteroides (segundos)
@export var tiempo_entre_asteroides: float = 3.0

# Referencias
var nave: CharacterBody2D
var tiempo_restante: float = 0.0
var puntuacion: int = 0

func _ready():
	# Cargar escenas dinámicamente
	var escena_espacio = load("res://scenes/espacio.tscn")
	var escena_nave = load("res://scenes/nave.tscn")
	var escena_cabina = load("res://scenes/cabina.tscn")
	
	# Instanciar espacio (fondo estático)
	if escena_espacio:
		var espacio = escena_espacio.instantiate()
		$Espacio.add_child(espacio)
		
		# Crear textura de estrellas estática
		var estrellas_texture = _crear_textura_estrellas()
		var estrellas_sprite = espacio.get_node("Estrellas")
		if estrellas_sprite:
			estrellas_sprite.texture = estrellas_texture
			estrellas_sprite.scale = Vector2(2, 2)
	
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

func _crear_textura_estrellas():
	var image = Image.create(400, 300, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.05, 0.05, 0.1, 1))
	
	# Dibujar estrellas estáticas (puntos blancos)
	for i in range(100):
		var x = randi_range(0, 399)
		var y = randi_range(0, 299)
		image.set_pixel(x, y, Color.WHITE)
	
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
	
	# Posición aleatoria en los bordes de la pantalla
	var viewport_size = get_viewport_rect().size
	var lado = randi_range(0, 3)
	
	match lado:
		0:
			asteroide.position = Vector2(randf_range(0, viewport_size.x), 0)
			asteroide.linear_velocity = Vector2(randf_range(-30, 30), randf_range(30, 80))
		1:
			asteroide.position = Vector2(viewport_size.x, randf_range(0, viewport_size.y))
			asteroide.linear_velocity = Vector2(randf_range(-80, -30), randf_range(-30, 30))
		2:
			asteroide.position = Vector2(randf_range(0, viewport_size.x), viewport_size.y)
			asteroide.linear_velocity = Vector2(randf_range(-30, 30), randf_range(-80, -30))
		3:
			asteroide.position = Vector2(0, randf_range(0, viewport_size.y))
			asteroide.linear_velocity = Vector2(randf_range(30, 80), randf_range(-30, 30))
	
	add_child(asteroide)

func _on_game_over():
	var mensaje = Label.new()
	mensaje.text = "GAME OVER\nPuntuación: %d" % puntuacion
	mensaje.position = Vector2(400, 300)
	mensaje.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(mensaje)
	get_tree().paused = true
