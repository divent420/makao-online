extends CharacterBody3D

@export var move_speed := 6.0
@export var acceleration := 24.0
@export var gravity := 22.0

func _physics_process(delta: float) -> void:
    var input_vector := Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    ).normalized()

    # Move relative to the camera so W always travels toward the top of the screen.
    var camera := get_viewport().get_camera_3d()
    var direction := Vector3.ZERO
    if camera:
        var camera_right := camera.global_basis.x
        var camera_forward := -camera.global_basis.z
        camera_right.y = 0.0
        camera_forward.y = 0.0
        camera_right = camera_right.normalized()
        camera_forward = camera_forward.normalized()
        direction = camera_right * input_vector.x + camera_forward * -input_vector.y
    else:
        direction = Vector3(input_vector.x, 0.0, input_vector.y)

    direction = direction.normalized()
    velocity.x = move_toward(velocity.x, direction.x * move_speed, acceleration * delta)
    velocity.z = move_toward(velocity.z, direction.z * move_speed, acceleration * delta)

    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0

    move_and_slide()
