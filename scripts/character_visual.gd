extends Node3D

# Everworld's handcrafted, lightweight fantasy adventurer.
# Built from layered meshes so the silhouette reads clearly from the isometric camera.
# Character faces -Z. Geometry is deliberately low-poly but uses smooth forms and layered details.

func _ready() -> void:
    _build()

func _material(color: Color, roughness: float = 0.88, metallic: float = 0.0) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    m.metallic = metallic
    return m

func _add(mesh: Mesh, at: Vector3, scale_value: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.mesh = mesh
    node.position = at
    node.scale = scale_value
    node.rotation_degrees = rot
    node.material_override = mat
    add_child(node)
    return node

func _sphere(at: Vector3, size: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
    var mesh := SphereMesh.new()
    mesh.radial_segments = 12
    mesh.rings = 8
    return _add(mesh, at, size, mat, rot)

func _box(at: Vector3, size: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    return _add(mesh, at, Vector3.ONE, mat, rot)

func _capsule(at: Vector3, radius: float, height: float, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    mesh.radial_segments = 10
    mesh.rings = 6
    return _add(mesh, at, Vector3.ONE, mat, rot)

func _cylinder(at: Vector3, top: float, bottom: float, height: float, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
    var mesh := CylinderMesh.new()
    mesh.top_radius = top
    mesh.bottom_radius = bottom
    mesh.height = height
    mesh.radial_segments = 10
    return _add(mesh, at, Vector3.ONE, mat, rot)

func _build() -> void:
    var skin := _material(Color(0.69, 0.46, 0.31))
    var skin_light := _material(Color(0.82, 0.61, 0.43))
    var hair := _material(Color(0.105, 0.067, 0.045))
    var hair_light := _material(Color(0.19, 0.12, 0.075))
    var cloth := _material(Color(0.16, 0.235, 0.245))
    var cloth_light := _material(Color(0.25, 0.34, 0.33))
    var cloth_dark := _material(Color(0.105, 0.15, 0.16))
    var leather := _material(Color(0.22, 0.105, 0.052))
    var leather_light := _material(Color(0.36, 0.19, 0.085))
    var leather_dark := _material(Color(0.105, 0.055, 0.032))
    var trousers := _material(Color(0.19, 0.205, 0.22))
    var boot_mat := _material(Color(0.095, 0.07, 0.052))
    var steel := _material(Color(0.43, 0.49, 0.51), 0.42, 0.48)
    var steel_dark := _material(Color(0.20, 0.25, 0.27), 0.5, 0.35)
    var brass := _material(Color(0.68, 0.43, 0.16), 0.48, 0.55)
    var eye := _material(Color(0.035, 0.027, 0.02), 0.5)
    var ivory := _material(Color(0.82, 0.77, 0.64))

    # Boots and legs: slightly broad stance, with distinct leather boot cuffs.
    _capsule(Vector3(-0.19, 0.57, 0.015), 0.145, 0.78, trousers, Vector3(0, 0, -2))
    _capsule(Vector3(0.19, 0.57, 0.015), 0.145, 0.78, trousers, Vector3(0, 0, 2))
    _capsule(Vector3(-0.19, 0.205, -0.075), 0.155, 0.34, boot_mat)
    _capsule(Vector3(0.19, 0.205, -0.075), 0.155, 0.34, boot_mat)
    _box(Vector3(-0.19, 0.105, -0.16), Vector3(0.29, 0.13, 0.43), boot_mat)
    _box(Vector3(0.19, 0.105, -0.16), Vector3(0.29, 0.13, 0.43), boot_mat)
    _box(Vector3(-0.19, 0.39, -0.015), Vector3(0.30, 0.12, 0.31), leather_light)
    _box(Vector3(0.19, 0.39, -0.015), Vector3(0.30, 0.12, 0.31), leather_light)
    _box(Vector3(-0.19, 0.31, -0.015), Vector3(0.31, 0.045, 0.32), leather_dark)
    _box(Vector3(0.19, 0.31, -0.015), Vector3(0.31, 0.045, 0.32), leather_dark)

    # Tunic body and split skirt panels.
    _sphere(Vector3(0, 1.37, 0.015), Vector3(0.37, 0.51, 0.245), cloth)
    _sphere(Vector3(0, 1.08, 0.015), Vector3(0.39, 0.23, 0.255), cloth_dark)
    _box(Vector3(-0.19, 0.91, -0.015), Vector3(0.30, 0.34, 0.10), cloth, Vector3(0, 0, -3))
    _box(Vector3(0.19, 0.91, -0.015), Vector3(0.30, 0.34, 0.10), cloth, Vector3(0, 0, 3))
    _box(Vector3(0, 0.94, -0.151), Vector3(0.12, 0.30, 0.035), cloth_light)

    # Chest armour: dark leather underlayer, raised breastplate and stitched edging.
    _sphere(Vector3(0, 1.57, -0.105), Vector3(0.34, 0.36, 0.17), leather)
    _box(Vector3(0, 1.59, -0.248), Vector3(0.43, 0.48, 0.075), leather_light)
    _box(Vector3(0, 1.60, -0.292), Vector3(0.34, 0.38, 0.045), steel_dark)
    _box(Vector3(0, 1.60, -0.321), Vector3(0.28, 0.31, 0.025), steel)
    _box(Vector3(0, 1.59, -0.34), Vector3(0.055, 0.28, 0.018), steel_dark)
    _box(Vector3(0, 1.79, -0.31), Vector3(0.34, 0.045, 0.025), brass)
    _box(Vector3(0, 1.41, -0.31), Vector3(0.34, 0.04, 0.025), brass)

    # Shoulder guards and upper arms.
    _sphere(Vector3(-0.40, 1.77, 0.005), Vector3(0.25, 0.20, 0.25), leather_light, Vector3(0, 0, -12))
    _sphere(Vector3(0.40, 1.77, 0.005), Vector3(0.25, 0.20, 0.25), leather_light, Vector3(0, 0, 12))
    _sphere(Vector3(-0.40, 1.79, -0.13), Vector3(0.19, 0.14, 0.14), steel_dark)
    _sphere(Vector3(0.40, 1.79, -0.13), Vector3(0.19, 0.14, 0.14), steel_dark)
    _capsule(Vector3(-0.46, 1.47, 0.005), 0.125, 0.56, cloth, Vector3(0, 0, -9))
    _capsule(Vector3(0.46, 1.47, 0.005), 0.125, 0.56, cloth, Vector3(0, 0, 9))
    _capsule(Vector3(-0.51, 1.12, -0.015), 0.105, 0.35, leather_light, Vector3(0, 0, -5))
    _capsule(Vector3(0.51, 1.12, -0.015), 0.105, 0.35, leather_light, Vector3(0, 0, 5))
    _sphere(Vector3(-0.53, 0.91, -0.035), Vector3(0.12, 0.13, 0.12), leather_dark)
    _sphere(Vector3(0.53, 0.91, -0.035), Vector3(0.12, 0.13, 0.12), leather_dark)
    _box(Vector3(-0.51, 1.17, -0.11), Vector3(0.17, 0.23, 0.045), steel_dark, Vector3(0, 0, -5))
    _box(Vector3(0.51, 1.17, -0.11), Vector3(0.17, 0.23, 0.045), steel_dark, Vector3(0, 0, 5))

    # Belt, buckle, pouches and diagonal shoulder strap.
    _box(Vector3(0, 1.105, -0.015), Vector3(0.73, 0.115, 0.46), leather_dark)
    _box(Vector3(0, 1.105, -0.254), Vector3(0.13, 0.13, 0.035), brass)
    _box(Vector3(0, 1.105, -0.277), Vector3(0.065, 0.065, 0.018), leather_dark)
    _box(Vector3(-0.29, 1.12, -0.205), Vector3(0.17, 0.20, 0.12), leather_light, Vector3(0, 0, -8))
    _box(Vector3(0.31, 1.12, -0.18), Vector3(0.15, 0.18, 0.13), leather)
    _box(Vector3(0.0, 1.46, -0.315), Vector3(0.10, 0.72, 0.045), leather_light, Vector3(0, 0, -24))
    _box(Vector3(-0.015, 1.46, -0.342), Vector3(0.025, 0.68, 0.018), brass, Vector3(0, 0, -24))

    # Neck, head and readable face.
    _cylinder(Vector3(0, 1.99, 0), 0.12, 0.14, 0.22, skin)
    _sphere(Vector3(0, 2.22, -0.005), Vector3(0.245, 0.30, 0.225), skin)
    _sphere(Vector3(0, 2.075, -0.10), Vector3(0.18, 0.13, 0.15), skin_light)
    _sphere(Vector3(0, 2.18, -0.207), Vector3(0.045, 0.055, 0.045), skin_light)
    _sphere(Vector3(-0.245, 2.22, -0.005), Vector3(0.055, 0.085, 0.055), skin)
    _sphere(Vector3(0.245, 2.22, -0.005), Vector3(0.055, 0.085, 0.055), skin)
    _sphere(Vector3(-0.085, 2.245, -0.202), Vector3(0.027, 0.022, 0.018), ivory)
    _sphere(Vector3(0.085, 2.245, -0.202), Vector3(0.027, 0.022, 0.018), ivory)
    _sphere(Vector3(-0.085, 2.245, -0.218), Vector3(0.013, 0.018, 0.012), eye)
    _sphere(Vector3(0.085, 2.245, -0.218), Vector3(0.013, 0.018, 0.012), eye)
    _box(Vector3(-0.085, 2.285, -0.207), Vector3(0.075, 0.025, 0.035), hair, Vector3(0, 0, -5))
    _box(Vector3(0.085, 2.285, -0.207), Vector3(0.075, 0.025, 0.035), hair, Vector3(0, 0, 5))
    _sphere(Vector3(0, 2.19, -0.225), Vector3(0.035, 0.045, 0.04), skin)
    _box(Vector3(0, 2.115, -0.215), Vector3(0.095, 0.018, 0.018), leather_dark)

    # Hair cap, swept fringe and side locks.
    _sphere(Vector3(0, 2.43, 0.015), Vector3(0.255, 0.17, 0.235), hair)
    _sphere(Vector3(-0.16, 2.31, -0.045), Vector3(0.095, 0.18, 0.16), hair_light)
    _sphere(Vector3(0.16, 2.31, -0.045), Vector3(0.095, 0.18, 0.16), hair)
    _sphere(Vector3(-0.07, 2.365, -0.17), Vector3(0.15, 0.075, 0.095), hair_light, Vector3(0, 0, -18))
    _sphere(Vector3(0.10, 2.37, -0.16), Vector3(0.12, 0.065, 0.08), hair, Vector3(0, 0, 12))

    # Backpack visible behind the shoulders, with rolled bedroll.
    _box(Vector3(0, 1.53, 0.285), Vector3(0.42, 0.53, 0.22), leather)
    _box(Vector3(0, 1.50, 0.405), Vector3(0.30, 0.32, 0.055), leather_light)
    _capsule(Vector3(0, 1.86, 0.39), 0.105, 0.48, cloth_light, Vector3(0, 0, 90))
    _box(Vector3(-0.16, 1.54, 0.34), Vector3(0.07, 0.42, 0.06), brass)
    _box(Vector3(0.16, 1.54, 0.34), Vector3(0.07, 0.42, 0.06), brass)

    # Sword in a dark scabbard strapped across the back.
    _box(Vector3(0.24, 1.83, 0.48), Vector3(0.13, 1.12, 0.11), leather_dark, Vector3(0, 0, -24))
    _box(Vector3(0.24, 1.83, 0.545), Vector3(0.055, 0.91, 0.025), steel_dark, Vector3(0, 0, -24))
    _box(Vector3(0.46, 2.25, 0.48), Vector3(0.32, 0.07, 0.07), brass, Vector3(0, 0, -24))
    _capsule(Vector3(0.54, 2.43, 0.48), 0.055, 0.34, leather_light, Vector3(0, 0, -24))
    _sphere(Vector3(0.61, 2.58, 0.48), Vector3(0.075, 0.075, 0.075), brass)
