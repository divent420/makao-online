extends CharacterBody3D

@export var move_speed := 6.0
@export var acceleration := 24.0

func _physics_process(delta: float) -> void:
    var right := Input.is_physical_key_pressed(KEY_D) or Input.get_action_strength("move_right") > 0.1
    var left := Input.is_physical_key_pressed(KEY_A) or Input.get_action_strength("move_left") > 0.1
    var back := Input.is_physical_key_pressed(KEY_S) or Input.get_action_strength("move_back") > 0.1
    var forward := Input.is_physical_key_pressed(KEY_W) or Input.get_action_strength("move_forward") > 0.1

    var input_vector := Vector2(
        float(right) - float(left),
        float(back) - float(forward)
    ).normalized()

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

    # The generated island's trimesh is blocking CharacterBody3D movement.
    # Move horizontally directly and sample the same terrain height function
    # to keep the character grounded without relying on that collision mesh.
    global_position.x += velocity.x * delta
    global_position.z += velocity.z * delta
    var world := get_parent()
    if world != null and world.has_method("_height_at"):
        global_position.y = world.call("_height_at", global_position.x, global_position.z)
    velocity.y = 0.0
