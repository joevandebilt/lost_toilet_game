class_name Player
extends CharacterBody3D


const MAX_ANGLE_LOOK_UP := deg_to_rad(70)
const MAX_ANGLE_LOOK_DOWN := deg_to_rad(-70)

#Looking
@export var MOUSE_SENSITIVITY: float = 0.002

#Moving
@export var ACCELERATION: float = 30.0
@export var RUN_SPEED: float = 5.0
@export var SPEED: float = 2.5

#Jumping
@export var JUMP_VELOCITY: float = 4.5
@export var GRAVITY: float = 0.98

@onready var camera: Camera3D = %Camera

var input_dir := Vector2.ZERO
var sprinting := false

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x*MOUSE_SENSITIVITY)
		camera.rotate_x(-event.relative.y*MOUSE_SENSITIVITY)
		camera.rotation.x = clampf(camera.rotation.x, MAX_ANGLE_LOOK_DOWN, MAX_ANGLE_LOOK_UP)

func _process(delta: float) -> void:
	input_dir = Input.get_vector("strafe_left", "strafe_right", "back", "forward")
	sprinting = Input.is_action_pressed("run")
	

func _physics_process(delta: float) -> void:
	check_jump_input()
	process_gravity()
	
	var input_3d_space := Vector3(input_dir.x, 0, -input_dir.y)
	var desired_velocity = transform.basis * input_3d_space * (RUN_SPEED if sprinting else SPEED)
	
	if input_3d_space == Vector3.ZERO:
		velocity.x = move_toward(velocity.x, 0, ACCELERATION * delta)
		velocity.z = move_toward(velocity.z, 0, ACCELERATION * delta)
	else:
		velocity.x = move_toward(velocity.x, desired_velocity.x, ACCELERATION * delta)
		velocity.z = move_toward(velocity.z, desired_velocity.z, ACCELERATION * delta)
		
	move_and_slide()

func check_jump_input() -> void:
	if is_on_floor() and Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY

func process_gravity() -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY
