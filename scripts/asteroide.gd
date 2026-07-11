extends RigidBody2D

# Script para el asteroide

func _ready():
	# Asignar grupo para detección de colisiones
	add_to_group("asteroide")
	
	# Si no hay textura, crear un placeholder (círculo gris)
	if $Sprite2D.texture == null:
		var texture = ImageTexture.create_from_image(_crear_textura_asteroide())
		$Sprite2D.texture = texture
		$Sprite2D.scale = Vector2(0.5, 0.5)
	
	# Iniciar timer para auto-destruirse si no choca
	$Timer.start()

func _crear_textura_asteroide() -> Image:
	var image = Image.create(32, 32, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))  # Transparente
	
	# Dibujar un círculo gris (asteroide)
	image.draw_circle(Vector2(16, 16), 15, Color(0.5, 0.5, 0.5, 1))
	
	# Añadir algunos detalles aleatorios
	for i in range(5):
		var x = randf_range(10, 22)
		var y = randf_range(10, 22)
		image.set_pixel(x, y, Color(0.7, 0.7, 0.7, 1))
	
	return image

func _on_timer_timeout():
	queue_free()  # Auto-destruir después de 10 segundos

func _on_body_entered(body):
	if body.name == "Nave":
		queue_free()
