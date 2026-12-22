extends Node3D

# Карта вдохновлена планировкой Карабудахкента:
# узкие извилистые улицы, отдельные дворы и малоэтажная застройка.
const WORLD_SIZE := 440.0
const ROAD_WIDTH := 6.5
const HOUSE_COLORS := [
	Color(0.72, 0.66, 0.55),
	Color(0.76, 0.73, 0.65),
	Color(0.62, 0.58, 0.51),
	Color(0.69, 0.72, 0.70),
	Color(0.79, 0.75, 0.66),
	Color(0.57, 0.61, 0.62)
]

var grass_material: StandardMaterial3D
var asphalt_material: StandardMaterial3D
var shoulder_material: StandardMaterial3D
var concrete_material: StandardMaterial3D
var fence_material: StandardMaterial3D
var roof_material: StandardMaterial3D
var window_material: StandardMaterial3D
var trunk_material: StandardMaterial3D
var leaf_material: StandardMaterial3D
var pole_material: StandardMaterial3D
var house_materials: Array[StandardMaterial3D] = []

var leshchinskogo: Array[Vector3] = [
	Vector3(-205, 0, 42), Vector3(-165, 0, 31), Vector3(-125, 0, 17),
	Vector3(-82, 0, 11), Vector3(-42, 0, 5), Vector3(2, 0, -5),
	Vector3(48, 0, -17), Vector3(91, 0, -23), Vector3(135, 0, -17),
	Vector3(190, 0, -2)
]
var side_street_west: Array[Vector3] = [
	Vector3(-112, 0, -185), Vector3(-105, 0, -135), Vector3(-96, 0, -88),
	Vector3(-84, 0, -40), Vector3(-82, 0, 11), Vector3(-91, 0, 58),
	Vector3(-102, 0, 112), Vector3(-108, 0, 184)
]
var side_street_east: Array[Vector3] = [
	Vector3(72, 0, -190), Vector3(65, 0, -145), Vector3(58, 0, -96),
	Vector3(53, 0, -53), Vector3(48, 0, -17), Vector3(55, 0, 34),
	Vector3(68, 0, 83), Vector3(82, 0, 132), Vector3(91, 0, 185)
]
var northern_lane: Array[Vector3] = [
	Vector3(-195, 0, -94), Vector3(-151, 0, -89), Vector3(-105, 0, -83),
	Vector3(-60, 0, -75), Vector3(-15, 0, -69), Vector3(30, 0, -66),
	Vector3(76, 0, -69), Vector3(126, 0, -78), Vector3(190, 0, -91)
]
var southern_lane: Array[Vector3] = [
	Vector3(-195, 0, 124), Vector3(-150, 0, 118), Vector3(-105, 0, 112),
	Vector3(-58, 0, 105), Vector3(-12, 0, 99), Vector3(34, 0, 93),
	Vector3(80, 0, 91), Vector3(128, 0, 99), Vector3(190, 0, 113)
]

func _ready() -> void:
	_create_materials()
	_setup_environment()
	_create_ground()
	_build_roads()
	_build_houses()
	_build_village_details()

func _create_materials() -> void:
	grass_material = _mat(Color(0.30, 0.36, 0.25), 1.0)
	asphalt_material = _mat(Color(0.105, 0.11, 0.115), 0.96)
	shoulder_material = _mat(Color(0.43, 0.39, 0.31), 1.0)
	concrete_material = _mat(Color(0.48, 0.47, 0.43), 0.95)
	fence_material = _mat(Color(0.48, 0.43, 0.35), 0.9)
	roof_material = _mat(Color(0.30, 0.22, 0.18), 0.92)
	window_material = _mat(Color(0.12, 0.20, 0.23), 0.35)
	trunk_material = _mat(Color(0.27, 0.18, 0.12), 1.0)
	leaf_material = _mat(Color(0.16, 0.29, 0.15), 1.0)
	pole_material = _mat(Color(0.25, 0.25, 0.23), 0.8)
	for color in HOUSE_COLORS:
		house_materials.append(_mat(color, 0.95))

