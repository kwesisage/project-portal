class_name FirstPersonPlayer
extends CharacterBody3D

const WALK_SPEED := 4.2
const SPRINT_SPEED := 6.2
const JUMP_VELOCITY := 4.8
const MOUSE_SENSITIVITY := 0.0025
const TOUCH_SENSITIVITY := 0.006

var virtual_movement := Vector2.ZERO
var jump_requested := false
var touch_device := false

@onready var camera: Camera3D = $Camera3D
@onready var portal_gun: PortalGun = $Camera3D/PortalGun


func _ready() -> void:
	touch_device = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
	if touch_device:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_rotation(event.relative, MOUSE_SENSITIVITY)
	elif event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_ESCAPE:
				Input.mouse_mode = (
					Input.MOUSE_MODE_VISIBLE
					if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
					else Input.MOUSE_MODE_CAPTURED
				)
			KEY_Q:
				request_portal_shot(PortalGun.PORTAL_BLUE)
			KEY_E:
				request_portal_shot(PortalGun.PORTAL_ORANGE)
	elif event is InputEventMouseButton and event.pressed and not touch_device:
		if event.button_index == MOUSE_BUTTON_LEFT:
			request_portal_shot(PortalGun.PORTAL_BLUE)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			request_portal_shot(PortalGun.PORTAL_ORANGE)
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= ProjectSettings.get_setting("physics/3d/default_gravity") * delta
	elif jump_requested or Input.is_key_pressed(KEY_SPACE):
		velocity.y = JUMP_VELOCITY
	jump_requested = false

	var input_direction := virtual_movement
	if not touch_device or input_direction.length_squared() < 0.001:
		input_direction = _keyboard_movement()
	input_direction = input_direction.limit_length(1.0)

	var local_direction := Vector3(input_direction.x, 0.0, input_direction.y)
	var world_direction := (global_transform.basis * local_direction).normalized()
	var speed := SPRINT_SPEED if Input.is_key_pressed(KEY_SHIFT) else WALK_SPEED
	velocity.x = world_direction.x * speed
	velocity.z = world_direction.z * speed
	portal_gun.try_teleport(self, delta)
	move_and_slide()


func set_virtual_movement(direction: Vector2) -> void:
	virtual_movement = direction


func apply_look(delta: Vector2) -> void:
	_apply_rotation(delta, TOUCH_SENSITIVITY)


func request_jump() -> void:
	jump_requested = true


func request_portal_shot(portal_type: int) -> void:
	portal_gun.request_fire(portal_type)


func _apply_rotation(relative: Vector2, sensitivity: float) -> void:
	rotate_y(-relative.x * sensitivity)
	camera.rotation.x = clampf(
		camera.rotation.x - relative.y * sensitivity, deg_to_rad(-85.0), deg_to_rad(85.0)
	)


func _keyboard_movement() -> Vector2:
	var direction := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		direction.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		direction.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		direction.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		direction.y += 1.0
	return direction.normalized()
