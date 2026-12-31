class_name TouchHUD
extends Control

signal movement_changed(direction: Vector2)
signal look_changed(relative: Vector2)
signal jump_pressed
signal portal_fired(portal_type: int)

const JOYSTICK_RADIUS := 72.0
const JUMP_RADIUS := 52.0
const PORTAL_BUTTON_RADIUS := 35.0
const PORTAL_BLUE := 0
const PORTAL_ORANGE := 1

var touch_enabled := false
var left_touch_id := -1
var look_touch_id := -1
var jump_touch_id := -1
var blue_touch_id := -1
var orange_touch_id := -1
var joystick_offset := Vector2.ZERO
var portal_aim_valid := false
var portal_aim_reason := "NO PORTAL SURFACE"
var selected_portal_type := PORTAL_BLUE


func _ready() -> void:
	touch_enabled = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
	mouse_filter = Control.MOUSE_FILTER_STOP if touch_enabled else Control.MOUSE_FILTER_IGNORE
	set_process_input(touch_enabled)
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var color := _portal_color(selected_portal_type) if portal_aim_valid else Color(1.0, 0.28, 0.24)
	draw_line(center + Vector2(-9, 0), center + Vector2(-3, 0), color, 2.0)
	draw_line(center + Vector2(3, 0), center + Vector2(9, 0), color, 2.0)
	draw_line(center + Vector2(0, -9), center + Vector2(0, -3), color, 2.0)
	draw_line(center + Vector2(0, 3), center + Vector2(0, 9), color, 2.0)
	var feedback := (
		"%s PORTAL READY" % _portal_name(selected_portal_type)
		if portal_aim_valid
		else portal_aim_reason
	)
	_draw_centered_text(feedback, center + Vector2(0, 38), 14, color)

	if not touch_enabled:
		return

	var joystick_center := _joystick_center()
	var jump_center := _jump_center()
	var blue_center := _blue_button_center()
	var orange_center := _orange_button_center()
	var portal_button_radius := _portal_button_radius()
	draw_circle(joystick_center, JOYSTICK_RADIUS, Color(0.1, 0.36, 0.48, 0.22))
	draw_arc(joystick_center, JOYSTICK_RADIUS, 0, TAU, 48, Color(0.52, 0.9, 1.0, 0.55), 2.0)
	draw_circle(joystick_center + joystick_offset, 27.0, Color(0.45, 0.86, 1.0, 0.58))
	draw_circle(jump_center, JUMP_RADIUS, Color(0.12, 0.4, 0.53, 0.46))
	draw_arc(jump_center, JUMP_RADIUS, 0, TAU, 40, Color(0.62, 0.94, 1.0, 0.78), 2.0)
	draw_circle(blue_center, portal_button_radius, Color(0.04, 0.28, 0.58, 0.72))
	draw_arc(blue_center, portal_button_radius, 0, TAU, 36, _portal_color(PORTAL_BLUE), 2.0)
	draw_circle(orange_center, portal_button_radius, Color(0.5, 0.18, 0.045, 0.72))
	draw_arc(orange_center, portal_button_radius, 0, TAU, 36, _portal_color(PORTAL_ORANGE), 2.0)
	_draw_centered_text("JUMP", jump_center + Vector2(0, 6), 15, Color.WHITE)
	_draw_centered_text("BLUE", blue_center + Vector2(0, 5), 11, Color.WHITE)
	_draw_centered_text("ORANGE", orange_center + Vector2(0, 5), 10, Color.WHITE)
	_draw_centered_text(
		"DRAG TO LOOK", Vector2(size.x * 0.75, size.y * 0.2), 14, Color(0.75, 0.9, 1, 0.72)
	)


func _gui_input(event: InputEvent) -> void:
	if not touch_enabled:
		return

	if event is InputEventScreenTouch:
		if event.pressed:
			_begin_touch(event.index, event.position)
		else:
			_end_touch(event.index)
		accept_event()
	elif event is InputEventScreenDrag:
		if event.index == left_touch_id:
			_update_joystick(event.position)
		elif event.index == look_touch_id:
			look_changed.emit(event.relative)
		accept_event()


func _begin_touch(index: int, position: Vector2) -> void:
	if _inside_jump_button(position) and jump_touch_id == -1:
		jump_touch_id = index
		jump_pressed.emit()
	elif _inside_blue_button(position) and blue_touch_id == -1:
		blue_touch_id = index
		portal_fired.emit(PORTAL_BLUE)
	elif _inside_orange_button(position) and orange_touch_id == -1:
		orange_touch_id = index
		portal_fired.emit(PORTAL_ORANGE)
	elif position.x < size.x * 0.45 and left_touch_id == -1:
		left_touch_id = index
		_update_joystick(position)
	elif position.x >= size.x * 0.45 and look_touch_id == -1:
		look_touch_id = index


func _end_touch(index: int) -> void:
	if index == left_touch_id:
		left_touch_id = -1
		joystick_offset = Vector2.ZERO
		movement_changed.emit(Vector2.ZERO)
	elif index == look_touch_id:
		look_touch_id = -1
	elif index == jump_touch_id:
		jump_touch_id = -1
	elif index == blue_touch_id:
		blue_touch_id = -1
	elif index == orange_touch_id:
		orange_touch_id = -1
	queue_redraw()


func _update_joystick(position: Vector2) -> void:
	joystick_offset = (position - _joystick_center()).limit_length(JOYSTICK_RADIUS)
	movement_changed.emit(joystick_offset / JOYSTICK_RADIUS)
	queue_redraw()


func _inside_jump_button(position: Vector2) -> bool:
	return position.distance_to(_jump_center()) <= JUMP_RADIUS * 1.35


func _inside_blue_button(position: Vector2) -> bool:
	return position.distance_to(_blue_button_center()) <= _portal_button_radius() * 1.15


func _inside_orange_button(position: Vector2) -> bool:
	return position.distance_to(_orange_button_center()) <= _portal_button_radius() * 1.15


func _joystick_center() -> Vector2:
	return Vector2(maxf(size.x * 0.17, JOYSTICK_RADIUS + 14.0), size.y * 0.78)


func _jump_center() -> Vector2:
	return Vector2(size.x * 0.86, size.y * 0.79)


func _blue_button_center() -> Vector2:
	return _orange_button_center() - Vector2(_portal_button_radius() * 2.0 + 12.0, 0.0)


func _orange_button_center() -> Vector2:
	var radius := _portal_button_radius()
	return Vector2(minf(size.x - radius - 16.0, size.x * 0.91), size.y * 0.51)


func _portal_button_radius() -> float:
	return minf(PORTAL_BUTTON_RADIUS, size.x * 0.075)


func set_portal_feedback(is_valid: bool, reason: String, portal_type: int) -> void:
	portal_aim_valid = is_valid
	portal_aim_reason = reason
	selected_portal_type = portal_type
	queue_redraw()


func _portal_color(portal_type: int) -> Color:
	return Color(0.12, 0.67, 1.0) if portal_type == PORTAL_BLUE else Color(1.0, 0.38, 0.08)


func _portal_name(portal_type: int) -> String:
	return "BLUE" if portal_type == PORTAL_BLUE else "ORANGE"


func _draw_centered_text(text: String, position: Vector2, font_size: int, color: Color) -> void:
	var font := get_theme_default_font()
	var text_width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(
		font,
		position - Vector2(text_width * 0.5, 0),
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		color
	)
