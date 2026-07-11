extends CharacterBody2D

# Velocidad de movimiento y rotación
@export var velocidad_max: float = 200.0
@export var rotacion_velocidad: float = 2.0

# Referencias a los instrumentos de la cabina
@onready var velocimetro: ProgressBar = get_node("/root/Main/Cabina/PanelInstruments/Velocimetro")
@onready var label_velocidad: Label = get_node("/root/Main/Cabina/PanelInstruments/LabelVelocidad")
@onready var aguja_brujula: Sprite2D = get_node("/root/Main/Cabina/PanelInstruments/Brújula/Aguja")
@onready var radar_punto: Sprite2D = get_node("/root/Main/Cabina/PanelInstruments/Radar/PuntoRadar")

# Señal para game over
signal game_over

func _ready():
	# Conectar la señal de colisión
	$CollisionShape2D.body_entered.connect(_on_body_entered)
	
	# Si no hay textura, crear un placeholder (triángulo blanco)
	if $Sprite2D.texture == null:
		var texture = ImageTexture.create_from_image(_crear_textura_nave())
		$Sprite2D.texture = texture
		$Sprite2D.scale = Vector2(0.5, 0.5)

func _crear_textura_nave() -> Image:
	var image = Image.create(32, 32, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))  # Transparente
	
	# Dibujar un triángulo blanco (nave)
	var puntos = [
		Vector2(16, 0),   # Punta
		Vector2(0, 32),   # Izquierda
		Vector2(32, 32)  # Derecha
	]
	image.draw_polygon(puntos, [Color.WHITE])
	
	return image

func _physics_process(delta):
	# Rotación con flechas izquierda/derecha
	if Input.is_action_pressed("ui_left"):
		rotation -= rotacion_velocidad * delta
	if Input.is_action_pressed("ui_right"):
		rotation += rotacion_velocidad * delta
	
	# Movimiento hacia adelante con flecha arriba
	var direccion = Vector2(1, 0).rotated(rotation)
	if Input.is_action_pressed("ui_up"):
		velocity = direccion * velocidad_max
	else:
		velocity = Vector2.ZERO  # Frena si no aceleras
	
	# Actualizar instrumentos
	if velocimetro:
		var velocidad_actual = velocity.length() / velocidad_max * 100
		velocimetro.value = velocidad_actual
		label_velocidad.text = "VELOCIDAD: %d%%" % int(velocidad_actual)
	
	if aguja_brujula:
		aguja_brujula.rotation = rotation
	
	# Actualizar radar (simular punto en movimiento)
	if radar_punto:
		var tiempo = Time.get_ticks_msec() / 1000.0
		radar_punto.position = Vector2(
			100 + 50 * sin(tiempo * 0.5),
			100 + 50 * cos(tiempo * 0.3)
		)
	
	move_and_slide()

func _on_body_entered(body):
	if body.is_in_group("asteroide"):
		emit_signal("game_over")
		queue_free()  # Destruye la nave
