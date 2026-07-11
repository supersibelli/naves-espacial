extends CharacterBody2D

@export var velocidad_max: float = 200.0
@export var rotacion_velocidad: float = 2.0

signal game_over

func _ready():
	if $Sprite2D.texture == null:
		$Sprite2D.texture = _crear_textura_nave()
		$Sprite2D.scale = Vector2(0.5, 0.5)

func _crear_textura_nave():
	var image = Image.create(32, 32, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	image.draw_polygon(
		[Vector2(16, 0), Vector2(0, 32), Vector2(32, 32)],
		[Color.WHITE]
	)
	return ImageTexture.create_from_image(image)

func _physics_process(delta):
	if Input.is_action_pressed("ui_left"):
		rotation -= rotacion_velocidad * delta
	if Input.is_action_pressed("ui_right"):
		rotation += rotacion_velocidad * delta
	
	var direccion = Vector2(1, 0).rotated(rotation)
	if Input.is_action_pressed("ui_up"):
		velocity = direccion * velocidad_max
	else:
		velocity = Vector2.ZERO
	
	# Actualizar velocímetro (busca el nodo en el árbol)
	var velocimetro = get_node("/root/Main/Cabina/Cabina/Velocimetro")
	var label_velocidad = get_node("/root/Main/Cabina/Cabina/LabelVelocidad")
	
	if velocimetro:
		var velocidad_actual = velocity.length() / velocidad_max * 100
		velocimetro.value = velocidad_actual
		if label_velocidad:
			label_velocidad.text = "VELOCIDAD: %d%%" % int(velocidad_actual)
	
	move_and_slide()

func _on_body_entered(body):
	if body.is_in_group("asteroide"):
		emit_signal("game_over")
		queue_free()
