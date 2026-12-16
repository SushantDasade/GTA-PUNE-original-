extends Node3D

const JoystickScript = preload("res://scripts/virtual_joystick.gd")
const TapriScene = preload("res://Assets/FC_Road/FC_Road_Tapri.glb")

var player: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var joystick: Control
var mode_button: Button
var status_label: Label
var fly_up := false
var fly_down := false
var fly_mode := false
var joystick_vector := Vector2.ZERO
var touch_look_active := false
var mouse_look_active := false
var look_sensitivity := 0.0032
var walk_speed := 4.5
var fly_speed := 8.0

func _ready() -> void:
	_build_world()
	_add_tapri()
	_build_player()
	_build_ui()
	print("GTA Pune FC Road v1.6 loaded. Graphics upgrade active; Walk/Fly controls ready.")

func _build_world() -> void:
	var builder_script = preload("res://scripts/campus_builder.gd")
	var campus := Node3D.new()
	campus.name = "CampusEnvironment"
	campus.set_script(builder_script)
	add_child(campus)
	campus.call("build")

func _add_tapri() -> void:
	var tapri := TapriScene.instantiate() as Node3D
	tapri.name = "FC_Road_Tapri"
	# Double the original kiosk dimensions while keeping its sidewalk placement.
	tapri.scale = Vector3(2.0, 2.0, 2.0)
	# FC Road south sidewalk. The model's +Z customer-facing side points toward the player.
	tapri.position = Vector3(12.0, 0.08, 139.2)
	add_child(tapri)
	_add_tapri_collision(tapri)

func _add_tapri_collision(tapri: Node3D) -> void:
	# One inexpensive box collider around the imported kiosk's visible meshes.
	var mesh_bounds: Array[AABB] = []
	_collect_tapri_mesh_bounds(tapri, tapri, mesh_bounds)
	if mesh_bounds.is_empty():
		push_warning("Tapri collision was not created: no MeshInstance3D nodes found.")
		return
	var combined_bounds: AABB = mesh_bounds[0]
	for index in range(1, mesh_bounds.size()):
		combined_bounds = combined_bounds.merge(mesh_bounds[index])
	var body := StaticBody3D.new()
	body.name = "TapriCollisionBody"
	var collision := CollisionShape3D.new()
	collision.name = "TapriCollisionShape"
	var shape := BoxShape3D.new()
	shape.size = combined_bounds.size
	collision.shape = shape
	collision.position = combined_bounds.position + combined_bounds.size * 0.5
	body.add_child(collision)
	tapri.add_child(body)

func _collect_tapri_mesh_bounds(node: Node, tapri: Node3D, results: Array[AABB]) -> void:
	for child in node.get_children():
		if child is MeshInstance3D:
			var mesh_instance := child as MeshInstance3D
			var relative_transform: Transform3D = tapri.global_transform.affine_inverse() * mesh_instance.global_transform
			results.append(mesh_instance.get_aabb() * relative_transform)
		_collect_tapri_mesh_bounds(child, tapri, results)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "ExplorerBody"
	# Spawn beside the FC Road tapri for the first combined-asset test.
	player.position = Vector3(12, 0.0, 145.0)
	player.floor_snap_length = 0.25
	var capsule := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.85
	capsule.shape = shape
	capsule.position.y = 0.92
	player.add_child(capsule)
	add_child(player)
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.55, 0)
	player.add_child(camera_pivot)
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 76.0
	camera.near = 0.08
	camera.far = 260.0
	camera_pivot.add_child(camera)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "TouchHUD"
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(root)

	status_label = Label.new()
	status_label.position = Vector2(22, 18)
	status_label.add_theme_font_size_override("font_size", 20)
	status_label.add_theme_color_override("font_color", Color(1, 1, 1))
	status_label.text = "FC ROAD TAPRI TEST | WALK MODE"
	root.add_child(status_label)

	mode_button = Button.new()
	mode_button.text = "MODE: WALK"
	mode_button.position = Vector2(-190, 18)
	mode_button.size = Vector2(168, 48)
	mode_button.anchor_left = 1.0
	mode_button.anchor_right = 1.0
	mode_button.add_theme_font_size_override("font_size", 18)
	mode_button.pressed.connect(_toggle_mode)
	root.add_child(mode_button)

	joystick = JoystickScript.new()
	joystick.name = "VirtualJoystick"
	joystick.position = Vector2(28, -205)
	joystick.size = Vector2(176, 176)
	joystick.anchor_top = 1.0
	joystick.anchor_bottom = 1.0
	joystick.connect("vector_changed", Callable(self, "_on_joystick_vector_changed"))
	root.add_child(joystick)

	var look_hint := Label.new()
	look_hint.text = "DRAG RIGHT SIDE TO LOOK"
	look_hint.anchor_left = 1.0
	look_hint.anchor_right = 1.0
	look_hint.position = Vector2(-265, -48)
	look_hint.size = Vector2(245, 30)
	look_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	look_hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.8))
	look_hint.add_theme_font_size_override("font_size", 14)
	root.add_child(look_hint)

	var up_button := Button.new()
	up_button.text = "UP"
	up_button.anchor_left = 1.0
	up_button.anchor_right = 1.0
	up_button.position = Vector2(-130, -150)
	up_button.size = Vector2(82, 48)
	up_button.anchor_top = 1.0
	up_button.anchor_bottom = 1.0
	up_button.button_down.connect(func() -> void: fly_up = true)
	up_button.button_up.connect(func() -> void: fly_up = false)
	root.add_child(up_button)

	var down_button := Button.new()
	down_button.text = "DOWN"
	down_button.anchor_left = 1.0
	down_button.anchor_right = 1.0
	down_button.position = Vector2(-130, -94)
	down_button.size = Vector2(82, 48)
	down_button.anchor_top = 1.0
	down_button.anchor_bottom = 1.0
	down_button.button_down.connect(func() -> void: fly_down = true)
	down_button.button_up.connect(func() -> void: fly_down = false)
	root.add_child(down_button)

