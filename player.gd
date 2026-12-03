extends CharacterBody3D

@export var speed: float = 6.0
@export var jump_velocity: float = 4.5

var gravity: float = 9.8

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta

    var input_vector := Vector2.ZERO
    input_vector.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
    input_vector.y = Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    input_vector = input_vector.normalized()

    var direction := Vector3(input_vector.x, 0.0, input_vector.y)
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed

    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = jump_velocity

    move_and_slide()
