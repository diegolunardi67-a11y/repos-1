extends CharacterBody3D

@export var max_hp := 90.0
@export var move_speed := 2.15
@export var attack_range := 2.15
@export var attack_damage := 12.0

var hp := 90.0
var neck_open := false
var neck_window := 0.0
var defeated := false
var attack_timer := 1.2
var windup_timer := 0.0
var player: Node3D
var gravity := 18.0
var base_emission := Color(0.22, 0.025, 0.08)

@onready var visual: MeshInstance3D = $Visual

func _ready() -> void:
    hp = max_hp
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.22, 0.12, 0.2)
    material.emission_enabled = true
    material.emission = base_emission
    visual.material_override = material

func _physics_process(delta: float) -> void:
    if defeated:
        velocity = Vector3.ZERO
        return

    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0

    if neck_open:
        neck_window -= delta
        if neck_window <= 0.0:
            neck_open = false
            _set_emission(base_emission)

    if not is_instance_valid(player):
        var players := get_tree().get_nodes_in_group("player")
        if not players.is_empty():
            player = players[0]

    if not is_instance_valid(player):
        move_and_slide()
        return

    var to_player := player.global_position - global_position
    var flat_distance := Vector2(to_player.x, to_player.z).length()
    if flat_distance > 0.12:
        var target_angle := atan2(-to_player.x, -to_player.z)
        rotation.y = lerp_angle(rotation.y, target_angle, 4.0 * delta)

    if windup_timer > 0.0:
        windup_timer -= delta
        velocity.x = 0.0
        velocity.z = 0.0
        if windup_timer <= 0.0:
            if flat_distance <= attack_range + 0.35 and player.has_method("receive_damage"):
                player.receive_damage(attack_damage)
            attack_timer = 1.55
            _set_emission(base_emission)
    elif flat_distance <= attack_range:
        velocity.x = 0.0
        velocity.z = 0.0
        attack_timer -= delta
        if attack_timer <= 0.0:
            windup_timer = 0.62
            _set_emission(Color(1.0, 0.12, 0.025))
    else:
        var direction := Vector3(to_player.x, 0.0, to_player.z).normalized()
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed

    move_and_slide()

func receive_hit(damage: float, precise_neck: bool = false) -> void:
    if defeated:
        return
    if neck_open and precise_neck:
        defeated = true
        velocity = Vector3.ZERO
        visual.scale = Vector3(0.01, 0.01, 0.01)
        return

    hp = maxf(0.0, hp - damage)
    if hp <= 0.0:
        neck_open = true
        neck_window = 4.0
        hp = 1.0
        windup_timer = 0.0
        _set_emission(Color(1.0, 0.35, 0.025))

func _set_emission(color: Color) -> void:
    var material := visual.material_override as StandardMaterial3D
    if material:
        material.emission = color
