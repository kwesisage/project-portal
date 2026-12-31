class_name PortalSurface
extends Node3D

const PORTAL_BLUE := 0
const PORTAL_ORANGE := 1
const BLUE_COLOR := Color(0.12, 0.67, 1.0)
const ORANGE_COLOR := Color(1.0, 0.38, 0.08)

var portal_type := PORTAL_BLUE

@onready var surface: MeshInstance3D = $Surface
@onready var frame: MeshInstance3D = $Frame


func _ready() -> void:
	var shared_material := surface.material_override as ShaderMaterial
	if shared_material != null:
		surface.material_override = shared_material.duplicate()
	_apply_color()


func configure(new_portal_type: int) -> void:
	if new_portal_type != PORTAL_BLUE and new_portal_type != PORTAL_ORANGE:
		push_error("PortalSurface received an unknown portal type.")
		return
	portal_type = new_portal_type
	if is_node_ready():
		_apply_color()


func _apply_color() -> void:
	var portal_color := BLUE_COLOR if portal_type == PORTAL_BLUE else ORANGE_COLOR
	var shader_material := surface.material_override as ShaderMaterial
	if shader_material != null:
		shader_material.set_shader_parameter("portal_color", Color(portal_color, 1.0))

	var frame_material := StandardMaterial3D.new()
	frame_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	frame_material.albedo_color = portal_color
	frame_material.emission_enabled = true
	frame_material.emission = portal_color
	frame_material.emission_energy_multiplier = 1.8
	frame.material_override = frame_material
