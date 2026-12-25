extends KinematicBody

export var walk_speed := 5.0
export var sprint_speed := 7.0
export var jump_speed := 5.0
export var gravity := 14.0
export var mouse_sensitivity := 0.12

var velocity := Vector3.ZERO
var camera_pitch := 0.0
onready var camera_pivot = $CameraPivot

func _ready():
    Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event):
    if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
        rotate_y(deg2rad(-event.relative.x * mouse_sensitivity))
        camera_pitch = clamp(camera_pitch - event.relative.y * mouse_sensitivity, -55.0, 35.0)
        camera_pivot.rotation_degrees.x = camera_pitch
    if event is InputEventKey and event.pressed and event.scancode == KEY_ESCAPE:
        Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _physics_process(delta):
    var input_vector = Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    ).normalized()

    var direction = (transform.basis.x * input_vector.x + transform.basis.z * input_vector.y).normalized()
    var speed = sprint_speed if Input.is_action_pressed("sprint") else walk_speed

    velocity.x = direction.x * speed
    velocity.z = direction.z * speed

    if is_on_floor():
        if Input.is_action_just_pressed("jump"):
            velocity.y = jump_speed
        elif velocity.y < 0:
            velocity.y = 0
    else:
        velocity.y -= gravity * delta

    velocity = move_and_slide(velocity, Vector3.UP)
