extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const CharacterVisualScript = preload("res://scripts/character_visual.gd")
const WORLD_HALF := 22.0
const CAMERA_ZOOM_MIN := 7.0
const CAMERA_ZOOM_MAX := 32.0
const CAMERA_ZOOM_STEP := 1.5

var player: CharacterBody3D
var camera: Camera3D

func _ready() -> void:
    _setup_input()
    _make_lighting()
    _make_ground()
    _make_forest()
    _make_player()
    _make_camera()
    _make_ui()

func _setup_input() -> void:
    var keys := {
        "move_forward": KEY_W,
        "move_back": KEY_S,
        "move_left": KEY_A,
        "move_right": KEY_D
    }
    for action in keys:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        var event := InputEventKey.new()
        event.physical_keycode = keys[action]
        InputMap.action_add_event(action, event)

func _unhandled_input(event: InputEvent) -> void:
    if not is_instance_valid(camera):
        return
    if event is InputEventMouseButton and event.pressed:
        if event.button_index == MOUSE_BUTTON_WHEEL_UP:
            camera.size = maxf(CAMERA_ZOOM_MIN, camera.size - CAMERA_ZOOM_STEP)
            get_viewport().set_input_as_handled()
        elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            camera.size = minf(CAMERA_ZOOM_MAX, camera.size + CAMERA_ZOOM_STEP)
            get_viewport().set_input_as_handled()
    elif event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_EQUAL or event.keycode == KEY_KP_ADD:
            camera.size = maxf(CAMERA_ZOOM_MIN, camera.size - CAMERA_ZOOM_STEP)
            get_viewport().set_input_as_handled()
        elif event.keycode == KEY_MINUS or event.keycode == KEY_KP_SUBTRACT:
            camera.size = minf(CAMERA_ZOOM_MAX, camera.size + CAMERA_ZOOM_STEP)
            get_viewport().set_input_as_handled()

func _make_lighting() -> void:
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -35, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)

func _make_ground() -> void:
    var ground := StaticBody3D.new()
    ground.name = "Ground"
    var mesh := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(WORLD_HALF * 2.0, WORLD_HALF * 2.0)
    mesh.mesh = plane
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.24, 0.39, 0.22)
    material.roughness = 1.0
    mesh.material_override = material
    ground.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(WORLD_HALF * 2.0, 0.5, WORLD_HALF * 2.0)
    collision.shape = shape
    collision.position.y = -0.25
    ground.add_child(collision)
    add_child(ground)

func _make_tree(at: Vector3, tree_scale: float = 1.0) -> void:
    var tree := StaticBody3D.new()
    tree.position = at
    var trunk := MeshInstance3D.new()
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.28 * tree_scale
    trunk_mesh.bottom_radius = 0.38 * tree_scale
    trunk_mesh.height = 2.2 * tree_scale
    trunk.mesh = trunk_mesh
    var bark := StandardMaterial3D.new()
    bark.albedo_color = Color(0.30, 0.17, 0.10)
    bark.roughness = 1.0
    trunk.material_override = bark
    trunk.position.y = 1.1 * tree_scale
    tree.add_child(trunk)
    var canopy := MeshInstance3D.new()
    var canopy_mesh := SphereMesh.new()
    canopy_mesh.radius = 1.35 * tree_scale
    canopy_mesh.height = 2.4 * tree_scale
    canopy.mesh = canopy_mesh
    var leaves := StandardMaterial3D.new()
    leaves.albedo_color = Color(0.13, 0.34 + randf() * 0.08, 0.16)
    leaves.roughness = 1.0
    canopy.material_override = leaves
    canopy.position.y = 2.65 * tree_scale
    tree.add_child(canopy)
    var hit := CollisionShape3D.new()
    var hit_shape := CylinderShape3D.new()
    hit_shape.radius = 0.55 * tree_scale
    hit_shape.height = 2.2 * tree_scale
    hit.shape = hit_shape
    hit.position.y = 1.1 * tree_scale
    tree.add_child(hit)
    add_child(tree)

func _make_forest() -> void:
    randomize()
    for i in range(46):
        var x := randf_range(-WORLD_HALF + 2.5, WORLD_HALF - 2.5)
        var z := randf_range(-WORLD_HALF + 2.5, WORLD_HALF - 2.5)
        if Vector2(x, z).length() < 7.0:
            continue
        _make_tree(Vector3(x, 0.0, z), randf_range(0.8, 1.2))

func _make_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PlayerScript)

    var visual := Node3D.new()
    visual.name = "CharacterVisual"
    visual.set_script(CharacterVisualScript)
    player.add_child(visual)

    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.34
    shape.height = 1.75
    collision.shape = shape
    collision.position.y = 0.88
    player.add_child(collision)
    player.position = Vector3.ZERO
    add_child(player)

func _make_camera() -> void:
    camera = Camera3D.new()
    camera.name = "IsometricCamera"
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = 23.0
    camera.position = Vector3(12.0, 15.0, 12.0)
    camera.look_at(Vector3.ZERO, Vector3.UP)
    add_child(camera)
    camera.current = true

func _process(delta: float) -> void:
    if is_instance_valid(player) and is_instance_valid(camera):
        var target := player.global_position + Vector3(12.0, 15.0, 12.0)
        camera.global_position = camera.global_position.lerp(target, 1.0 - exp(-5.0 * delta))
        camera.look_at(player.global_position, Vector3.UP)

func _make_ui() -> void:
    var layer := CanvasLayer.new()
    var label := Label.new()
    label.text = "EVERWORLD  •  WASD to move  •  Mouse wheel to zoom"
    label.position = Vector2(22.0, 18.0)
    label.add_theme_font_size_override("font_size", 20)
    label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78))
    layer.add_child(label)
    add_child(layer)
