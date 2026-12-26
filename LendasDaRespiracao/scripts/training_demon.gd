extends CharacterBody3D

@export var max_hp := 90.0
var hp := 90.0
var neck_open := false
var neck_window := 0.0
var defeated := false
var attack_timer := 1.8
var player: Node3D

func _ready() -> void:
    hp = max_hp
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.22, 0.12, 0.2)
    material.emission_enabled = true
    material.emission = Color(0.22, 0.025, 0.08)
    $Visual.material_override = material

func _physics_process(delta: float) -> void:
    if defeated:
        return
    if neck_open:
        neck_window -= delta
        if neck_window <= 0.0:
            neck_open = false
    attack_timer -= delta
    if not is_instance_valid(player):
        var players := get_tree().get_nodes_in_group("player")
        if not players.is_empty():
            player = players[0]
    if is_instance_valid(player):
        var distance := global_position.distance_to(player.global_position)
        if distance < 2.3 and attack_timer <= 0.0:
            attack_timer = 2.0
            if player.has_method("receive_damage"):
                player.receive_damage(12.0)

func receive_hit(damage: float, precise_neck: bool = false) -> void:
    if defeated:
        return
    if neck_open and precise_neck:
        defeated = true
        $Visual.scale = Vector3(0.01, 0.01, 0.01)
        return
    hp = maxf(0.0, hp - damage)
    if hp <= 0.0:
        neck_open = true
        neck_window = 4.0
        hp = 1.0
        var material: StandardMaterial3D = $Visual.material_override
        material.emission = Color(1.0, 0.25, 0.05)
