
extends CharacterBody3D

@export var speed := 6.0
@export var jump_velocity := 4.5

var gravity := 9.8

func _physics_process(delta):
    if not is_on_floor():
        velocity.y -= gravity * delta

    var input := Vector2.ZERO

    if Input.is_key_pressed(KEY_W):
        input.y -= 1
    if Input.is_key_pressed(KEY_S):
        input.y += 1
    if Input.is_key_pressed(KEY_A):
        input.x -= 1
    if Input.is_key_pressed(KEY_D):
        input.x += 1

    var direction := Vector3(input.x, 0, input.y).normalized()

    velocity.x = direction.x * speed
    velocity.z = direction.z * speed

    if Input.is_key_pressed(KEY_SPACE) and is_on_floor():
        velocity.y = jump_velocity

    move_and_slide()
