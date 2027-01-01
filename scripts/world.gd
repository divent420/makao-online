extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const CharacterVisualScript = preload("res://scripts/character_visual.gd")
const HALF := 46.0
const STEPS := 120
const RADIUS := 35.0
const SEA := 0.0
const ZOOM_MIN := 7.0
const ZOOM_MAX := 42.0
const ZOOM_STEP := 1.5

var player: CharacterBody3D
var camera: Camera3D
var noise := FastNoiseLite.new()

func _ready() -> void:
    noise.seed = 7319
    noise.frequency = 0.055
    noise.fractal_octaves = 3
    _setup_input()
    _make_environment()
    _make_lighting()
    _make_terrain()
    _make_ocean()
    _make_forest()
    _make_camp()
    _make_path()
    _make_dock()
    _make_player()
    _make_camera()
    _make_ui()

func _setup_input() -> void:
    var keys := {"move_forward": KEY_W, "move_back": KEY_S, "move_left": KEY_A, "move_right": KEY_D}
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
            camera.size = maxf(ZOOM_MIN, camera.size - ZOOM_STEP)
            get_viewport().set_input_as_handled()
        elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            camera.size = minf(ZOOM_MAX, camera.size + ZOOM_STEP)
            get_viewport().set_input_as_handled()
    elif event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_EQUAL or event.keycode == KEY_KP_ADD:
            camera.size = maxf(ZOOM_MIN, camera.size - ZOOM_STEP)
        elif event.keycode == KEY_MINUS or event.keycode == KEY_KP_SUBTRACT:
            camera.size = minf(ZOOM_MAX, camera.size + ZOOM_STEP)

func _make_environment() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.10, 0.23, 0.34)
    sky_mat.sky_horizon_color = Color(0.62, 0.72, 0.75)
    sky_mat.ground_bottom_color = Color(0.08, 0.12, 0.12)
    sky_mat.ground_horizon_color = Color(0.48, 0.55, 0.52)
    sky.sky_material = sky_mat
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.62, 0.70, 0.76)
    env.ambient_light_energy = 0.72
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world.environment = env
    add_child(world)

func _make_lighting() -> void:
    var sun := DirectionalLight3D.new()
    sun.name = "LateAfternoonSun"
    sun.rotation_degrees = Vector3(-42.0, -28.0, 0.0)
    sun.light_color = Color(1.0, 0.83, 0.65)
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    add_child(sun)

func _shore_radius(angle: float) -> float:
    return 32.5 + 2.8 * sin(angle * 2.0 + 0.55) + 1.7 * sin(angle * 3.0 - 0.8)

func _height_at(x: float, z: float) -> float:
    # The central camp and spawn meadow are deliberately level for reliable character physics.
    if Vector2(x, z).length() < 19.0:
        return 2.0 + noise.get_noise_2d(x * 0.2, z * 0.2) * 0.035
    var angle := atan2(z, x)
    var r := Vector2(x, z).length() / _shore_radius(angle)
    var inside := clampf(1.0 - r, 0.0, 1.0)
    var hills := pow(inside, 0.68) * 3.5
    var detail := noise.get_noise_2d(x, z) * inside * 0.52
    var ridge := exp(-pow((x + 11.0) / 10.0, 2.0) - pow((z + 13.0) / 15.0, 2.0)) * 2.0
    if r > 1.0:
        return SEA - 2.0 - (r - 1.0) * 5.0
    return SEA + 0.28 + hills + detail + ridge

func _ground_color(x: float, z: float, h: float) -> Color:
    var r := Vector2(x, z).length() / _shore_radius(atan2(z, x))
    if r > 0.88:
        return Color(0.55, 0.43, 0.28)
    if h > 4.0:
        return Color(0.28, 0.34, 0.22)
    if r > 0.76:
        return Color(0.37, 0.40, 0.25)
    var v := noise.get_noise_2d(x * 1.8, z * 1.8) * 0.035
    return Color(0.19 + v, 0.34 + v, 0.16 + v)

