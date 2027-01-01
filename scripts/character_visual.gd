extends Node3D

# Lightweight stylized-realistic adventurer assembled from low-poly primitives.
# Forward is -Z. This keeps the model inexpensive and easy to replace with a rigged mesh later.

func _ready() -> void:
    _build_character()

func _mat(color: Color, roughness: float = 0.9) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    return material

func _part(mesh: Mesh, at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    instance.mesh = mesh
    instance.position = at
    instance.scale = size
    instance.material_override = material
    add_child(instance)
    return instance

func _capsule(radius: float, height: float) -> CapsuleMesh:
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    mesh.radial_segments = 8
    mesh.rings = 4
    return mesh

func _build_character() -> void:
    var skin := _mat(Color(0.69, 0.46, 0.31))
    var shirt := _mat(Color(0.24, 0.30, 0.27))
    var leather := _mat(Color(0.25, 0.13, 0.075))
    var trousers := _mat(Color(0.19, 0.22, 0.25))
    var boots := _mat(Color(0.10, 0.075, 0.055))
    var metal := _mat(Color(0.38, 0.39, 0.36), 0.55)

    # Legs and boots
    _part(_capsule(0.17, 0.78), Vector3(-0.19, 0.57, 0.0), Vector3(1, 1, 1), trousers)
    _part(_capsule(0.17, 0.78), Vector3(0.19, 0.57, 0.0), Vector3(1, 1, 1), trousers)
    _part(_capsule(0.17, 0.30), Vector3(-0.19, 0.19, -0.07), Vector3(1.0, 0.8, 1.35), boots)
    _part(_capsule(0.17, 0.30), Vector3(0.19, 0.19, -0.07), Vector3(1.0, 0.8, 1.35), boots)

    # Torso, shoulders and neck
    _part(_capsule(0.34, 0.88), Vector3(0.0, 1.48, 0.0), Vector3(1.0, 1.0, 0.78), shirt)
    _part(_capsule(0.13, 0.22), Vector3(0.0, 2.03, 0.0), Vector3.ONE, skin)
    _part(_capsule(0.245, 0.42), Vector3(0.0, 2.31, 0.0), Vector3(0.9, 1.05, 0.9), skin)

    # Hair cap and simple face details
    var hair := _mat(Color(0.16, 0.105, 0.065))
    _part(SphereMesh.new(), Vector3(0.0, 2.47, 0.015), Vector3(0.255, 0.19, 0.25), hair)
    var eye_mat := _mat(Color(0.055, 0.045, 0.035))
    _part(SphereMesh.new(), Vector3(-0.085, 2.32, -0.205), Vector3(0.025, 0.025, 0.018), eye_mat)
    _part(SphereMesh.new(), Vector3(0.085, 2.32, -0.205), Vector3(0.025, 0.025, 0.018), eye_mat)

    # Arms, leather bracers and hands
    _part(_capsule(0.13, 0.58), Vector3(-0.43, 1.48, 0.0), Vector3.ONE, shirt)
    _part(_capsule(0.13, 0.58), Vector3(0.43, 1.48, 0.0), Vector3.ONE, shirt)
    _part(_capsule(0.115, 0.34), Vector3(-0.45, 1.08, -0.015), Vector3.ONE, skin)
    _part(_capsule(0.115, 0.34), Vector3(0.45, 1.08, -0.015), Vector3.ONE, skin)
    _part(_capsule(0.13, 0.20), Vector3(-0.45, 1.25, 0.0), Vector3.ONE, leather)
    _part(_capsule(0.13, 0.20), Vector3(0.45, 1.25, 0.0), Vector3.ONE, leather)

    # Belt, buckle and small backpack
    var belt_mesh := BoxMesh.new()
    _part(belt_mesh, Vector3(0.0, 1.12, 0.0), Vector3(0.57, 0.10, 0.43), leather)
    _part(BoxMesh.new(), Vector3(0.0, 1.12, -0.225), Vector3(0.10, 0.10, 0.035), metal)
    _part(_capsule(0.22, 0.48), Vector3(0.0, 1.53, 0.30), Vector3(1.0, 1.0, 0.55), leather)
    _part(BoxMesh.new(), Vector3(0.0, 1.52, 0.46), Vector3(0.24, 0.25, 0.08), leather)
