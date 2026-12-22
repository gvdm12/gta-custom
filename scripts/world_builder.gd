extends Node3D

const MAP_HALF_SIZE := 58.0
const ROAD_WIDTH := 9.0
const BLOCK_CENTERS := [-24.0, 24.0]

var materials: Dictionary = {}

func _ready() -> void:
	_setup_environment()
	_create_materials()
	_build_map()
	_build_city()
	_build_props()

func _setup_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.18, 0.38, 0.62)
	sky_material.sky_horizon_color = Color(0.72, 0.82, 0.9)
	sky_material.ground_bottom_color = Color(0.16, 0.18, 0.2)
	sky_material.ground_horizon_color = Color(0.48, 0.55, 0.58)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.0
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _create_materials() -> void:
	materials["grass"] = _material(Color(0.19, 0.34, 0.19))
	materials["road"] = _material(Color(0.105, 0.115, 0.13))
	materials["sidewalk"] = _material(Color(0.48, 0.49, 0.47))
	materials["line"] = _material(Color(0.88, 0.78, 0.42))
	materials["white"] = _material(Color(0.82, 0.84, 0.82))
	materials["tree"] = _material(Color(0.12, 0.31, 0.16))
	materials["trunk"] = _material(Color(0.28, 0.18, 0.11))
	materials["glass"] = _material(Color(0.16, 0.32, 0.42))
	materials["building_a"] = _material(Color(0.62, 0.53, 0.43))
	materials["building_b"] = _material(Color(0.48, 0.53, 0.58))
	materials["building_c"] = _material(Color(0.72, 0.68, 0.57))
	materials["building_d"] = _material(Color(0.39, 0.45, 0.43))

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.88
	return mat

func _build_map() -> void:
	_add_box(Vector3(0, -0.35, 0), Vector3(MAP_HALF_SIZE * 2.0, 0.6, MAP_HALF_SIZE * 2.0), materials["grass"], true, "Ground")
	# Main roads crossing the small neighborhood.
	_add_box(Vector3(0, -0.02, 0), Vector3(MAP_HALF_SIZE * 2.0, 0.12, ROAD_WIDTH), materials["road"], false)
	_add_box(Vector3(0, -0.015, 0), Vector3(ROAD_WIDTH, 0.13, MAP_HALF_SIZE * 2.0), materials["road"], false)
	# Sidewalks along both sides of each road.
	for offset in [-1.0, 1.0]:
		var side: float = float(offset) * (ROAD_WIDTH * 0.5 + 1.0)
		_add_box(Vector3(0, 0.04, side), Vector3(MAP_HALF_SIZE * 2.0, 0.22, 1.6), materials["sidewalk"], false)
		_add_box(Vector3(side, 0.04, 0), Vector3(1.6, 0.22, MAP_HALF_SIZE * 2.0), materials["sidewalk"], false)
	# Short dashed lane markings.
	for i in range(-5, 6):
		var p := float(i) * 9.5
		_add_box(Vector3(p, 0.055, 0), Vector3(3.2, 0.025, 0.16), materials["line"], false)
		_add_box(Vector3(0, 0.055, p), Vector3(0.16, 0.025, 3.2), materials["line"], false)
	# Map edge barriers keep the player inside the playable area.
	for edge in [-MAP_HALF_SIZE, MAP_HALF_SIZE]:
		_add_box(Vector3(edge, 1.2, 0), Vector3(1.0, 2.4, MAP_HALF_SIZE * 2.0), materials["building_d"], true, "Boundary")
		_add_box(Vector3(0, 1.2, edge), Vector3(MAP_HALF_SIZE * 2.0, 2.4, 1.0), materials["building_d"], true, "Boundary")

func _build_city() -> void:
	var building_materials: Array[Material] = [materials["building_a"], materials["building_b"], materials["building_c"], materials["building_d"]]
	var index := 0
	for x in BLOCK_CENTERS:
		for z in BLOCK_CENTERS:
			# Four buildings in each block, with a small open courtyard.
			for dx in [-5.0, 5.0]:
				for dz in [-5.0, 5.0]:
					var height := 5.0 + float((index * 7) % 5) * 1.5
					var width := 6.0 + float(index % 2)
					var building_pos := Vector3(x + dx, height * 0.5, z + dz)
					var building_size := Vector3(width, height, 6.0)
					_add_box(building_pos, building_size, building_materials[index % building_materials.size()], true, "Building")
					# Simple dark window bands on the street-facing walls.
					_add_box(Vector3(building_pos.x, height * 0.62, building_pos.z - 3.04), Vector3(width * 0.72, 0.8, 0.06), materials["glass"], false)
					index += 1

func _build_props() -> void:
	# Trees and street lamps make the streets easier to read.
	for x in [-48.0, -12.0, 12.0, 48.0]:
		for z in [-48.0, -12.0, 12.0, 48.0]:
			if absf(x) > 10.0 or absf(z) > 10.0:
				_add_tree(Vector3(x, 0, z))
	for p in [Vector3(-7, 0, -7), Vector3(7, 0, -7), Vector3(-7, 0, 7), Vector3(7, 0, 7)]:
		_add_lamp(p)

func _add_tree(pos: Vector3) -> void:
	_add_box(pos + Vector3(0, 1.0, 0), Vector3(0.45, 2.0, 0.45), materials["trunk"], false)
	var crown := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 1.35
	mesh.height = 2.5
	crown.mesh = mesh
	crown.position = pos + Vector3(0, 2.7, 0)
	crown.material_override = materials["tree"]
	add_child(crown)

func _add_lamp(pos: Vector3) -> void:
	_add_box(pos + Vector3(0, 2.0, 0), Vector3(0.12, 4.0, 0.12), materials["white"], false)
	_add_box(pos + Vector3(0.35, 4.0, 0), Vector3(0.8, 0.16, 0.3), materials["line"], false)

func _add_box(pos: Vector3, size: Vector3, mat: Material, collision: bool, node_name: String = "Prop") -> void:
	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh_instance.mesh = box_mesh
	mesh_instance.material_override = mat
	mesh_instance.position = pos
	if collision:
		var body := StaticBody3D.new()
		body.name = node_name
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		body.position = pos
		body.add_child(shape)
		body.add_child(mesh_instance)
		add_child(body)
	else:
		add_child(mesh_instance)