func _make_terrain() -> void:
    var body := StaticBody3D.new()
    body.name = "HandcraftedIsland"
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var step := HALF * 2.0 / float(STEPS)
    for zi in range(STEPS + 1):
        for xi in range(STEPS + 1):
            var x := -HALF + float(xi) * step
            var z := -HALF + float(zi) * step
            var h := _height_at(x, z)
            st.set_color(_ground_color(x, z, h))
            st.add_vertex(Vector3(x, h, z))
    var row := STEPS + 1
    for zi in range(STEPS):
        for xi in range(STEPS):
            var a := zi * row + xi
            var b := a + 1
            var c := a + row
            var d := c + 1
            st.add_index(a); st.add_index(c); st.add_index(b)
            st.add_index(b); st.add_index(c); st.add_index(d)
    st.generate_normals()
    var mesh := st.commit()
    var visual := MeshInstance3D.new()
    visual.name = "IslandGround"
    visual.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo = true
    mat.albedo_color = Color(1.0, 1.0, 1.0)
    mat.roughness = 1.0
    mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    visual.material_override = mat
    body.add_child(visual)
    var collision := CollisionShape3D.new()
    collision.shape = mesh.create_trimesh_shape()
    body.add_child(collision)
    add_child(body)

func _make_ocean() -> void:
    var ocean := MeshInstance3D.new()
    ocean.name = "Ocean"
    var plane := PlaneMesh.new()
    plane.size = Vector2(220.0, 220.0)
    ocean.mesh = plane
    # Keep the water safely below the island surface so it cannot cover the meadow.
    ocean.position.y = SEA - 1.25
    var water := StandardMaterial3D.new()
    water.albedo_color = Color(0.025, 0.19, 0.27)
    water.roughness = 0.22
    water.metallic = 0.16
    water.cull_mode = BaseMaterial3D.CULL_DISABLED
    ocean.material_override = water
    add_child(ocean)

func _make_tree(at: Vector3, s: float, leaf: Color) -> void:
    var tree := StaticBody3D.new()
    tree.position = at
    var trunk := MeshInstance3D.new()
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.20 * s
    trunk_mesh.bottom_radius = 0.32 * s
    trunk_mesh.height = 2.2 * s
    trunk.mesh = trunk_mesh
    var bark := StandardMaterial3D.new()
    bark.albedo_color = Color(0.25, 0.14, 0.075)
    trunk.material_override = bark
    trunk.position.y = 1.1 * s
    tree.add_child(trunk)
    for offset in [Vector3(0, 2.65, 0), Vector3(-0.48, 2.25, 0.12), Vector3(0.43, 2.35, -0.18)]:
        var canopy := MeshInstance3D.new()
        var sphere := SphereMesh.new()
        sphere.radius = 1.15 * s
        sphere.height = 2.0 * s
        canopy.mesh = sphere
        canopy.position = offset * s
        var leaves := StandardMaterial3D.new()
        leaves.albedo_color = leaf
        canopy.material_override = leaves
        tree.add_child(canopy)
    var hit := CollisionShape3D.new()
    var shape := CylinderShape3D.new()
    shape.radius = 0.48 * s
    shape.height = 2.1 * s
    hit.shape = shape
    hit.position.y = 1.05 * s
    tree.add_child(hit)
    add_child(tree)

func _make_rock(at: Vector3, size: float, tint: Color = Color(0.34, 0.35, 0.32)) -> void:
    var rock := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = size
    sphere.height = size * 1.15
    rock.mesh = sphere
    rock.position = at + Vector3.UP * size * 0.35
    rock.scale = Vector3(1.35, 0.72, 1.0)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = tint
    rock.material_override = mat
    add_child(rock)

