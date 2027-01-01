extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const CharacterVisualScript = preload("res://scripts/character_visual.gd")
const WORLD_HALF := 42.0
const ISLAND_RADIUS := 36.0
const TERRAIN_RESOLUTION := 112
const SEA_LEVEL := 0.0
const CAMP_CLEAR_RADIUS := 10.0
const CAMERA_ZOOM_MIN := 7.0
const CAMERA_ZOOM_MAX := 32.0
const CAMERA_ZOOM_STEP := 1.5

@export var world_seed := 0

var player: CharacterBody3D
var camera: Camera3D
var terrain_noise := FastNoiseLite.new()
var generation_rng := RandomNumberGenerator.new()

func _ready() -> void:
    if world_seed == 0:
        generation_rng.randomize()
        world_seed = generation_rng.randi()
    generation_rng.seed = world_seed
    terrain_noise.seed = world_seed
    terrain_noise.frequency = 0.035
    terrain_noise.fractal_octaves = 4
    terrain_noise.fractal_gain = 0.48

    _setup_input()
    _make_lighting()
    _generate_island()
    _make_camp()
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

func _terrain_height(x: float, z: float) -> float:
    var radius := Vector2(x / ISLAND_RADIUS, z / ISLAND_RADIUS).length()
    var edge_falloff := maxf(0.0, 1.0 - radius)
    var broad_hills := pow(edge_falloff, 0.62) * 3.1
    var detail := terrain_noise.get_noise_2d(x, z) * edge_falloff * 1.35
    if radius > 1.0:
        return SEA_LEVEL - 2.8 - (radius - 1.0) * 5.0
    return SEA_LEVEL + 0.22 + broad_hills + detail

func _generate_island() -> void:
    var terrain_body := StaticBody3D.new()
    terrain_body.name = "ProceduralIsland"
    var surface := SurfaceTool.new()
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)

    var step := (WORLD_HALF * 2.0) / float(TERRAIN_RESOLUTION)
    for z_index in range(TERRAIN_RESOLUTION + 1):
        for x_index in range(TERRAIN_RESOLUTION + 1):
            var x := -WORLD_HALF + float(x_index) * step
            var z := -WORLD_HALF + float(z_index) * step
            var y := _terrain_height(x, z)
            var radius := Vector2(x / ISLAND_RADIUS, z / ISLAND_RADIUS).length()
            var color := Color(0.22, 0.37, 0.18)
            if radius > 0.88:
                color = Color(0.48, 0.40, 0.25)
            elif y > 3.0:
                color = Color(0.27, 0.40, 0.22)
            surface.set_color(color)
            surface.add_vertex(Vector3(x, y, z))

    var row := TERRAIN_RESOLUTION + 1
    for z_index in range(TERRAIN_RESOLUTION):
        for x_index in range(TERRAIN_RESOLUTION):
            var a := z_index * row + x_index
            var b := a + 1
            var c := a + row
            var d := c + 1
            surface.add_index(a)
            surface.add_index(c)
            surface.add_index(b)
            surface.add_index(b)
            surface.add_index(c)
            surface.add_index(d)

    surface.generate_normals()
    var terrain_mesh := surface.commit()
    var terrain_instance := MeshInstance3D.new()
    terrain_instance.name = "TerrainMesh"
    terrain_instance.mesh = terrain_mesh
    var terrain_material := StandardMaterial3D.new()
    terrain_material.vertex_color_use_as_albedo = true
    terrain_material.roughness = 1.0
    terrain_instance.material_override = terrain_material
    terrain_body.add_child(terrain_instance)

    var collision := CollisionShape3D.new()
    collision.shape = terrain_mesh.create_trimesh_shape()
    terrain_body.add_child(collision)
    add_child(terrain_body)

    _make_ocean()
    _make_forest()

func _make_ocean() -> void:
    var ocean := MeshInstance3D.new()
    ocean.name = "SurroundingOcean"
    var plane := PlaneMesh.new()
    plane.size = Vector2(150.0, 150.0)
    ocean.mesh = plane
    ocean.position.y = SEA_LEVEL
    var water := StandardMaterial3D.new()
    water.albedo_color = Color(0.035, 0.24, 0.34)
    water.roughness = 0.24
    water.metallic = 0.12
    water.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
    ocean.material_override = water
    add_child(ocean)

func _make_tree(at: Vector3, tree_scale: float) -> void:
    var tree := StaticBody3D.new()
    tree.position = at
    var trunk := MeshInstance3D.new()
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.22 * tree_scale
    trunk_mesh.bottom_radius = 0.34 * tree_scale
    trunk_mesh.height = 2.0 * tree_scale
    trunk.mesh = trunk_mesh
    var bark := StandardMaterial3D.new()
    bark.albedo_color = Color(0.29, 0.16, 0.09)
    bark.roughness = 1.0
    trunk.material_override = bark
    trunk.position.y = tree_scale
    tree.add_child(trunk)

    var canopy := MeshInstance3D.new()
    var canopy_mesh := SphereMesh.new()
    canopy_mesh.radius = 1.25 * tree_scale
    canopy_mesh.height = 2.25 * tree_scale
    canopy.mesh = canopy_mesh
    var leaves := StandardMaterial3D.new()
    leaves.albedo_color = Color(
        generation_rng.randf_range(0.09, 0.16),
        generation_rng.randf_range(0.28, 0.43),
        generation_rng.randf_range(0.12, 0.19)
    )
    leaves.roughness = 1.0
    canopy.material_override = leaves
    canopy.position.y = 2.45 * tree_scale
    tree.add_child(canopy)

    var hit := CollisionShape3D.new()
    var hit_shape := CylinderShape3D.new()
    hit_shape.radius = 0.48 * tree_scale
    hit_shape.height = 2.0 * tree_scale
    hit.shape = hit_shape
    hit.position.y = tree_scale
    tree.add_child(hit)
    add_child(tree)

