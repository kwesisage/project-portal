class_name PortalGun
extends Node3D

signal aim_feedback(is_valid: bool, reason: String, portal_type: int)

const PORTAL_BLUE := 0
const PORTAL_ORANGE := 1
const PORTAL_SCENE: PackedScene = preload("res://scenes/portal_surface.tscn")
const MAX_SHOT_DISTANCE := 40.0
const PORTAL_HALF_WIDTH := 0.85
const PORTAL_HALF_HEIGHT := 1.4
const EDGE_MARGIN := 0.08
const BODY_FIT_MARGIN := 0.04
const SURFACE_OFFSET := 0.045
const TELEPORT_COOLDOWN := 0.28
const EXIT_CLEARANCE := 0.16

var blue_portal: PortalSurface
var orange_portal: PortalSurface
var aim_candidate: Dictionary = {}
var selected_portal_type := PORTAL_BLUE
var queued_portal_type := -1
var teleport_cooldown := 0.0
var last_feedback_reason := ""
var last_feedback_valid := false
var last_feedback_type := -1

@onready var camera: Camera3D = get_parent() as Camera3D
@onready var player: CharacterBody3D = camera.get_parent() as CharacterBody3D


func _ready() -> void:
	_build_view_model()


func _physics_process(_delta: float) -> void:
	_refresh_aim_candidate()
	if queued_portal_type >= 0:
		selected_portal_type = queued_portal_type
		_place_requested_portal(queued_portal_type)
		queued_portal_type = -1


func request_fire(portal_type: int) -> void:
	if portal_type != PORTAL_BLUE and portal_type != PORTAL_ORANGE:
		push_error("PortalGun received an unknown portal type.")
		return
	selected_portal_type = portal_type
	queued_portal_type = portal_type


func try_teleport(character: CharacterBody3D, delta: float) -> void:
	teleport_cooldown = maxf(teleport_cooldown - delta, 0.0)
	if teleport_cooldown > 0.0 or blue_portal == null or orange_portal == null:
		return
	if not is_instance_valid(blue_portal) or not is_instance_valid(orange_portal):
		return

	var body_dimensions := _get_portal_body_dimensions(character)
	if body_dimensions == Vector2.ZERO:
		return
	var body_radius := body_dimensions.x
	var body_height := body_dimensions.y
	var center_offset := Vector3.UP * (body_height * 0.5)
	var start_center := character.global_position + center_offset
	var end_center := start_center + character.velocity * delta

	for source in [blue_portal, orange_portal]:
		var destination := orange_portal if source == blue_portal else blue_portal
		var source_inverse := source.global_transform.affine_inverse()
		var start_local: Vector3 = source_inverse * start_center
		var end_local: Vector3 = source_inverse * end_center
		if start_local.z <= body_radius or end_local.z > body_radius:
			continue

		var travel_distance := start_local.z - end_local.z
		if travel_distance <= 0.0:
			continue
		var crossing_fraction := (start_local.z - body_radius) / travel_distance
		var crossing_local := start_local.lerp(end_local, crossing_fraction)
		if not _fits_portal_aperture(crossing_local, body_radius, body_height):
			continue
		if _teleport_through(
			character, source, destination, crossing_local, body_dimensions, center_offset
		):
			teleport_cooldown = TELEPORT_COOLDOWN
			return


func _refresh_aim_candidate() -> void:
	var hit := _cast_aim_ray()
	aim_candidate = _evaluate_hit(hit)
	var is_valid := bool(aim_candidate.get("valid", false))
	var reason := String(aim_candidate.get("reason", "NO PORTAL SURFACE"))
	if (
		is_valid != last_feedback_valid
		or reason != last_feedback_reason
		or selected_portal_type != last_feedback_type
	):
		last_feedback_valid = is_valid
		last_feedback_reason = reason
		last_feedback_type = selected_portal_type
		aim_feedback.emit(is_valid, reason, selected_portal_type)