func _make_forest() -> void:
    var groves := [
        Vector3(-23,0,-18), Vector3(-27,0,-8), Vector3(-25,0,5),
        Vector3(-21,0,18), Vector3(-13,0,25), Vector3(-3,0,27),
        Vector3(10,0,25), Vector3(22,0,18), Vector3(27,0,7),
        Vector3(25,0,-8), Vector3(20,0,-20), Vector3(8,0,-27),
        Vector3(-8,0,-27), Vector3(-17,0,-25)
    ]
    for gi in range(groves.size()):
        var centre: Vector3 = groves[gi]
        var count := 5 if gi % 3 == 0 else 4
        for ti in range(count):
            var angle := float(ti) * TAU / float(count) + float(gi) * 0.71
            var spread := 1.8 + float((ti + gi) % 3) * 0.8
            var x := centre.x + cos(angle) * spread
            var z := centre.z + sin(angle) * spread
            if Vector2(x, z).length() > 31.0 or Vector2(x, z).length() < 12.5:
                continue
            var tree_scale := 0.85 + float((ti * 7 + gi) % 5) * 0.12
            var leaf := Color(0.10, 0.29, 0.14) if gi % 2 == 0 else Color(0.16, 0.37, 0.18)
            _make_tree(Vector3(x, _height_at(x, z), z), tree_scale, leaf)
    for p in [Vector2(-13,-7), Vector2(14,-10), Vector2(-15,11), Vector2(16,12), Vector2(10,18), Vector2(-8,18)]:
        _make_tree(Vector3(p.x, _height_at(p.x, p.y), p.y), 0.9, Color(0.18, 0.39, 0.19))
    for i in range(34):
        var a := TAU * float(i) / 34.0
        var r := _shore_radius(a) * 0.91
        var x := cos(a) * r
        var z := sin(a) * r
        _make_rock(Vector3(x, _height_at(x, z) - 0.05, z), 0.65 + float(i % 3) * 0.22)

func _make_campfire(at: Vector3) -> void:
    var fire := Node3D.new()
    fire.name = "CentralCampfire"
    fire.position = at
    add_child(fire)
    var stone_mat := StandardMaterial3D.new()
    stone_mat.albedo_color = Color(0.28, 0.29, 0.27)
    for i in range(10):
        var a := TAU * float(i) / 10.0
        var stone := MeshInstance3D.new()
        var sphere := SphereMesh.new()
        sphere.radius = 0.36
        sphere.height = 0.42
        stone.mesh = sphere
        stone.position = Vector3(cos(a) * 1.15, 0.20, sin(a) * 1.15)
        stone.scale = Vector3(1.2, 0.7, 1.0)
        stone.material_override = stone_mat
        fire.add_child(stone)
    var wood := StandardMaterial3D.new()
    wood.albedo_color = Color(0.22, 0.12, 0.065)
    for a in [0.0, PI * 0.5]:
        var camp_log := MeshInstance3D.new()
        var cylinder := CylinderMesh.new()
        cylinder.top_radius = 0.13
        cylinder.bottom_radius = 0.13
        cylinder.height = 1.55
        camp_log.mesh = cylinder
        camp_log.material_override = wood
        camp_log.position.y = 0.25
        camp_log.rotation = Vector3(0, a, PI * 0.5)
        fire.add_child(camp_log)
    var flame := MeshInstance3D.new()
    var flame_mesh := SphereMesh.new()
    flame_mesh.radius = 0.36
    flame_mesh.height = 0.85
    flame.mesh = flame_mesh
    flame.position.y = 0.65
    var flame_mat := StandardMaterial3D.new()
    flame_mat.albedo_color = Color(1.0, 0.32, 0.045)
    flame_mat.emission_enabled = true
    flame_mat.emission = Color(1.0, 0.17, 0.025)
    flame_mat.emission_energy_multiplier = 2.2
    flame.material_override = flame_mat
    fire.add_child(flame)
    var glow := OmniLight3D.new()
    glow.position.y = 1.1
    glow.light_color = Color(1.0, 0.48, 0.20)
    glow.light_energy = 2.0
    glow.omni_range = 11.0
    fire.add_child(glow)

