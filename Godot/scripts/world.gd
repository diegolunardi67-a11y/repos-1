extends Spatial

const PLAYER_SCENE = preload("res://scenes/Player.tscn")

func _ready():
    _create_environment()
    _create_ground()
    var player = PLAYER_SCENE.instance()
    player.translation = Vector3(0, 1.2, 0)
    add_child(player)

func _create_environment():
    var sun = DirectionalLight.new()
    sun.rotation_degrees = Vector3(-55, -25, 0)
    sun.light_energy = 0.85
    sun.shadow_enabled = false
    add_child(sun)

    var world_env = WorldEnvironment.new()
    var environment = Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.42, 0.67, 0.78)
    environment.ambient_light_color = Color(0.72, 0.78, 0.72)
    environment.ambient_light_energy = 0.65
    world_env.environment = environment
    add_child(world_env)

func _create_ground():
    var ground = StaticBody.new()
    ground.name = "Ground"
    add_child(ground)

    var mesh_instance = MeshInstance.new()
    var mesh = CubeMesh.new()
    mesh.size = Vector3(100, 1, 100)
    mesh_instance.mesh = mesh
    mesh_instance.translation.y = -0.5
    var material = SpatialMaterial.new()
    material.albedo_color = Color(0.20, 0.42, 0.22)
    mesh_instance.material_override = material
    ground.add_child(mesh_instance)

    var collision = CollisionShape.new()
    var shape = BoxShape.new()
    shape.extents = Vector3(50, 0.5, 50)
    collision.shape = shape
    collision.translation.y = -0.5
    ground.add_child(collision)