func _cast_aim_ray() -> Dictionary:
	var ray_end := camera.global_position - camera.global_transform.basis.z * MAX_SHOT_DISTANCE
	var query := PhysicsRayQueryParameters3D.create(camera.global_position, ray_end)
	query.collision_mask = 1
	query.exclude = [player.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query)


func _evaluate_hit(hit: Dictionary) -> Dictionary:
	if hit.is_empty():
		return _invalid_candidate("NO PORTAL SURFACE")

	var surface := hit.get("collider") as StaticBody3D
	if surface == null or not surface.is_in_group("portal_surfaces"):
		return _invalid_candidate("PORTALS ONLY FIT DESIGNATED WALLS")
	return _evaluate_wall_hit(hit, surface)


func _evaluate_wall_hit(hit: Dictionary, surface: StaticBody3D) -> Dictionary:
	var normal: Vector3 = hit["normal"]
	if absf(normal.y) > 0.15:
		return _invalid_candidate("PORTALS NEED A VERTICAL WALL")

	var surface_width := float(surface.get_meta("portal_surface_width", 0.0))
	var surface_height := float(surface.get_meta("portal_surface_height", 0.0))
	var body_dimensions := _get_portal_body_dimensions(player)
	if body_dimensions == Vector2.ZERO:
		return _invalid_candidate("PLAYER COLLISION SHAPE UNAVAILABLE")
	var body_height := body_dimensions.y
	var minimum_y := maxf(
		player.global_position.y + body_height - PORTAL_HALF_HEIGHT - BODY_FIT_MARGIN,
		surface.global_position.y - surface_height * 0.5 + PORTAL_HALF_HEIGHT
	)
	var maximum_y := minf(
		player.global_position.y + PORTAL_HALF_HEIGHT + BODY_FIT_MARGIN,
		surface.global_position.y + surface_height * 0.5 - PORTAL_HALF_HEIGHT
	)
	if surface_width <= 0.0 or surface_height <= 0.0 or minimum_y > maximum_y:
		return _invalid_candidate("NOT ENOUGH WALL CLEARANCE")

	var normal_right := Vector3.UP.cross(normal).normalized()
	var hit_position: Vector3 = hit["position"]
	var portal_center := hit_position
	portal_center.y = clampf(hit_position.y, minimum_y, maximum_y)
	var horizontal_offset := absf((portal_center - surface.global_position).dot(normal_right))
	if horizontal_offset > surface_width * 0.5 - PORTAL_HALF_WIDTH - EDGE_MARGIN:
		return _invalid_candidate("AIM CLOSER TO THE WALL CENTER")

	var portal_basis := Basis.looking_at(-normal, Vector3.UP)
	return {
		"valid": true,
		"reason": "PORTAL SURFACE READY",
		"position": portal_center + normal * SURFACE_OFFSET,
		"normal": normal,
		"basis": portal_basis,
		"surface": surface
	}


func _invalid_candidate(reason: String) -> Dictionary:
	return {"valid": false, "reason": reason}


func _place_requested_portal(portal_type: int) -> void:
	if not bool(aim_candidate.get("valid", false)):
		return

	var scene_root := get_tree().current_scene
	if scene_root == null:
		push_error("PortalGun cannot place portals without an active scene.")
		return

	var portal := PORTAL_SCENE.instantiate() as PortalSurface
	if portal == null:
		push_error("PortalGun could not instantiate the portal surface scene.")
		return
	portal.configure(portal_type)
	scene_root.add_child(portal)
	portal.global_transform = Transform3D(aim_candidate["basis"], aim_candidate["position"])

	if portal_type == PORTAL_BLUE:
		if is_instance_valid(blue_portal):
			blue_portal.queue_free()
		blue_portal = portal
	else:
		if is_instance_valid(orange_portal):
			orange_portal.queue_free()
		orange_portal = portal