func _make_tent(parent: Node3D, at: Vector3, tint: Color, yaw: float) -> void:
    var tent := Node3D.new()
    tent.position = at
    tent.rotation.y = yaw
    parent.add_child(tent)
    var fabric := StandardMaterial3D.new()
    fabric.albedo_color = tint
    var roof := MeshInstance3D.new()
    var prism := PrismMesh.new()
    prism.size = Vector3(2.8, 2.1, 2.4)
    roof.mesh = prism
    roof.position.y = 1.0
    roof.material_override = fabric
    tent.add_child(roof)
    var entrance := MeshInstance3D.new()
    var opening := BoxMesh.new()
    opening.size = Vector3(0.9, 1.25, 0.08)
    entrance.mesh = opening
    entrance.position = Vector3(0, 0.62, -1.05)
    var dark := StandardMaterial3D.new()
    dark.albedo_color = Color(0.07, 0.055, 0.045)
    entrance.material_override = dark
    tent.add_child(entrance)

func _make_hut(at: Vector3) -> void:
    var hut := Node3D.new()
    hut.name = "CampSupplyHut"
    hut.position = at
    add_child(hut)
    var wall := MeshInstance3D.new()
    var wall_mesh := BoxMesh.new()
    wall_mesh.size = Vector3(4.4, 2.5, 3.8)
    wall.mesh = wall_mesh
    wall.position.y = 1.25
    var wood := StandardMaterial3D.new()
    wood.albedo_color = Color(0.28, 0.17, 0.095)
    wall.material_override = wood
    hut.add_child(wall)
    var roof := MeshInstance3D.new()
    var roof_mesh := PrismMesh.new()
    roof_mesh.size = Vector3(5.0, 1.7, 4.4)
    roof.mesh = roof_mesh
    roof.position.y = 3.0
    roof.rotation.z = PI
    var thatch := StandardMaterial3D.new()
    thatch.albedo_color = Color(0.23, 0.19, 0.11)
    roof.material_override = thatch
    hut.add_child(roof)
    var door := MeshInstance3D.new()
    var door_mesh := BoxMesh.new()
    door_mesh.size = Vector3(1.0, 1.9, 0.12)
    door.mesh = door_mesh
    door.position = Vector3(0, 0.95, -1.96)
    var door_mat := StandardMaterial3D.new()
    door_mat.albedo_color = Color(0.12, 0.075, 0.04)
    door.material_override = door_mat
    hut.add_child(door)

func _make_crate(at: Vector3, s: float = 0.9) -> void:
    var crate := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(s, s, s)
    crate.mesh = mesh
    crate.position = at + Vector3.UP * s * 0.5
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.35, 0.22, 0.11)
    crate.material_override = mat
    add_child(crate)

func _make_lantern(at: Vector3) -> void:
    var post := MeshInstance3D.new()
    var pole := CylinderMesh.new()
    pole.top_radius = 0.07
    pole.bottom_radius = 0.10
    pole.height = 2.2
    post.mesh = pole
    post.position = at + Vector3.UP * 1.1
    var wood := StandardMaterial3D.new()
    wood.albedo_color = Color(0.20, 0.12, 0.065)
    post.material_override = wood
    add_child(post)
    var lamp := MeshInstance3D.new()
    var globe := SphereMesh.new()
    globe.radius = 0.22
    globe.height = 0.42
    lamp.mesh = globe
    lamp.position = at + Vector3.UP * 2.15
    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color(1.0, 0.62, 0.24)
    glass.emission_enabled = true
    glass.emission = Color(1.0, 0.38, 0.10)
    glass.emission_energy_multiplier = 1.4
    lamp.material_override = glass
    add_child(lamp)
    var light := OmniLight3D.new()
    light.position = at + Vector3.UP * 2.1
    light.light_color = Color(1.0, 0.57, 0.26)
    light.light_energy = 0.75
    light.omni_range = 5.0
    add_child(light)

