extends Node3D

const CHARACTER_SCENE: PackedScene = preload("res://assets/characters/Warrior.gltf")

var character: Node3D
var animation_player: AnimationPlayer
var current_animation := ""

func _ready() -> void:
    character = CHARACTER_SCENE.instantiate() as Node3D
    if character == null:
        push_error("Warrior character scene did not instantiate as Node3D.")
        return
    add_child(character)

    var players := character.find_children("*", "AnimationPlayer", true, false)
    if not players.is_empty():
        animation_player = players[0] as AnimationPlayer
        _play_animation("Idle")
    else:
        push_warning("Warrior model imported without an AnimationPlayer.")

func _process(_delta: float) -> void:
    var body := get_parent() as CharacterBody3D
    if body == null or character == null:
        return

    var horizontal_velocity := Vector3(body.velocity.x, 0.0, body.velocity.z)
    if horizontal_velocity.length_squared() > 0.12:
        var move_direction := horizontal_velocity.normalized()
        # The model's forward axis is -Z; rotate its visual toward travel direction.
        character.rotation.y = lerp_angle(
            character.rotation.y,
            atan2(-move_direction.x, -move_direction.z),
            0.22
        )
        _play_animation("Run")
    else:
        _play_animation("Idle")

func _play_animation(animation_name: String) -> void:
    if animation_player == null or current_animation == animation_name:
        return
    if animation_player.has_animation(animation_name):
        animation_player.play(animation_name)
        current_animation = animation_name
