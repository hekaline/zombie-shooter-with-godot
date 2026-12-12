extends CharacterBody3D


const SPEED = 8.0
const JUMP_VELOCITY = 6.0
const SENSITIVITY = 0.003

@onready var head: Node3D = $Head
@onready var aim_ray: RayCast3D = $Head/Camera3D/RayCast3D

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var rel: Vector2 = event.relative
		rotate_y(-rel.x * SENSITIVITY)
		head.rotate_x(-rel.y * SENSITIVITY)
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-85), deg_to_rad(85))


func _physics_process(delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector(
		"move_left", "move_right", "move_forward", "move_backward");
	var direction := (transform.basis * 
		Vector3(input_dir.x, 0, input_dir.y)).normalized()
	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	
	
	# add the gravity
	if not is_on_floor():
		velocity.y += get_gravity().y * delta
	elif Input.is_action_just_pressed("ui_accept"):
		velocity.y = JUMP_VELOCITY
		
	move_and_slide()