func _make_camp() -> void:
    _make_campfire(Vector3(0, _height_at(0, 0), 0))
    var tents := Node3D.new()
    tents.name = "CampTents"
    add_child(tents)
    _make_tent(tents, Vector3(-5, _height_at(-5,-2), -2), Color(0.43,0.24,0.13), 0.4)
    _make_tent(tents, Vector3(5, _height_at(5,-2), -2), Color(0.25,0.32,0.34), -0.5)
    _make_tent(tents, Vector3(-5, _height_at(-5,4), 4), Color(0.40,0.37,0.22), 0.8)
    _make_hut(Vector3(9, _height_at(9,1), 1))
    _make_crate(Vector3(11.8, _height_at(11.8,1.2), 1.2))
    _make_crate(Vector3(12.8, _height_at(12.8,1.5), 1.5), 0.7)
    _make_crate(Vector3(10.8, _height_at(10.8,2.2), 2.2), 0.65)
    _make_lantern(Vector3(-7, _height_at(-7,0), 0))
    _make_lantern(Vector3(7, _height_at(7,0), 0))
    _make_lantern(Vector3(-2, _height_at(-2,9), 9))
    _make_lantern(Vector3(2, _height_at(2,9), 9))

func _make_path() -> void:
    var points := [Vector2(0,7), Vector2(0.5,10), Vector2(1,13), Vector2(0.5,16), Vector2(-0.5,19), Vector2(-1,22), Vector2(-1.5,25)]
    for i in range(points.size()):
        var p: Vector2 = points[i]
        var stone := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = Vector3(2.4, 0.12, 1.9)
        stone.mesh = mesh
        stone.position = Vector3(p.x, _height_at(p.x,p.y) + 0.07, p.y)
        stone.rotation.y = -0.12
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(0.39,0.35,0.27)
        stone.material_override = mat
        add_child(stone)
    for i in range(12):
        var a := TAU * float(i) / 12.0
        var x := cos(a) * 6.4
        var z := sin(a) * 6.4
        var stone := MeshInstance3D.new()
        var mesh := CylinderMesh.new()
        mesh.top_radius = 0.45
        mesh.bottom_radius = 0.52
        mesh.height = 0.12
        stone.mesh = mesh
        stone.position = Vector3(x, _height_at(x,z) + 0.07, z)
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(0.35,0.32,0.26)
        stone.material_override = mat
        add_child(stone)

func _make_dock() -> void:
    var dock := Node3D.new()
    dock.name = "WoodenLanding"
    dock.position = Vector3(-1.5, _height_at(-1.5,28) - 0.1, 28)
    add_child(dock)
    var wood := StandardMaterial3D.new()
    wood.albedo_color = Color(0.29,0.19,0.11)
    for i in range(7):
        var plank := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = Vector3(3.2,0.18,0.55)
        plank.mesh = mesh
        plank.position = Vector3(0,0.35,-float(i)*0.85)
        plank.material_override = wood
        dock.add_child(plank)
    for x in [-1.35,1.35]:
        for z in [-0.1,-5.2]:
            var post := MeshInstance3D.new()
            var pole := CylinderMesh.new()
            pole.top_radius = 0.14
            pole.bottom_radius = 0.18
            pole.height = 1.2
            post.mesh = pole
            post.position = Vector3(x,0,z)
            post.material_override = wood
            dock.add_child(post)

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
    # Spawn in the open meadow, clear of the campfire, tents and stone ring.
    player.position = Vector3(0, _height_at(0, 15.0) + 1.2, 15.0)
    add_child(player)

func _make_camera() -> void:
    camera = Camera3D.new()
    camera.name = "IsometricCamera"
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = 29.0
    camera.position = Vector3(14,18,14)
    add_child(camera)
    camera.look_at(Vector3.ZERO, Vector3.UP)
    camera.current = true

func _process(delta: float) -> void:
    if is_instance_valid(player) and is_instance_valid(camera):
        var target := player.global_position + Vector3(14,18,14)
        camera.global_position = camera.global_position.lerp(target, 1.0 - exp(-5.0 * delta))
        camera.look_at(player.global_position, Vector3.UP)

func _make_ui() -> void:
    var layer := CanvasLayer.new()
    var label := Label.new()
    label.text = "EVERWORLD  •  Starting Island  •  WASD to move  •  Mouse wheel to zoom"
    label.position = Vector2(22,18)
    label.add_theme_font_size_override("font_size", 20)
    label.add_theme_color_override("font_color", Color(1,0.94,0.78))
    layer.add_child(label)
    add_child(layer)