func _make_rock(at: Vector3, rock_scale: float) -> void:
    var rock := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = rock_scale
    mesh.height = rock_scale * 1.25
    rock.mesh = mesh
    rock.position = at + Vector3(0.0, rock_scale * 0.35, 0.0)
    rock.scale = Vector3(1.3, 0.75, 1.0)
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.30, 0.33, 0.32)
    material.roughness = 1.0
    rock.material_override = material
    add_child(rock)

func _make_forest() -> void:
    # Seeded placement makes the same world seed recreate the same island.
    for i in range(190):
        var angle := generation_rng.randf_range(0.0, TAU)
        var distance := sqrt(generation_rng.randf()) * (ISLAND_RADIUS - 3.0)
        var x := cos(angle) * distance
        var z := sin(angle) * distance
        if Vector2(x, z).length() < CAMP_CLEAR_RADIUS:
            continue
        if _terrain_height(x, z) < SEA_LEVEL + 0.65:
            continue
        var scale := generation_rng.randf_range(0.75, 1.35)
        _make_tree(Vector3(x, _terrain_height(x, z), z), scale)

    for i in range(65):
        var angle := generation_rng.randf_range(0.0, TAU)
        var distance := generation_rng.randf_range(ISLAND_RADIUS - 5.0, ISLAND_RADIUS + 2.0)
        var x := cos(angle) * distance
        var z := sin(angle) * distance
        if _terrain_height(x, z) > SEA_LEVEL - 0.1:
            _make_rock(Vector3(x, _terrain_height(x, z), z), generation_rng.randf_range(0.35, 1.0))

func _make_tent(at: Vector3, tint: Color, rotation_y: float) -> void:
    var tent := Node3D.new()
    tent.position = at
    tent.rotation.y = rotation_y
    add_child(tent)

    var fabric := StandardMaterial3D.new()
    fabric.albedo_color = tint
    fabric.roughness = 1.0
    for side in [-1.0, 1.0]:
        var panel := MeshInstance3D.new()
        var panel_mesh := BoxMesh.new()
        panel_mesh.size = Vector3(1.55, 1.7, 0.10)
        panel.mesh = panel_mesh
        panel.material_override = fabric
        panel.position = Vector3(0.0, 0.78, side * 0.48)
        panel.rotation.x = side * deg_to_rad(48.0)
        tent.add_child(panel)

func _make_campfire(at: Vector3) -> void:
    var fire := Node3D.new()
    fire.name = "CentralCampfire"
    fire.position = at
    add_child(fire)

    var log_material := StandardMaterial3D.new()
    log_material.albedo_color = Color(0.22, 0.11, 0.055)
    for angle in [0.0, PI * 0.5]:
        var log := MeshInstance3D.new()
        var log_mesh := CylinderMesh.new()
        log_mesh.top_radius = 0.11
        log_mesh.bottom_radius = 0.11
        log_mesh.height = 1.25
        log.mesh = log_mesh
        log.material_override = log_material
        log.position.y = 0.12
        log.rotation.z = PI * 0.5
        log.rotation.y = angle
        fire.add_child(log)

    var flame := MeshInstance3D.new()
    var flame_mesh := SphereMesh.new()
    flame_mesh.radius = 0.32
    flame_mesh.height = 0.75
    flame.mesh = flame_mesh
    flame.position.y = 0.48
    var flame_material := StandardMaterial3D.new()
    flame_material.albedo_color = Color(1.0, 0.34, 0.045)
    flame_material.emission_enabled = true
    flame_material.emission = Color(1.0, 0.16, 0.015)
    flame_material.emission_energy_multiplier = 2.0
    flame.material_override = flame_material
    fire.add_child(flame)

    var light := OmniLight3D.new()
    light.position.y = 1.1
    light.light_color = Color(1.0, 0.48, 0.18)
    light.light_energy = 1.8
    light.omni_range = 9.0
    fire.add_child(light)

func _make_camp() -> void:
    var camp_y := _terrain_height(0.0, 0.0)
    _make_campfire(Vector3(0.0, camp_y, 0.0))
    _make_tent(Vector3(-4.0, _terrain_height(-4.0, -2.0), -2.0), Color(0.48, 0.25, 0.13), 0.4)
    _make_tent(Vector3(4.0, _terrain_height(4.0, -2.0), -2.0), Color(0.30, 0.36, 0.43), -0.5)
    _make_tent(Vector3(-3.2, _terrain_height(-3.2, 3.8), 3.8), Color(0.42, 0.39, 0.24), 0.8)
    _make_tent(Vector3(3.8, _terrain_height(3.8, 3.0), 3.0), Color(0.38, 0.20, 0.14), -0.8)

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
    player.position = Vector3(0.0, _terrain_height(0.0, 0.0) + 0.1, 6.0)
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
    label.text = "EVERWORLD  •  Procedural island  •  WASD to move  •  Mouse wheel to zoom"
    label.position = Vector2(22.0, 18.0)
    label.add_theme_font_size_override("font_size", 20)
    label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78))
    layer.add_child(label)
    add_child(layer)
