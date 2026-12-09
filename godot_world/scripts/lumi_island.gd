extends Node3D
## Runtime-generated island with physical ground, trees, animal friends and tactile 3D stations.
const PLAYER_SCRIPT = preload("res://godot_world/scripts/lumi_player.gd")
const CHARACTER_SCENE = preload("res://assets/models/character-male-a.glb")
const TREE_SCENE = preload("res://assets/models/tree-large.glb")
const BRIDGE_SCENE = preload("res://assets/models/bridge-draw.glb")
const TOWER_SCENE = preload("res://assets/models/tower-base.glb")
const ANIMAL_SCENES = [
	preload("res://assets/animals/quaternius/alpaca.glb"),
	preload("res://assets/animals/quaternius/cow.glb"),
	preload("res://assets/animals/quaternius/deer.glb"),
	preload("res://assets/animals/quaternius/fox.glb"),
	preload("res://assets/animals/quaternius/husky.glb")
]
const ANIMAL_NAMES = ["Альпака", "Корова", "Олень", "Лисёнок", "Хаски"]
@export var tree_count: int = 12
var _navigation_region: NavigationRegion3D
var _player: CharacterBody3D
var _status_label: Label
var _world_time: float = 0.0

func _ready() -> void:
	_build_environment()
	_build_navigation()
	_build_island()
	_build_trees()
	_build_animal_friends()
	_build_learning_stations()
	_build_player()
	_build_hud()
	_bake_navigation.call_deferred()

func _process(delta: float) -> void:
	_world_time += delta
	for block in get_tree().get_nodes_in_group("sparkle_blocks"):
		if is_instance_valid(block):
			block.rotate_y(delta * 0.75)
			block.position.y = block.get_meta("base_y", block.position.y) + sin(_world_time * 2.0 + block.get_instance_id() % 7) * 0.08

func _build_environment() -> void:
	var world_environment = WorldEnvironment.new()
	var environment = Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.78, 0.88, 0.96)
	environment.ambient_light_energy = 0.8
	world_environment.environment = environment
	add_child(world_environment)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _terrain_height(x: float, z: float) -> float:
	return 0.42 * sin(x * 0.24) * cos(z * 0.19) + 0.16 * sin(z * 0.47)

func _build_navigation() -> void:
	_navigation_region = NavigationRegion3D.new()
	_navigation_region.name = "IslandNavigation"
	var nav_mesh = NavigationMesh.new()
	nav_mesh.agent_radius = 0.5
	nav_mesh.agent_height = 1.5
	nav_mesh.agent_max_climb = 0.5
	nav_mesh.cell_size = 0.25
	nav_mesh.cell_height = 0.25
	nav_mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nav_mesh.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	_navigation_region.navigation_mesh = nav_mesh
	add_child(_navigation_region)

