extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const DEMON_SCENE := preload("res://scenes/training_demon.tscn")

var player: CharacterBody3D
var hp_label: Label
var stamina_label: Label
var focus_label: Label
var status_label: Label
var enemy_label: Label

func _ready() -> void:
    _create_world()
    _create_ground()
    _create_decor()
    player = PLAYER_SCENE.instantiate()
    player.position = Vector3(0, 0.1, 4)
    add_child(player)
    var demon = DEMON_SCENE.instantiate()
    demon.position = Vector3(0, 0.0, -3.5)
    add_child(demon)
    _create_hud()
    player.stats_changed.connect(_update_hud)
    _update_hud()

func _process(_delta: float) -> void:
    if is_instance_valid(player):
        var enemies := get_tree().get_nodes_in_group("enemies")
        if not enemies.is_empty():
            var enemy = enemies[0]
            if enemy.defeated:
                enemy_label.text = "ALVO: DERROTADO"
            elif enemy.neck_open:
                enemy_label.text = "ALVO: PESCOÇO EXPOSTO! Acerte novamente."
            elif enemy.windup_timer > 0.0:
                enemy_label.text = "PERIGO: ataque vindo! Esquive (Ctrl) ou use Q/B."
            else:
                enemy_label.text = "ALVO: Demônio de treino | HP %.0f" % enemy.hp

func _create_world() -> void:
    var environment_node := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.025, 0.045, 0.09)
    sky_material.sky_horizon_color = Color(0.18, 0.16, 0.23)
    sky_material.ground_bottom_color = Color(0.025, 0.03, 0.035)
    sky_material.ground_horizon_color = Color(0.12, 0.1, 0.13)
    sky.sky_material = sky_material
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.38, 0.43, 0.58)
    environment.ambient_light_energy = 0.55
    environment_node.environment = environment
    add_child(environment_node)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-42, -28, 0)
    sun.light_energy = 1.15
    sun.shadow_enabled = true
    add_child(sun)

func _create_ground() -> void:
    var ground := StaticBody3D.new()
    ground.name = "ArenaGround"
    add_child(ground)
    var mesh_instance := MeshInstance3D.new()
    var mesh := PlaneMesh.new()
    mesh.size = Vector2(70, 70)
    mesh_instance.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.12, 0.19, 0.16)
    material.roughness = 0.95
    mesh_instance.material_override = material
    ground.add_child(mesh_instance)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(70, 0.4, 70)
    collision.shape = shape
    collision.position.y = -0.2
    ground.add_child(collision)

func _create_decor() -> void:
    for i in range(12):
        var trunk := MeshInstance3D.new()
        var cylinder := CylinderMesh.new()
        cylinder.top_radius = 0.18
        cylinder.bottom_radius = 0.28
        cylinder.height = 3.6
        trunk.mesh = cylinder
        trunk.position = Vector3(-8.0 + float(i) * 1.45, 1.8, -9.0)
        var bark := StandardMaterial3D.new()
        bark.albedo_color = Color(0.16, 0.105, 0.075)
        trunk.material_override = bark
        add_child(trunk)
        var crown := MeshInstance3D.new()
        var sphere := SphereMesh.new()
        sphere.radius = 1.45
        sphere.height = 2.6
        crown.mesh = sphere
        crown.position = trunk.position + Vector3(0, 2.35, 0)
        var leaves := StandardMaterial3D.new()
        leaves.albedo_color = Color(0.055, 0.16, 0.13)
        crown.material_override = leaves
        add_child(crown)

func _create_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(20, 18)
    panel.custom_minimum_size = Vector2(310, 122)
    layer.add_child(panel)
    var column := VBoxContainer.new()
    panel.add_child(column)
    hp_label = Label.new()
    stamina_label = Label.new()
    focus_label = Label.new()
    column.add_child(hp_label)
    column.add_child(stamina_label)
    column.add_child(focus_label)

    enemy_label = Label.new()
    enemy_label.position = Vector2(20, 155)
    enemy_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.62))
    layer.add_child(enemy_label)

    status_label = Label.new()
    status_label.position = Vector2(20, 650)
    status_label.text = "WASD mover | Shift correr | Ctrl esquivar | Espaço pular | B bloquear | Q parry | Mouse: ataques | E Chamas Azuis | R foco | F alvo"
    status_label.add_theme_font_size_override("font_size", 14)
    layer.add_child(status_label)

func _update_hud() -> void:
    if not is_instance_valid(player):
        return
    hp_label.text = "VIDA       %03.0f / 100" % player.hp
    stamina_label.text = "FÔLEGO   %03.0f / 100" % player.stamina
    focus_label.text = "FOCO       %03.0f / 100%s" % [player.focus, "  |  CONCENTRAÇÃO TOTAL" if player.total_concentration else ""]
