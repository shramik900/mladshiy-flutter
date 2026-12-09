extends CharacterBody3D
## Physics-driven Lumi controller: gravity, collisions, turning and navigation.
signal movement_changed(is_moving: bool, status: String)
@export var walk_speed: float = 3.2
@export var acceleration: float = 14.0
@export var turn_speed: float = 9.0
@export var character_scene: PackedScene
var navigation_agent: NavigationAgent3D
var _touch_direction = Vector2.ZERO
var _destination_active = false
var _animation_player: AnimationPlayer
var _walk_animation = ""
var _idle_animation = ""
var _was_moving = false
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	var capsule = CollisionShape3D.new()
	var shape = CapsuleShape3D.new()
	shape.radius = 0.36
	shape.height = 1.55
	capsule.shape = shape
	capsule.position.y = 0.82
	add_child(capsule)
	navigation_agent = NavigationAgent3D.new()
	navigation_agent.name = "NavigationAgent3D"
	navigation_agent.path_desired_distance = 0.35
	navigation_agent.target_desired_distance = 0.45
	navigation_agent.radius = 0.4
	navigation_agent.avoidance_enabled = true
	navigation_agent.max_speed = walk_speed
	navigation_agent.velocity_computed.connect(_on_velocity_computed)
	add_child(navigation_agent)
	if character_scene != null:
		var model = character_scene.instantiate() as Node3D
		model.name = "LumiRig"
		model.position.y = -0.78
		model.scale = Vector3.ONE * 0.9
		add_child(model)
		_find_animations(model)
	var camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position = Vector3(0, 2.2, 0)
	add_child(camera_pivot)
	var camera = Camera3D.new()
	camera.position = Vector3(0, 4.2, 7.8)
	camera.rotation_degrees = Vector3(-22, 0, 0)
	camera.current = true
	camera_pivot.add_child(camera)

func _find_animations(root: Node) -> void:
	_animation_player = _find_animation_player(root)
	if _animation_player == null:
		return
	for animation_name in _animation_player.get_animation_list():
		var key = String(animation_name).to_lower()
		if _walk_animation.is_empty() and (key.contains("walk") or key.contains("run")):
			_walk_animation = String(animation_name)
		if _idle_animation.is_empty() and (key.contains("idle") or key.contains("stand")):
			_idle_animation = String(animation_name)
	if not _idle_animation.is_empty():
		_animation_player.play(_idle_animation)

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found = _find_animation_player(child)
		if found != null:
			return found
	return null

func set_touch_direction(direction: Vector2) -> void:
	_touch_direction = direction.normalized()
	if _touch_direction != Vector2.ZERO:
		_destination_active = false

func walk_to(destination: Vector3) -> void:
	_destination_active = true
	navigation_agent.set_target_position(destination)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		velocity.y = 0.0
	var desired = Vector3.ZERO
	if _touch_direction != Vector2.ZERO:
		desired = Vector3(_touch_direction.x, 0, _touch_direction.y).normalized() * walk_speed
	elif Input.is_action_pressed("move_forward"):
		desired = Vector3.FORWARD * walk_speed
	elif Input.is_action_pressed("move_back"):
		desired = Vector3.BACK * walk_speed
	elif Input.is_action_pressed("move_left"):
		desired = Vector3.LEFT * walk_speed
	elif Input.is_action_pressed("move_right"):
		desired = Vector3.RIGHT * walk_speed
	elif _destination_active:
		if navigation_agent.is_navigation_finished():
			_destination_active = false
		else:
			var next_point = navigation_agent.get_next_path_position()
			var direction = next_point - global_position
			direction.y = 0
			if direction.length() > 0.12:
				desired = direction.normalized() * walk_speed
	if navigation_agent.avoidance_enabled:
		# Submit a velocity every physics frame, including zero while idle,
		# so the avoidance server never keeps an outdated movement request.
		navigation_agent.set_velocity(desired)
	else:
		_apply_motion(desired, delta)

func _on_velocity_computed(safe_velocity: Vector3) -> void:
	_apply_motion(safe_velocity, get_physics_process_delta_time())

func _apply_motion(desired: Vector3, delta: float) -> void:
	velocity.x = move_toward(velocity.x, desired.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, desired.z, acceleration * delta)
	move_and_slide()
	var horizontal = Vector3(velocity.x, 0, velocity.z)
	var moving = horizontal.length() > 0.15
	if moving:
		var target_yaw = atan2(-horizontal.x, -horizontal.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, turn_speed * delta)
	_set_animation(moving)
	if moving != _was_moving:
		_was_moving = moving
		movement_changed.emit(moving, "Луми идёт" if moving else "Луми остановился")

func _set_animation(moving: bool) -> void:
	if _animation_player == null:
		return
	var desired_animation = _walk_animation if moving else _idle_animation
	if not desired_animation.is_empty() and _animation_player.current_animation != desired_animation:
		_animation_player.play(desired_animation, 0.18)
