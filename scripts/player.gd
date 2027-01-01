extends CharacterBody3D

@export var move_speed := 6.0
@export var acceleration := 24.0
@export var gravity := 22.0

func _physics_process(delta: float) -> void:
    # Read physical keys directly as a reliable fallback to project InputMap actions.
    var right := Input.is_physical_key_pressed(KEY_D) or Input.get_action_strength("move_right") > 0.1
    var left := Input.is_physical_key_pressed(KEY_A) or Input.get_action_strength("move_left") > 0.1
    var back := Input.is_physical_key_pressed(KEY_S) or Input.get_action_strength("move_back") > 0.1
    var forward := Input.is_physical_key_pressed(KEY_W) or Input.get_action_strength("move_forward") > 0.1

    var input_vector := Vector2(
        float(right) - float(left),
        float(back) - float(forward)
    ).normalized()

    # Move relative to the camera so WASD remains intuitive in the isometric view.
    var active_camera := get_viewport().get_camera_3d()
    var direction := Vector3.ZERO
    if active_camera != null:
        var camera_right := active_camera.global_basis.x
        var camera_forward := -active_camera.global_basis.z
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

    # Keep the character grounded on uneven terrain and report blocked movement while debugging.
    if input_vector.length_squared() > 0.0 and get_slide_collision_count() > 0:
        var collision := get_slide_collision(0)
        if collision.get_normal().dot(Vector3.UP) < 0.45:
            push_warning("Player movement blocked by: " + str(collision.get_collider()))
