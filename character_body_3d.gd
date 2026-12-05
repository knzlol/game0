extends CharacterBody3D

const SPEED = 30.0
const JUMP_VELOCITY = 20.0
const GRAVITY = 20.0
const TURN_SPEED = 10.0

@onready var camera: Camera3D = $Camera
@onready var visual: Node3D = get_node_or_null("Visual")


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir := Input.get_vector("left", "right", "front", "back")

	var cam_basis := Basis.IDENTITY
	if camera:
		cam_basis = camera.global_transform.basis

	var forward := -cam_basis.z
	forward.y = 0.0
	forward = forward.normalized()

	var right := cam_basis.x
	right.y = 0.0
	right = right.normalized()

	var direction := right * input_dir.x + forward * input_dir.y
	if direction.length() > 1.0:
		direction = direction.normalized()

	if direction != Vector3.ZERO:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED

		var target_angle := atan2(-direction.x, -direction.z)
		if visual:
			visual.rotation.y = lerp_angle(visual.rotation.y, target_angle, TURN_SPEED * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * delta * 6.0)
		velocity.z = move_toward(velocity.z, 0.0, SPEED * delta * 6.0)

	move_and_slide()