func _mat(color: Color, roughness_value: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness_value
	return material

func _setup_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.20, 0.38, 0.57)
	sky_material.sky_horizon_color = Color(0.76, 0.81, 0.82)
	sky_material.ground_bottom_color = Color(0.22, 0.23, 0.20)
	sky_material.ground_horizon_color = Color(0.57, 0.59, 0.54)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.0
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _create_ground() -> void:
	var ground_body := StaticBody3D.new()
	ground_body.name = "Terrain"
	var ground_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(WORLD_SIZE, WORLD_SIZE)
	ground_mesh.mesh = plane
	ground_mesh.material_override = grass_material
	ground_mesh.position.y = -0.56
	ground_body.add_child(ground_mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(WORLD_SIZE, 1.0, WORLD_SIZE)
	collision.shape = shape
	collision.position.y = -0.485
	ground_body.add_child(collision)
	add_child(ground_body)

func _build_roads() -> void:
	_add_road(leshchinskogo, ROAD_WIDTH + 1.4, shoulder_material)
	_add_road(leshchinskogo, ROAD_WIDTH, asphalt_material)
	_add_road(side_street_west, ROAD_WIDTH + 1.0, shoulder_material)
	_add_road(side_street_west, ROAD_WIDTH - 0.5, asphalt_material)
	_add_road(side_street_east, ROAD_WIDTH + 1.0, shoulder_material)
	_add_road(side_street_east, ROAD_WIDTH - 0.5, asphalt_material)
	_add_road(northern_lane, 5.5, shoulder_material)
	_add_road(northern_lane, 4.5, asphalt_material)
	_add_road(southern_lane, 5.5, shoulder_material)
	_add_road(southern_lane, 4.5, asphalt_material)
	_add_street_name(Vector3(-12, 0.08, -14), "УЛИЦА ЛЕЩИНСКОГО", 0.0)
	_add_street_name(Vector3(-111, 0.08, -34), "УЛИЦА КРАСНОФЛОТСКАЯ", 0.0)
	_add_street_name(Vector3(72, 0.08, -91), "УЛИЦА ЛЕСХОЗНАЯ", 0.0)
	_add_street_name(Vector3(-166, 0.08, 132), "УЛИЦА ЛЕНИНГРАДСКАЯ", 0.0)

func _add_road(path: Array[Vector3], width: float, material: Material) -> void:
	var samples := _smooth_path(path, 7)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(samples.size() - 1):
		var a := samples[i]
		var b := samples[i + 1]
		var direction := (b - a).normalized()
		var side := Vector3(-direction.z, 0, direction.x) * width * 0.5
		var a_left := a + side + Vector3(0, 0.015, 0)
		var a_right := a - side + Vector3(0, 0.015, 0)
		var b_left := b + side + Vector3(0, 0.015, 0)
		var b_right := b - side + Vector3(0, 0.015, 0)
		surface.add_vertex(a_left)
		surface.add_vertex(a_right)
		surface.add_vertex(b_left)
		surface.add_vertex(a_right)
		surface.add_vertex(b_right)
		surface.add_vertex(b_left)
	surface.generate_normals()
	var road_mesh := MeshInstance3D.new()
	road_mesh.name = "RoadSurface"
	road_mesh.mesh = surface.commit()
	road_mesh.material_override = material
	add_child(road_mesh)

func _smooth_path(points: Array[Vector3], subdivisions: int) -> Array[Vector3]:
	var result: Array[Vector3] = []
	if points.size() < 2:
		return points
	for i in range(points.size() - 1):
		var p0: Vector3 = points[maxi(i - 1, 0)]
		var p1: Vector3 = points[i]
		var p2: Vector3 = points[i + 1]
		var p3: Vector3 = points[mini(i + 2, points.size() - 1)]
		for step in range(subdivisions):
			var t := float(step) / float(subdivisions)
			var t2 := t * t
			var t3 := t2 * t
			var point := 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)
			result.append(point)
	result.append(points[points.size() - 1])
	return result

