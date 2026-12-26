extends CharacterBody3D

signal stats_changed

@export var walk_speed := 4.8
@export var sprint_speed := 7.8
@export var jump_velocity := 5.2
@export var gravity := 18.0
@export var max_hp := 100.0
@export var max_stamina := 100.0

var hp := 100.0
var stamina := 100.0
var focus := 0.0
var total_concentration := false
var concentration_time := 0.0
var dodge_time := 0.0
var parry_time := 0.0
var attack_cooldown := 0.0
var skill_cooldown := 0.0
var locked_target: Node3D = null
var invulnerable := false

@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var sword_pivot: Node3D = $SwordPivot
@onready var sword_mesh: MeshInstance3D = $SwordPivot/SwordMesh

func _ready() -> void:
    hp = max_hp
    stamina = max_stamina
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    _build_sword()
    _ensure_input_actions()
    stats_changed.emit()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * 0.003)
        spring_arm.rotation.x = clampf(spring_arm.rotation.x - event.relative.y * 0.0025, -0.85, 0.35)
    if event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    if event is InputEventMouseButton and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    if event.is_action_pressed("lock_on"):
        _toggle_lock_on()
    if event.is_action_pressed("light_attack"):
        _attack(18.0, false)
    if event.is_action_pressed("heavy_attack"):
        _attack(32.0, true)
    if event.is_action_pressed("parry"):
        _start_parry()
    if event.is_action_pressed("dodge"):
        _dodge()
    if event.is_action_pressed("breath_skill"):
        _breath_skill()
    if event.is_action_pressed("concentrate"):
        _activate_concentration()

func _physics_process(delta: float) -> void:
    _tick_timers(delta)
    _update_lock_on(delta)
    _move_character(delta)
    if stamina < max_stamina and dodge_time <= 0.0:
        stamina = minf(max_stamina, stamina + (22.0 if not total_concentration else 34.0) * delta)
    if total_concentration:
        concentration_time -= delta
        if concentration_time <= 0.0:
            total_concentration = false
    stats_changed.emit()

func _tick_timers(delta: float) -> void:
    dodge_time = maxf(0.0, dodge_time - delta)
    parry_time = maxf(0.0, parry_time - delta)
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    skill_cooldown = maxf(0.0, skill_cooldown - delta)
    invulnerable = dodge_time > 0.0

func _move_character(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity

    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
    var sprinting := Input.is_action_pressed("sprint") and input_dir.length() > 0.1 and stamina > 0.0
    var speed := sprint_speed if sprinting else walk_speed
    if sprinting:
        stamina = maxf(0.0, stamina - 16.0 * delta)
    if dodge_time > 0.0:
        speed = 12.0
        if direction == Vector3.ZERO:
            direction = -global_basis.z
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    move_and_slide()

func _attack(damage: float, heavy: bool) -> void:
    if attack_cooldown > 0.0 or dodge_time > 0.0:
        return
    attack_cooldown = 0.62 if heavy else 0.34
    var cost := 18.0 if heavy else 9.0
    if stamina < cost:
        return
    stamina -= cost
    var duration := 0.22 if heavy else 0.14
    var swing := create_tween()
    sword_pivot.rotation = Vector3.ZERO
    swing.tween_property(sword_pivot, "rotation:z", -1.35 if not heavy else -1.8, duration * 0.45)
    swing.tween_property(sword_pivot, "rotation:z", 0.0, duration * 0.55)
    _hit_in_front(damage * (1.25 if total_concentration else 1.0), heavy)
    _gain_focus(12.0 if heavy else 8.0)

func _hit_in_front(damage: float, neck_precision: bool) -> void:
    var shape := SphereShape3D.new()
    shape.radius = 1.55
    var query := PhysicsShapeQueryParameters3D.new()
    query.shape = shape
    query.transform = Transform3D(Basis(), global_position + Vector3.UP * 1.0 - global_basis.z * 1.1)
    query.collision_mask = 2
    query.exclude = [get_rid()]
    var hits := get_world_3d().direct_space_state.intersect_shape(query, 12)
    for hit in hits:
        var target = hit.get("collider")
        if target != null and target.is_in_group("enemies") and target.has_method("receive_hit"):
            var facing := -global_basis.z.dot((target.global_position - global_position).normalized())
            if facing > 0.05:
                target.receive_hit(damage, neck_precision)
                _gain_focus(10.0)
                _camera_bump(0.045)
                break

func _dodge() -> void:
    if stamina < 24.0 or dodge_time > 0.0:
        return
    stamina -= 24.0
    dodge_time = 0.32
    invulnerable = true
    _gain_focus(5.0)

func _start_parry() -> void:
    if stamina < 8.0:
        return
    stamina -= 8.0
    parry_time = 0.24

func receive_damage(amount: float) -> void:
    if invulnerable:
        _gain_focus(7.0)
        return
    if parry_time > 0.0:
        parry_time = 0.0
        _gain_focus(22.0)
        _camera_bump(0.09)
        return
    if Input.is_action_pressed("block") and stamina >= 4.0:
        stamina -= 4.0
        amount *= 0.25
    hp = maxf(0.0, hp - amount)
    stats_changed.emit()

func _breath_skill() -> void:
    if skill_cooldown > 0.0:
        return
    var cost := 28.0 if not total_concentration else 14.0
    if stamina < cost:
        return
    stamina -= cost
    skill_cooldown = 2.2
    _spawn_blue_flame_arc()
    _hit_in_front(48.0, false)
    _gain_focus(18.0)

func _spawn_blue_flame_arc() -> void:
    var arc := MeshInstance3D.new()
    var mesh := TorusMesh.new()
    mesh.inner_radius = 0.55
    mesh.outer_radius = 1.25
    arc.mesh = mesh
    arc.position = Vector3(0.0, 1.0, -1.0)
    arc.rotation.x = deg_to_rad(90.0)
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.1, 0.55, 1.0, 0.8)
    material.emission_enabled = true
    material.emission = Color(0.05, 0.35, 1.0)
    material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    arc.material_override = material
    add_child(arc)
    var tween := create_tween()
    tween.tween_property(arc, "scale", Vector3(1.8, 1.8, 1.8), 0.28)
    tween.parallel().tween_property(material, "albedo_color:a", 0.0, 0.28)
    tween.tween_callback(arc.queue_free)

