extends CharacterBody3D
#-------------------------------------------------------------------------------
	## DECLARACION DE CAMARA Y CABEZA COMO VARIABLES
@onready var camera = $PivoteCabeza/Camera3D
@onready var head = $PivoteCabeza
#-------------------------------------------------------------------------------
	##CONSTANTES GENERALES
const SPEED = 5.5
const JUMP_SPEED = 5
const GRAVITY = 10
const MOUSE_SENSITIVITY = 0.2
const ACCEL = 8.0
#-------------------------------------------------------------------------------
	##VELOCIDAD EN EL MOMENTO
var currentvel = Vector3.ZERO
var velocity_y = 0
#-------------------------------------------------------------------------------
	##VARIAVLES DEL MOVIMIENTO DE CABEZA (FRECUENCIA Y AMPLITUD DEL MOV)
const BOB_FREQ = 0.065
const BOB_AMP = 0.05
var bob_speed = 0.0
#-------------------------------------------------------------------------------
	##INICIALIZACION DE LA CAPTURA DE MOVIMIENTO DEL MOUSE PARA LA CAMARA
func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
#-------------------------------------------------------------------------------
	##MOVIMIENTO Y DIRECCION DEL JUGADOR
func _physics_process(delta: float) -> void:
	var dir_x = Input.get_action_strength("D") - Input.get_action_strength("A")
	var dir_z = Input.get_action_strength("S") - Input.get_action_strength("W")
	var input_dir = Vector2(dir_x, dir_z).normalized()
#-------------------------------------------------------------------------------
	##ACELERACION Y DESACELERACION
	var target_velocity = (global_transform.basis.x * input_dir.x + global_transform.basis.z * input_dir.y) * SPEED
	currentvel = currentvel.lerp(target_velocity, ACCEL * delta)
	velocity.x = currentvel.x
	velocity.z = currentvel.z
#-------------------------------------------------------------------------------
	##SALTO Y VERIFICACION DE QUE ESTE TOCANDO UN SUELO
	if is_on_floor():
		if Input.is_action_just_pressed("ui_accept"):
			velocity_y = JUMP_SPEED
		else:
			velocity_y = 0
	else:
		velocity_y -= GRAVITY * delta
	
	velocity.y = velocity_y
	move_and_slide()
#-------------------------------------------------------------------------------
	##MOVIMIENTO DE LA CAMARA CON EL MOUSE
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		head.rotate_x(deg_to_rad(event.relative.y * -MOUSE_SENSITIVITY))
		head.rotation_degrees.x = clamp(head.rotation_degrees.x, -90, 60)
		self.rotate_y(deg_to_rad(event.relative.x * -MOUSE_SENSITIVITY))
	## MOVIMIENTO DE CABEZA
func _process(delta: float) -> void:
	bob_speed += delta + velocity.length() * float(is_on_floor())
	camera.position = headbob(bob_speed)
#-------------------------------------------------------------------------------
	##BALANCEO DE LA CABEZA
func headbob(speed) -> Vector3:
	var pos = Vector3.ZERO
	pos.y = sin(speed * BOB_FREQ) * BOB_AMP
	pos.x = cos(speed * BOB_FREQ / 2) * BOB_AMP
	return pos