func _build_houses() -> void:
	_place_houses(leshchinskogo, 8, 1.0, 17.0, 11)
	_place_houses(leshchinskogo, 8, -1.0, 17.0, 29)
	_place_houses(side_street_west, 7, 1.0, 15.0, 47)
	_place_houses(side_street_west, 7, -1.0, 15.0, 63)
	_place_houses(side_street_east, 7, 1.0, 15.0, 83)
	_place_houses(side_street_east, 7, -1.0, 15.0, 101)
	_place_houses(northern_lane, 6, 1.0, 14.0, 123)
	_place_houses(northern_lane, 6, -1.0, 14.0, 141)
	_place_houses(southern_lane, 6, 1.0, 14.0, 163)
	_place_houses(southern_lane, 6, -1.0, 14.0, 181)

func _place_houses(path: Array[Vector3], count: int, side_sign: float, offset: float, seed_value: int) -> void:
	var samples := _smooth_path(path, 12)
	for i in range(count):
		var t := (float(i) + 0.45) / float(count)
		var sample_index := clampi(int(t * float(samples.size() - 1)), 1, samples.size() - 2)
		var road_point: Vector3 = samples[sample_index]
		var tangent := (samples[sample_index + 1] - samples[sample_index - 1]).normalized()
		var side := Vector3(-tangent.z, 0, tangent.x) * side_sign
		var variation := sin(float(seed_value + i * 13) * 1.73) * 3.2
		var house_position := road_point + side * (offset + variation)
		var yaw := atan2(side.x, side.z)
		var width := 8.0 + float((seed_value + i * 3) % 4)
		var depth := 9.0 + float((seed_value + i * 5) % 5)
		var height := 3.3 + float((seed_value + i * 7) % 3) * 0.55
		var color_index := (seed_value + i * 2) % house_materials.size()
		_add_house(house_position, yaw, width, depth, height, house_materials[color_index], seed_value + i)

func _add_house(pos: Vector3, yaw: float, width: float, depth: float, height: float, wall_material: Material, seed_value: int) -> void:
	var plot := Node3D.new()
	plot.position = pos
	plot.rotation.y = yaw
	add_child(plot)

	var house := StaticBody3D.new()
	house.name = "VillageHouse"
	plot.add_child(house)
	_add_local_box(house, Vector3(0, height * 0.5, 0), Vector3(width, height, depth), wall_material)
	var collision := CollisionShape3D.new()
	var collision_shape := BoxShape3D.new()
	collision_shape.size = Vector3(width, height, depth)
	collision.shape = collision_shape
	collision.position.y = height * 0.5
	house.add_child(collision)

	# Две наклонные плоскости крыши вместо плоской коробки.
	_add_local_box(plot, Vector3(-width * 0.245, height + 0.48, 0), Vector3(width * 0.58, 0.20, depth + 0.8), roof_material, -0.48)
	_add_local_box(plot, Vector3(width * 0.245, height + 0.48, 0), Vector3(width * 0.58, 0.20, depth + 0.8), roof_material, 0.48)

	# Окна и вход со стороны улицы.
	for x_offset in [-width * 0.27, width * 0.27]:
		_add_local_box(plot, Vector3(x_offset, height * 0.58, -depth * 0.505), Vector3(1.35, 1.05, 0.08), window_material)
	_add_local_box(plot, Vector3(0, 1.05, -depth * 0.51), Vector3(0.95, 2.1, 0.12), fence_material)

	# Невысокий ограждённый двор с проёмом для ворот.
	var plot_width := width + 9.0
	var plot_depth := depth + 12.0
	var front_z := -plot_depth * 0.5
	var back_z := plot_depth * 0.5
	var left_x := -plot_width * 0.5
	var right_x := plot_width * 0.5
	_add_fence(plot, Vector3(left_x, 0, front_z), Vector3(left_x, 0, back_z))
	_add_fence(plot, Vector3(right_x, 0, front_z), Vector3(right_x, 0, back_z))
	_add_fence(plot, Vector3(left_x, 0, back_z), Vector3(right_x, 0, back_z))
	_add_fence(plot, Vector3(left_x, 0, front_z), Vector3(-1.4, 0, front_z))
	_add_fence(plot, Vector3(1.4, 0, front_z), Vector3(right_x, 0, front_z))
	_add_local_box(plot, Vector3(0, 0.72, front_z), Vector3(2.5, 1.35, 0.16), fence_material)

	# Случайные, но детерминированные детали двора.
	if seed_value % 3 == 0:
		_add_tree(plot, Vector3(plot_width * 0.27, 0, plot_depth * 0.22), 0.85)
	if seed_value % 4 == 0:
		_add_local_box(plot, Vector3(-plot_width * 0.25, 0.35, plot_depth * 0.2), Vector3(2.2, 0.7, 1.6), concrete_material)

