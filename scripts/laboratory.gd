extends Node3D


func _ready() -> void:
	_build_environment()
	_build_room()
	_build_lighting()
	_build_lab_props()


func _build_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.012, 0.025, 0.05)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.34, 0.49, 0.62)
	environment.ambient_light_energy = 0.62
	world_environment.environment = environment
	add_child(world_environment)


func _build_room() -> void:
	var floor_material := _material(Color(0.11, 0.16, 0.21), 0.75, 0.5)
	var wall_material := _material(Color(0.18, 0.24, 0.3), 0.78, 0.42)
	var trim_material := _material(Color(0.08, 0.53, 0.65), 0.24, 0.45, true)
	var inset_material := _material(Color(0.045, 0.08, 0.12), 0.55, 0.6)

	_add_box("Floor", Vector3(0, -0.18, 0), Vector3(22, 0.36, 22), floor_material, true)
	_add_box("NorthWall", Vector3(0, 3.5, -11), Vector3(22, 7, 0.5), wall_material, true, true, 22)
	_add_box("SouthWall", Vector3(0, 3.5, 11), Vector3(22, 7, 0.5), wall_material, true, true, 22)
	_add_box("WestWall", Vector3(-11, 3.5, 0), Vector3(0.5, 7, 22), wall_material, true, true, 22)
	_add_box("EastWall", Vector3(11, 3.5, 0), Vector3(0.5, 7, 22), wall_material, true, true, 22)

	for side in [-1.0, 1.0]:
		_add_box(
			"WallLightTrim", Vector3(side * 10.72, 4.7, 0), Vector3(0.08, 0.12, 18), trim_material
		)
		_add_box(
			"WallPanel", Vector3(side * 10.69, 2.2, 0), Vector3(0.12, 2.1, 5.2), inset_material
		)
		_add_box("UpperBeam", Vector3(side * 10.4, 6.55, 0), Vector3(0.45, 0.3, 21), wall_material)

	for offset in [-8.0, -4.0, 4.0, 8.0]:
		_add_box("FloorGuide", Vector3(offset, 0.008, 0), Vector3(0.035, 0.016, 18), trim_material)
		_add_box("FloorGuide", Vector3(0, 0.009, offset), Vector3(18, 0.018, 0.035), trim_material)

	_add_box("RearDoorInset", Vector3(0, 2.9, -10.72), Vector3(3.2, 5.6, 0.1), inset_material)
	_add_box("RearDoorAccent", Vector3(0, 5.75, -10.62), Vector3(3.35, 0.08, 0.08), trim_material)


func _build_lighting() -> void:
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-52, -28, 0)
	key_light.light_color = Color(0.72, 0.84, 1.0)
	key_light.light_energy = 1.1
	key_light.shadow_enabled = false
	add_child(key_light)

	for light_position in [Vector3(-5, 5.4, -4), Vector3(5, 5.4, -4), Vector3(0, 5.4, 5)]:
		var fill_light := OmniLight3D.new()
		fill_light.position = light_position
		fill_light.light_color = Color(0.32, 0.78, 1.0)
		fill_light.light_energy = 0.8
		fill_light.omni_range = 9.0
		fill_light.shadow_enabled = false
		add_child(fill_light)


func _build_lab_props() -> void:
	var shell_material := _material(Color(0.16, 0.22, 0.29), 0.38, 0.72)
	var screen_material := _material(Color(0.12, 0.75, 0.92), 0.2, 0.35, true)
	var crate_material := _material(Color(0.28, 0.34, 0.39), 0.62, 0.55)
	var white_material := _material(Color(0.68, 0.79, 0.84), 0.35, 0.28)

	_add_box(
		"CentralConsoleBase", Vector3(0, 0.55, -4.8), Vector3(3.8, 1.1, 1.2), shell_material, true
	)
	_add_box(
		"CentralConsoleScreen", Vector3(0, 1.24, -4.54), Vector3(2.7, 0.16, 0.07), screen_material
	)
	_add_box("ConsoleFoot", Vector3(0, 0.11, -4.8), Vector3(4.0, 0.22, 1.35), white_material, true)

	_add_box("TestCrate", Vector3(-3.2, 0.65, 1.0), Vector3(1.3, 1.3, 1.3), crate_material, true)
	_add_box("CrateTop", Vector3(-3.2, 1.32, 1.0), Vector3(1.12, 0.08, 1.12), screen_material)

	for z_position in [-6.0, 0.0, 6.0]:
		_add_box(
			"CeilingLight", Vector3(0, 6.25, z_position), Vector3(4.4, 0.12, 0.48), white_material
		)
		_add_box(
			"CeilingLightCore",
			Vector3(0, 6.17, z_position),
			Vector3(3.4, 0.045, 0.18),
			screen_material
		)

	for side in [-1.0, 1.0]:
		_add_box(
			"WallConsole",
			Vector3(side * 9.7, 1.45, -1.5),
			Vector3(0.22, 1.4, 1.8),
			shell_material,
			true
		)
		_add_box(
			"WallConsoleScreen",
			Vector3(side * 9.55, 1.85, -1.5),
			Vector3(0.06, 0.55, 1.25),
			screen_material
		)


func _add_box(
	box_name: String,
	box_position: Vector3,
	box_size: Vector3,
	box_material: StandardMaterial3D,
	collidable: bool = false,
	portal_compatible: bool = false,
	portal_surface_width: float = 0.0
) -> void:
	var parent: Node3D
	if collidable:
		var body := StaticBody3D.new()
		body.name = box_name
		body.position = box_position
		if portal_compatible:
			body.add_to_group("portal_surfaces")
			body.set_meta("portal_surface_width", portal_surface_width)
			body.set_meta("portal_surface_height", box_size.y)
		add_child(body)
		parent = body

		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = box_size
		collision.shape = shape
		body.add_child(collision)
	else:
		var mesh_node := Node3D.new()
		mesh_node.name = box_name
		mesh_node.position = box_position
		add_child(mesh_node)
		parent = mesh_node

	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = box_size
	mesh_instance.mesh = box_mesh
	mesh_instance.material_override = box_material
	parent.add_child(mesh_instance)


func _material(
	color: Color, roughness: float, metallic: float, emissive: bool = false
) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	if emissive:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 1.25
	return material