func _on_joystick_vector_changed(value: Vector2) -> void:
	joystick_vector = value

func _physics_process(delta: float) -> void:
	if player == null:
		return
	var input_vector := joystick_vector
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		input_vector.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		input_vector.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		input_vector.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		input_vector.x += 1.0
	input_vector = input_vector.limit_length(1.0)
	var forward := -camera_pivot.global_basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right := camera_pivot.global_basis.x
	right.y = 0.0
	right = right.normalized()
	var move_direction := (right * input_vector.x) + (forward * -input_vector.y)
	move_direction = move_direction.limit_length(1.0)

	if fly_mode:
		var vertical := 0.0
		if fly_up or Input.is_key_pressed(KEY_E):
			vertical += 1.0
		if fly_down or Input.is_key_pressed(KEY_Q):
			vertical -= 1.0
		player.velocity = move_direction * fly_speed + Vector3.UP * vertical * fly_speed
	else:
		player.velocity.x = move_direction.x * walk_speed
		player.velocity.z = move_direction.z * walk_speed
		if not player.is_on_floor():
			player.velocity.y -= 9.8 * delta
		else:
			player.velocity.y = -0.25
	player.move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		mouse_look_active = event.pressed
		if mouse_look_active:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and (mouse_look_active or Input.mouse_mode == Input.MOUSE_MODE_CAPTURED):
		_rotate_camera(event.relative)
	elif event is InputEventScreenTouch:
		if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.43:
			touch_look_active = true
		elif not event.pressed:
			touch_look_active = false
	elif event is InputEventScreenDrag and touch_look_active:
		_rotate_camera(event.relative)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F:
			_toggle_mode()
		elif event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _rotate_camera(relative: Vector2) -> void:
	player.rotate_y(-relative.x * look_sensitivity)
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x - relative.y * look_sensitivity, deg_to_rad(-82), deg_to_rad(82))

func _toggle_mode() -> void:
	fly_mode = not fly_mode
	if fly_mode:
		mode_button.text = "MODE: FLY"
		status_label.text = "FERGUSSON COLLEGE | FREE-FLY MODE"
		player.velocity = Vector3.ZERO
	else:
		mode_button.text = "MODE: WALK"
		status_label.text = "FERGUSSON COLLEGE | WALK MODE"
		fly_up = false
		fly_down = false

func _mat(color: Color, roughness: float = 0.85) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _add_static_box(node_name: String, position: Vector3, dimensions: Vector3, material: Material) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = position
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	return body

func _add_static_cylinder(node_name: String, position: Vector3, radius: float, height: float, material: Material) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = position
	var mesh_instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 32
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _add_roof_panel(node_name: String, position: Vector3, dimensions: Vector3, slope: float, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	mesh_instance.position = position
	mesh_instance.rotation.z = slope
	add_child(mesh_instance)

func _add_window(position: Vector3, glass: Material, trim: Material, width: float, height: float) -> void:
	var frame := MeshInstance3D.new()
	var frame_mesh := BoxMesh.new()
	frame_mesh.size = Vector3(width + 0.28, height + 0.25, 0.16)
	frame.mesh = frame_mesh
	frame.material_override = trim
	frame.position = position
	add_child(frame)
	var pane := MeshInstance3D.new()
	var pane_mesh := BoxMesh.new()
	pane_mesh.size = Vector3(width, height, 0.08)
	pane.mesh = pane_mesh
	pane.material_override = glass
	pane.position = position + Vector3(0, 0, -0.11)
	add_child(pane)
	var sill := MeshInstance3D.new()
	var sill_mesh := BoxMesh.new()
	sill_mesh.size = Vector3(width + 0.45, 0.18, 0.35)
	sill.mesh = sill_mesh
	sill.material_override = trim
	sill.position = position + Vector3(0, -height * 0.53, -0.16)
	add_child(sill)

func _add_pillar(position: Vector3, material: Material, radius: float, height: float) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.82
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 10
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	mesh_instance.position = position + Vector3(0, height * 0.5, 0)
	add_child(mesh_instance)

func _add_tree(position: Vector3, trunk_material: Material, leaf_material: Material) -> void:
	var trunk := StaticBody3D.new()
	trunk.name = "TreeTrunk"
	trunk.position = position + Vector3(0, 2.0, 0)
	var trunk_mesh := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.32
	cylinder.bottom_radius = 0.42
	cylinder.height = 4.0
	trunk_mesh.mesh = cylinder
	trunk_mesh.material_override = trunk_material
	trunk.add_child(trunk_mesh)
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.42
	shape.height = 4.0
	collision.shape = shape
	trunk.add_child(collision)
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 3.0
	sphere.height = 5.8
	crown.mesh = sphere
	crown.material_override = leaf_material
	crown.position = position + Vector3(0, 5.3, 0)
	add_child(crown)

func _add_sign(text_value: String, position: Vector3, font_size: float) -> void:
	var label := Label3D.new()
	label.text = text_value
	label.position = position
	label.font_size = int(font_size * 32.0)
	label.pixel_size = 0.006
	label.modulate = Color(0.96, 0.91, 0.75)
	label.outline_size = 6
	label.outline_modulate = Color(0.10, 0.12, 0.11)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(label)
