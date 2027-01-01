extends Node3D

const CHARACTER_SCENE: PackedScene = preload("res://assets/characters/Warrior.gltf")

# Many GLTF characters face +Z, while Godot's usual forward direction is -Z.
# This offset makes the imported model face the direction its movement takes it.
@export var model_forward_offset_degrees := 180.0
@export var turn_speed := 10.0

var character: Node3D
var animation_player: AnimationPlayer
var current_animation := ""
var idle_animation := ""
var run_animation := ""

func _ready() -> void:
    character = CHARACTER_SCENE.instantiate() as Node3D
    if character == null:
        push_error("Warrior character scene did not instantiate as Node3D.")
        return
    add_child(character)

    var players := character.find_children("*", "AnimationPlayer", true, false)
    if players.is_empty():
        push_warning("Warrior model imported without an AnimationPlayer.")
        return

    animation_player = players[0] as AnimationPlayer
    _find_animations()
    if not idle_animation.is_empty():
        _play_animation(idle_animation)
    elif not run_animation.is_empty():
        _play_animation(run_animation)

func _process(delta: float) -> void:
    var body := get_parent() as CharacterBody3D
    if body == null or character == null:
        return

    var horizontal_velocity := Vector3(body.velocity.x, 0.0, body.velocity.z)
    if horizontal_velocity.length_squared() > 0.12:
        var move_direction := horizontal_velocity.normalized()
        var target_yaw := atan2(-move_direction.x, -move_direction.z)
        target_yaw += deg_to_rad(model_forward_offset_degrees)
        character.rotation.y = lerp_angle(
            character.rotation.y,
            target_yaw,
            1.0 - exp(-turn_speed * delta)
        )
        if not run_animation.is_empty():
            _play_animation(run_animation)
    elif not idle_animation.is_empty():
        _play_animation(idle_animation)

func _find_animations() -> void:
    if animation_player == null:
        return

    var names := animation_player.get_animation_list()
    for animation_name in names:
        var key := animation_name.to_lower()
        if idle_animation.is_empty() and (key.contains("idle") or key.contains("stand")):
            idle_animation = animation_name
        if run_animation.is_empty() and (key.contains("run") or key.contains("walk") or key.contains("move")):
            run_animation = animation_name

    # Imported GLTF clips can default to one-shot playback. Force every clip
    # to loop so movement does not freeze at the end of its first cycle.
    for animation_name in names:
        var clip := animation_player.get_animation(animation_name)
        if clip != null:
            clip.loop_mode = Animation.LOOP_LINEAR

    if idle_animation.is_empty():
        push_warning("No idle animation found. Available clips: " + str(names))
    if run_animation.is_empty():
        push_warning("No run/walk animation found. Available clips: " + str(names))

func _play_animation(animation_name: String) -> void:
    if animation_player == null or animation_name.is_empty():
        return

    # Restart a clip if it has stopped, even when its name has not changed.
    if current_animation != animation_name or not animation_player.is_playing():
        animation_player.play(animation_name)
        current_animation = animation_name
