extends RigidBody2D

func _ready():
	add_to_group("asteroide")
	
	# Crear textura de asteroide si no existe
	if $Sprite2D.texture == null:
		$Sprite2D.texture = _crear_textura_asteroide()
		$Sprite2D.scale = Vector2(0.5, 0.5)
	
	# Iniciar timer
	$Timer.start()

func _crear_textura_asteroide():
	var image = Image.create(32, 32, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	image.draw_circle(Vector2(16, 16), 15, Color(0.5, 0.5, 0.5, 1))
	for i in range(5):
		image.set_pixel(
			Vector2(randf_range(10, 22), randf_range(10, 22)),
			Color(0.7, 0.7, 0.7, 1)
		)
	return ImageTexture.create_from_image(image)

func _on_timer_timeout():
	queue_free()