func _fits_portal_aperture(local_center: Vector3, body_radius: float, body_height: float) -> bool:
	var horizontal_limit := PORTAL_HALF_WIDTH - body_radius + BODY_FIT_MARGIN
	var vertical_extent := absf(local_center.y) + body_height * 0.5
	return (
		absf(local_center.x) <= horizontal_limit
		and vertical_extent <= PORTAL_HALF_HEIGHT + BODY_FIT_MARGIN
	)


func _get_portal_body_dimensions(character: CharacterBody3D) -> Vector2:
	var collision_shape := character.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if collision_shape == null:
		return Vector2.ZERO
	var capsule := collision_shape.shape as CapsuleShape3D
	if capsule == null:
		return Vector2.ZERO
	return Vector2(capsule.radius, capsule.height)


func _teleport_through(
	character: CharacterBody3D,
	source: PortalSurface,
	destination: PortalSurface,
	crossing_local: Vector3,
	body_dimensions: Vector2,
	center_offset: Vector3
) -> bool:
	var half_turn := Basis(Vector3.UP, PI)
	var transformed_basis := (
		destination.global_transform.basis
		* half_turn
		* source.global_transform.basis.inverse()
		* character.global_transform.basis
	)
	var source_local_velocity := source.global_transform.basis.inverse() * character.velocity
	var transformed_velocity := (
		destination.global_transform.basis * half_turn * source_local_velocity
	)
	var destination_normal := destination.global_transform.basis.z
	var exit_offsets := [
		body_dimensions.x + EXIT_CLEARANCE, body_dimensions.x + 0.4, body_dimensions.x + 0.75
	]

	for exit_offset in exit_offsets:
		var destination_center: Vector3 = (
			destination.global_transform * Vector3(-crossing_local.x, crossing_local.y, exit_offset)
		)
		var destination_position := destination_center - center_offset
		var target_transform := Transform3D(transformed_basis, destination_position)
		if character.test_move(target_transform, destination_normal * 0.12):
			continue
		character.global_transform = target_transform
		character.velocity = transformed_velocity
		return true
	return false


func _build_view_model() -> void:
	var shell := _view_material(Color(0.18, 0.25, 0.31), 0.72)
	var dark := _view_material(Color(0.045, 0.065, 0.08), 0.2)
	var blue := _view_material(Color(0.08, 0.62, 1.0), 2.0)
	var orange := _view_material(Color(1.0, 0.32, 0.06), 2.0)
	_add_view_box("GunHousing", Vector3.ZERO, Vector3(0.24, 0.18, 0.36), shell)
	_add_view_box("GunTop", Vector3(0, 0.11, 0.015), Vector3(0.19, 0.055, 0.2), dark)
	_add_view_box("GunGrip", Vector3(0, -0.15, 0.075), Vector3(0.13, 0.24, 0.17), dark)
	_add_view_box("BlueEmitter", Vector3(-0.13, 0.01, -0.06), Vector3(0.035, 0.08, 0.1), blue)
	_add_view_box("OrangeEmitter", Vector3(0.13, 0.01, -0.06), Vector3(0.035, 0.08, 0.1), orange)

	var barrel := MeshInstance3D.new()
	var barrel_mesh := CylinderMesh.new()
	barrel_mesh.top_radius = 0.055
	barrel_mesh.bottom_radius = 0.075
	barrel_mesh.height = 0.38
	barrel_mesh.radial_segments = 12
	barrel.mesh = barrel_mesh
	barrel.material_override = dark
	barrel.position = Vector3(0, 0, -0.31)
	barrel.rotation_degrees.x = -90.0
	add_child(barrel)


func _add_view_box(
	box_name: String, box_position: Vector3, box_size: Vector3, material: StandardMaterial3D
) -> void:
	var mesh_node := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = box_size
	mesh_node.name = box_name
	mesh_node.position = box_position
	mesh_node.mesh = box_mesh
	mesh_node.material_override = material
	add_child(mesh_node)


func _view_material(color: Color, emission_energy: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.72
	material.roughness = 0.28
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = emission_energy
	return material