func _build_island() -> void:
	var vertices = PackedVector3Array()
	var indices = PackedInt32Array()
	var colors = PackedColorArray()
	const GRID = 48
	const EXTENT = 15.0
	for row in range(GRID + 1):
		for column in range(GRID + 1):
			var x = (float(column) / GRID * 2.0 - 1.0) * EXTENT
			var z = (float(row) / GRID * 2.0 - 1.0) * EXTENT
			var distance = Vector2(x, z).length()
			var edge_fade = clampf((13.0 - distance) / 2.2, 0.0, 1.0)
			var y = _terrain_height(x, z) * edge_fade - (1.0 - edge_fade) * 1.4
			vertices.append(Vector3(x, y, z))
			colors.append(Color(0.42, 0.72, 0.40).lerp(Color(0.26, 0.54, 0.34), clampf(y, 0.0, 0.7)))
	for row in range(GRID):
		for column in range(GRID):
			var a = row * (GRID + 1) + column
			var b = a + 1
			var c = a + GRID + 1
			var d = c + 1
			indices.append_array(PackedInt32Array([a, c, b, b, c, d]))
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	arrays[Mesh.ARRAY_COLOR] = colors
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var material = StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 0.94
	mesh.surface_set_material(0, material)
	var terrain = MeshInstance3D.new()
	terrain.name = "WalkableIsland"
	terrain.mesh = mesh
	_navigation_region.add_child(terrain)
	var ground_body = StaticBody3D.new()
	ground_body.name = "TerrainCollision"
	var ground_shape = CollisionShape3D.new()
	var concave = ConcavePolygonShape3D.new()
	concave.set_faces(mesh.get_faces())
	ground_shape.shape = concave
	ground_body.add_child(ground_shape)
	_navigation_region.add_child(ground_body)
	var water = MeshInstance3D.new()
	water.name = "Ocean"
	var water_mesh = CylinderMesh.new()
	water_mesh.top_radius = 18.0
	water_mesh.bottom_radius = 18.0
	water_mesh.height = 0.35
	water.mesh = water_mesh
	var water_material = StandardMaterial3D.new()
	water_material.albedo_color = Color(0.24, 0.72, 0.83, 0.88)
	water_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water_material.roughness = 0.25
	water.material_override = water_material
	water.position.y = -1.55
	add_child(water)

func _build_trees() -> void:
	var positions = [
		Vector3(-8, 0, -5), Vector3(-6, 0, 6), Vector3(-2, 0, -9),
		Vector3(3, 0, -8), Vector3(8, 0, -5), Vector3(9, 0, 3),
		Vector3(6, 0, 8), Vector3(-8, 0, 1), Vector3(1, 0, 9),
		Vector3(10, 0, 0), Vector3(-4, 0, 9), Vector3(5, 0, -2)
	]
	for index in range(mini(tree_count, positions.size())):
		var tree = StaticBody3D.new()
		tree.name = "TreeObstacle_%02d" % index
		tree.position = positions[index]
		tree.position.y = _terrain_height(tree.position.x, tree.position.z)
		var collision = CollisionShape3D.new()
		var cylinder = CylinderShape3D.new()
		cylinder.radius = 0.62
		cylinder.height = 2.4
		collision.shape = cylinder
		collision.position.y = 1.0
		tree.add_child(collision)
		var visual = TREE_SCENE.instantiate() as Node3D
		visual.name = "TreeVisual"
		visual.scale = Vector3.ONE * 1.15
		tree.add_child(visual)
		_navigation_region.add_child(tree)

func _build_animal_friends() -> void:
	var positions = [
		Vector3(-10.0, 0.0, -1.0), Vector3(-8.5, 0.0, 8.0),
		Vector3(10.0, 0.0, 7.0), Vector3(7.5, 0.0, -9.0),
		Vector3(-1.0, 0.0, 11.0)
	]
	for index in range(ANIMAL_SCENES.size()):
		var friend = Node3D.new()
		friend.name = "AnimalFriend_%s" % ANIMAL_NAMES[index]
		friend.position = positions[index]
		friend.position.y = _terrain_height(friend.position.x, friend.position.z)
		var model = ANIMAL_SCENES[index].instantiate() as Node3D
		model.name = "3DAnimalModel"
		model.scale = Vector3.ONE * 0.8
		friend.add_child(model)
		var trigger = Area3D.new()
		trigger.name = "MeetAnimalTrigger"
		var trigger_shape = CollisionShape3D.new()
		var sphere = SphereShape3D.new()
		sphere.radius = 1.7
		trigger_shape.shape = sphere
		trigger_shape.position.y = 0.7
		trigger.add_child(trigger_shape)
		trigger.set_meta("animal_name", ANIMAL_NAMES[index])
		trigger.body_entered.connect(_on_animal_approached.bind(ANIMAL_NAMES[index]))
		friend.add_child(trigger)
		add_child(friend)