func _gain_focus(amount: float) -> void:
    focus = minf(100.0, focus + amount)
    stats_changed.emit()

func _activate_concentration() -> void:
    if focus < 100.0 or total_concentration:
        return
    focus = 0.0
    total_concentration = true
    concentration_time = 8.0
    _camera_bump(0.12)

func _toggle_lock_on() -> void:
    if is_instance_valid(locked_target):
        locked_target = null
        return
    var best_distance := 18.0
    for enemy in get_tree().get_nodes_in_group("enemies"):
        var distance := global_position.distance_to(enemy.global_position)
        if distance < best_distance:
            best_distance = distance
            locked_target = enemy

func _update_lock_on(delta: float) -> void:
    if not is_instance_valid(locked_target):
        locked_target = null
        return
    var flat_target := locked_target.global_position - global_position
    flat_target.y = 0.0
    if flat_target.length() > 22.0:
        locked_target = null
        return
    if flat_target.length() > 0.1:
        var target_angle := atan2(-flat_target.x, -flat_target.z)
        rotation.y = lerp_angle(rotation.y, target_angle, 5.0 * delta)

func _camera_bump(amount: float) -> void:
    var original := spring_arm.position
    var tween := create_tween()
    tween.tween_property(spring_arm, "position:y", original.y + amount, 0.045)
    tween.tween_property(spring_arm, "position:y", original.y, 0.09)

func _build_sword() -> void:
    var mesh := BoxMesh.new()
    mesh.size = Vector3(0.075, 0.055, 1.15)
    sword_mesh.mesh = mesh
    sword_mesh.position = Vector3(0.0, 0.0, -0.58)
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.72, 0.86, 0.95)
    material.metallic = 0.82
    material.roughness = 0.2
    sword_mesh.material_override = material

func _ensure_input_actions() -> void:
    _bind_key("move_forward", KEY_W)
    _bind_key("move_back", KEY_S)
    _bind_key("move_left", KEY_A)
    _bind_key("move_right", KEY_D)
    _bind_key("jump", KEY_SPACE)
    _bind_key("sprint", KEY_SHIFT)
    _bind_key("dodge", KEY_CTRL)
    _bind_key("parry", KEY_Q)
    _bind_key("block", KEY_B)
    _bind_key("breath_skill", KEY_E)
    _bind_key("lock_on", KEY_F)
    _bind_key("concentrate", KEY_R)
    _bind_mouse("light_attack", MOUSE_BUTTON_LEFT)
    _bind_mouse("heavy_attack", MOUSE_BUTTON_RIGHT)

func _bind_key(action: String, key: Key) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var event := InputEventKey.new()
    event.physical_keycode = key
    if not InputMap.action_has_event(action, event):
        InputMap.action_add_event(action, event)

func _bind_mouse(action: String, button: MouseButton) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var event := InputEventMouseButton.new()
    event.button_index = button
    if not InputMap.action_has_event(action, event):
        InputMap.action_add_event(action, event)
