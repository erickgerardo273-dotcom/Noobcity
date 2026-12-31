extends Node3D

const CITY_BLOCKS := 7
const BLOCK_SIZE := 24.0
var player: CharacterBody3D
var car: CharacterBody3D
var camera_pivot: Node3D
var in_car := false
var move_input := Vector2.ZERO
var ui_layer: CanvasLayer
var status_label: Label

func _ready() -> void:
	_build_world()
	_build_player()
	_build_car()
	_build_ui()
	_update_camera()

func _build_world() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.2
	add_child(sun)
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.65, 0.72, 0.82)
	environment.ambient_light_energy = 0.7
	env.environment = environment
	add_child(env)
	_box("Ground", Vector3(0, -0.6, 0), Vector3(230, 1, 230), Color(0.24, 0.48, 0.28))
	for i in range(-CITY_BLOCKS, CITY_BLOCKS + 1):
		_box("RoadX", Vector3(0, -0.04, i * BLOCK_SIZE), Vector3(230, 0.12, 8), Color(0.12, 0.13, 0.15))
		_box("RoadZ", Vector3(i * BLOCK_SIZE, -0.03, 0), Vector3(8, 0.12, 230), Color(0.12, 0.13, 0.15))
		for j in range(-CITY_BLOCKS, CITY_BLOCKS):
			if abs(i) < 2 and abs(j) < 2:
				continue
			var x := i * BLOCK_SIZE + 13
			var z := j * BLOCK_SIZE + 13
			var h := randf_range(7, 30)
			var w := randf_range(8, 15)
			_box("Building", Vector3(x, h / 2.0, z), Vector3(w, h, w), Color.from_hsv(randf(), 0.25, randf_range(0.55, 0.85)))
			_box("Roof", Vector3(x, h + 0.25, z), Vector3(w + 0.5, 0.5, w + 0.5), Color(0.22, 0.23, 0.27))
	for n in range(22):
		var npc := Node3D.new()
		npc.position = Vector3(randf_range(-95,95), 0, randf_range(-95,95))
		add_child(npc)
		_make_noob(npc)

func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.name = label
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material_override = mat
	mesh.position = pos
	add_child(mesh)
	return mesh

func _make_noob(parent: Node3D) -> void:
	_part(parent, Vector3(0, 1.45, 0), Vector3(0.8, 0.8, 0.8), Color(1, 0.82, 0.12))
	_part(parent, Vector3(0, 0.65, 0), Vector3(0.85, 1.1, 0.45), Color(0.15, 0.38, 0.9))
	_part(parent, Vector3(-0.25, -0.15, 0), Vector3(0.3, 0.65, 0.35), Color(0.12,0.2,0.65))
	_part(parent, Vector3(0.25, -0.15, 0), Vector3(0.3, 0.65, 0.35), Color(0.12,0.2,0.65))

func _part(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> void:
	var m := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	m.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	m.material_override = mat
	m.position = pos
	parent.add_child(m)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.position = Vector3(0, 1, 0)
	add_child(player)
	var visual := Node3D.new()
	player.add_child(visual)
	_make_noob(visual)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = 2.0
	capsule.radius = 0.42
	collision.shape = capsule
	player.add_child(collision)
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 2.0, 0)
	player.add_child(camera_pivot)

func _build_car() -> void:
	car = CharacterBody3D.new()
	car.position = Vector3(5, 0.7, 5)
	add_child(car)
	var body := _part(car, Vector3(0, 0.55, 0), Vector3(2.2, 0.7, 4.5), Color(0.82, 0.08, 0.06))
	_part(car, Vector3(0, 1.12, -0.15), Vector3(1.65, 0.65, 2.1), Color(0.12,0.18,0.22))
	for x in [-1.0, 1.0]:
		for z in [-1.45, 1.45]:
			_part(car, Vector3(x, 0.25, z), Vector3(0.42, 0.5, 0.7), Color(0.04,0.04,0.04))
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.2, 1.5, 4.5)
	collision.shape = shape
	car.add_child(collision)
	car.visible = false

func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	var panel := Control.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(panel)
	var joystick := Control.new()
	joystick.position = Vector2(40, 500)
	joystick.size = Vector2(190, 170)
	panel.add_child(joystick)
	var pad := ColorRect.new()
	pad.color = Color(0.05,0.05,0.08,0.35)
	pad.size = Vector2(170, 150)
	joystick.add_child(pad)
	var title := Label.new()
	title.text = "NOOBCITY"
	title.position = Vector2(35, 22)
	title.add_theme_font_size_override("font_size", 30)
	panel.add_child(title)
	status_label = Label.new()
	status_label.text = "A pie | Explora la ciudad"
	status_label.position = Vector2(35, 65)
	panel.add_child(status_label)
	_add_button(panel, "NOOB", Vector2(-190, 35), func(): _respawn())
	_add_button(panel, "ENTRAR / SALIR", Vector2(-240, 105), func(): _toggle_car())
	_add_button(panel, "ACCIÓN", Vector2(-190, 175), func(): status_label.text = "¡Acción arcade!")
	var touch := TouchScreenButton.new()
	touch.position = Vector2(125, 585)
	touch.shape = CircleShape2D.new()
	touch.shape.radius = 65
	ui_layer.add_child(touch)
	touch.pressed.connect(func(): move_input = Vector2(0, -1))
	touch.released.connect(func(): move_input = Vector2.ZERO)

func _add_button(parent: Control, label: String, offset: Vector2, action: Callable) -> void:
	var b := Button.new()
	b.text = label
	b.size = Vector2(155, 55)
	b.anchor_left = 1
	b.anchor_right = 1
	b.offset_left = offset.x
	b.offset_right = offset.x + 155
	b.offset_top = offset.y
	b.offset_bottom = offset.y + 55
	b.pressed.connect(action)
	parent.add_child(b)

func _toggle_car() -> void:
	in_car = not in_car
	if in_car:
		player.visible = false
		car.visible = true
		car.global_position = player.global_position + Vector3(2,0,0)
		status_label.text = "Conduciendo Corvette (prototipo)"
	else:
		player.visible = true
		car.visible = false
		player.global_position = car.global_position + Vector3(2,0,0)
		status_label.text = "A pie | Explora la ciudad"
	_update_camera()

func _respawn() -> void:
	in_car = false
	player.visible = true
	car.visible = false
	player.global_position = Vector3.ZERO
	player.velocity = Vector3.ZERO
	status_label.text = "¡Noob reaparecido!"
	_update_camera()

func _update_camera() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		camera = Camera3D.new()
		add_child(camera)
	camera.position = Vector3(0, 9, 13)
	camera.look_at(Vector3.ZERO)
	camera.current = true

func _physics_process(delta: float) -> void:
	if in_car:
		var forward := Vector3.FORWARD.rotated(Vector3.UP, car.rotation.y)
		car.velocity = forward * move_input.y * 24.0
		car.rotate_y(-move_input.x * delta * 1.8)
		car.move_and_slide()
	else:
		var direction := Vector3(move_input.x, 0, move_input.y)
		player.velocity.x = direction.x * 7.0
		player.velocity.z = direction.z * 7.0
		player.move_and_slide()