func _add_local_box(parent: Node3D, pos: Vector3, size: Vector3, material: Material, rotation_z: float = 0.0) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.material_override = material
	mesh_instance.position = pos
	mesh_instance.rotation.z = rotation_z
	parent.add_child(mesh_instance)

func _add_fence(parent: Node3D, a: Vector3, b: Vector3) -> void:
	var midpoint := (a + b) * 0.5
	var length := a.distance_to(b)
	var angle := atan2(b.x - a.x, b.z - a.z)
	_add_local_box(parent, midpoint + Vector3(0, 0.55, 0), Vector3(0.13, 1.1, length), fence_material, 0.0)
	var fence_piece := parent.get_child(parent.get_child_count() - 1) as MeshInstance3D
	fence_piece.rotation.y = angle

func _add_tree(parent: Node3D, pos: Vector3, scale_value: float = 1.0) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.13 * scale_value
	trunk_mesh.bottom_radius = 0.2 * scale_value
	trunk_mesh.height = 2.2 * scale_value
	trunk.mesh = trunk_mesh
	trunk.material_override = trunk_material
	trunk.position = pos + Vector3(0, 1.1 * scale_value, 0)
	parent.add_child(trunk)

	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.15 * scale_value
	crown_mesh.height = 2.2 * scale_value
	crown.mesh = crown_mesh
	crown.material_override = leaf_material
	crown.position = pos + Vector3(0, 2.45 * scale_value, 0)
	parent.add_child(crown)

func _build_village_details() -> void:
	# Небольшие деревья, столбы и уличные фонари вдоль дорог.
	for i in range(18):
		var x := -190.0 + float(i) * 21.0
		var z := 70.0 + sin(float(i) * 0.8) * 13.0
		_add_tree(self, Vector3(x, 0, z), 0.9 + float(i % 3) * 0.12)
	for i in range(12):
		var x := -175.0 + float(i) * 31.0
		_add_utility_pole(Vector3(x, 0, -42.0 + sin(float(i) * 0.6) * 5.0))
	_add_street_name(Vector3(-188, 0.08, 55), "КАРАБУДАХКЕНТ", 0.0)

func _add_utility_pole(pos: Vector3) -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.07
	pole_mesh.bottom_radius = 0.11
	pole_mesh.height = 7.5
	pole.mesh = pole_mesh
	pole.material_override = pole_material
	pole.position = pos + Vector3(0, 3.75, 0)
	add_child(pole)
	var crossbar := MeshInstance3D.new()
	var crossbar_mesh := BoxMesh.new()
	crossbar_mesh.size = Vector3(1.5, 0.12, 0.12)
	crossbar.mesh = crossbar_mesh
	crossbar.material_override = pole_material
	crossbar.position = pos + Vector3(0, 7.1, 0)
	add_child(crossbar)

func _add_street_name(pos: Vector3, street_name: String, yaw: float) -> void:
	var sign_body := StaticBody3D.new()
	sign_body.position = pos
	sign_body.rotation.y = yaw
	add_child(sign_body)
	var sign_post := MeshInstance3D.new()
	var post_mesh := BoxMesh.new()
	post_mesh.size = Vector3(0.10, 2.1, 0.10)
	sign_post.mesh = post_mesh
	sign_post.material_override = pole_material
	sign_post.position.y = 1.05
	sign_body.add_child(sign_post)
	var sign_board := MeshInstance3D.new()
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(2.6, 0.65, 0.12)
	sign_board.mesh = board_mesh
	sign_board.material_override = concrete_material
	sign_board.position = Vector3(0, 2.15, 0)
	sign_body.add_child(sign_board)
	var label := Label3D.new()
	label.text = street_name
	label.font_size = 30
	label.pixel_size = 0.003
	label.position = Vector3(0, 2.15, -0.075)
	label.modulate = Color(0.12, 0.14, 0.13)
	sign_body.add_child(label)