func _on_animal_approached(_body: Node3D, animal_name: String) -> void:
	if is_instance_valid(_status_label):
		_status_label.text = "Привет! Это %s. Подойди и познакомься!" % animal_name

func _build_learning_stations() -> void:
	_create_station("Цветные кубики", Vector3(-4.5, 0.0, -3.0), Color(0.98, 0.66, 0.28), "blocks")
	_create_station("Мир фигур", Vector3(4.5, 0.0, 1.0), Color(0.42, 0.72, 0.96), "shapes")
	_create_station("Мостик приключений", Vector3(0.0, 0.0, -10.0), Color(0.62, 0.78, 0.56), "bridge")
	_create_station("Башня открытий", Vector3(-10.0, 0.0, 4.0), Color(0.76, 0.62, 0.91), "tower")

func _create_station(title: String, world_position: Vector3, accent: Color, kind: String) -> void:
	var station = Node3D.new()
	station.name = "Activity_" + kind
	station.position = world_position
	station.position.y = _terrain_height(world_position.x, world_position.z)
	add_child(station)
	var platform = MeshInstance3D.new()
	var platform_mesh = CylinderMesh.new()
	platform_mesh.top_radius = 1.55
	platform_mesh.bottom_radius = 1.65
	platform_mesh.height = 0.24
	platform.mesh = platform_mesh
	platform.position.y = 0.12
	var platform_material = StandardMaterial3D.new()
	platform_material.albedo_color = accent.darkened(0.12)
	platform_material.roughness = 0.72
	platform.material_override = platform_material
	station.add_child(platform)
	match kind:
		"blocks":
			for index in range(3):
				var block = MeshInstance3D.new()
				var block_mesh = BoxMesh.new()
				block_mesh.size = Vector3(0.72, 0.72, 0.72)
				block.mesh = block_mesh
				block.position = Vector3(-0.75 + index * 0.75, 0.72, 0.0)
				block.rotation_degrees = Vector3(8.0, 18.0 * index, 8.0)
				var block_material = StandardMaterial3D.new()
				block_material.albedo_color = [Color(0.96, 0.36, 0.36), Color(0.35, 0.68, 0.98), Color(0.98, 0.78, 0.30)][index]
				block_material.roughness = 0.34
				block.material_override = block_material
				block.add_to_group("sparkle_blocks")
				block.set_meta("base_y", block.position.y)
				station.add_child(block)
		"shapes":
			var sphere = MeshInstance3D.new()
			sphere.mesh = SphereMesh.new()
			sphere.position = Vector3(-0.75, 0.72, 0.0)
			sphere.scale = Vector3.ONE * 0.55
			var sphere_material = StandardMaterial3D.new()
			sphere_material.albedo_color = Color(0.98, 0.48, 0.58)
			sphere.material_override = sphere_material
			station.add_child(sphere)
			var cube = MeshInstance3D.new()
			cube.mesh = BoxMesh.new()
			cube.position = Vector3(0.0, 0.68, 0.0)
			cube.scale = Vector3.ONE * 0.72
			var cube_material = StandardMaterial3D.new()
			cube_material.albedo_color = Color(0.38, 0.76, 0.56)
			cube.material_override = cube_material
			station.add_child(cube)
			var cylinder = MeshInstance3D.new()
			cylinder.mesh = CylinderMesh.new()
			cylinder.position = Vector3(0.78, 0.68, 0.0)
			cylinder.scale = Vector3.ONE * 0.62
			var cylinder_material = StandardMaterial3D.new()
			cylinder_material.albedo_color = Color(0.98, 0.72, 0.30)
			cylinder.material_override = cylinder_material
			station.add_child(cylinder)
		"bridge":
			var bridge = BRIDGE_SCENE.instantiate() as Node3D
			bridge.scale = Vector3.ONE * 1.15
			bridge.position.y = 0.2
			station.add_child(bridge)
		"tower":
			var tower = TOWER_SCENE.instantiate() as Node3D
			tower.scale = Vector3.ONE * 1.1
			tower.position.y = 0.2
			station.add_child(tower)
	var sign = Label3D.new()
	sign.text = title
	sign.position = Vector3(0.0, 2.2, 0.0)
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.font_size = 48
	sign.outline_size = 8
	sign.modulate = Color(0.16, 0.25, 0.32)
	station.add_child(sign)
	var trigger = Area3D.new()
	trigger.name = "ActivityTrigger"
	var trigger_shape = CollisionShape3D.new()
	var trigger_sphere = SphereShape3D.new()
	trigger_sphere.radius = 2.1
	trigger_shape.shape = trigger_sphere
	trigger_shape.position.y = 0.8
	trigger.add_child(trigger_shape)
	trigger.set_meta("activity_title", title)
	trigger.body_entered.connect(_on_station_approached.bind(title))
	station.add_child(trigger)

func _on_station_approached(_body: Node3D, title: String) -> void:
	if is_instance_valid(_status_label):
		_status_label.text = "Ты у места «%s». Исследуй предметы!" % title

func _bake_navigation() -> void:
	_navigation_region.bake_navigation_mesh()
	await get_tree().physics_frame
	await get_tree().physics_frame
	if is_instance_valid(_player):
		_player.navigation_agent.set_target_position(Vector3(0, 0, 5))

func _build_player() -> void:
	_player = CharacterBody3D.new()
	_player.name = "Lumi"
	_player.set_script(PLAYER_SCRIPT)
	_player.position = Vector3(0, 2, 4.5)
	_player.set("character_scene", CHARACTER_SCENE)
	add_child(_player)

func _build_hud() -> void:
	var canvas = CanvasLayer.new()
	canvas.name = "TouchControls"
	add_child(canvas)
	var panel = PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(300, 58)
	canvas.add_child(panel)
	_status_label = Label.new()
	_status_label.text = "Луми: исследуем остров вместе!"
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.add_theme_font_size_override("font_size", 18)
	panel.add_child(_status_label)
	var controls = HBoxContainer.new()
	controls.position = Vector2(18, 88)
	controls.add_theme_constant_override("separation", 8)
	canvas.add_child(controls)
	var directions = [["←", Vector2.LEFT], ["↑", Vector2.UP], ["↓", Vector2.DOWN], ["→", Vector2.RIGHT]]
	for item in directions:
		var button = Button.new()
		button.text = item[0]
		button.custom_minimum_size = Vector2(58, 58)
		button.button_down.connect(_player.set_touch_direction.bind(item[1]))
		button.button_up.connect(_player.set_touch_direction.bind(Vector2.ZERO))
		controls.add_child(button)
	var go_button = Button.new()
	go_button.text = "К поляне"
	go_button.position = Vector2(18, 164)
	go_button.custom_minimum_size = Vector2(160, 54)
	go_button.pressed.connect(_player.walk_to.bind(Vector3(5, 0, 5)))
	canvas.add_child(go_button)
	_player.movement_changed.connect(func(moving: bool, label: String) -> void:
		if moving:
			_status_label.text = label
	)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		var camera = get_viewport().get_camera_3d()
		if camera == null:
			return
		var origin = camera.project_ray_origin(event.position)
		var direction = camera.project_ray_normal(event.position)
		var query = PhysicsRayQueryParameters3D.create(origin, origin + direction * 100.0)
		query.collide_with_areas = true
		var hit = get_world_3d().direct_space_state.intersect_ray(query)
		if hit.is_empty() or not is_instance_valid(_player):
			return
		var target = hit.get("collider")
		if target is Area3D and target.has_meta("activity_title"):
			_status_label.text = "Открой игру: %s!" % target.get_meta("activity_title")
			return
		if target is Area3D and target.has_meta("animal_name"):
			_status_label.text = "Познакомься: %s!" % target.get_meta("animal_name")
			return
		_player.walk_to(hit.position)
