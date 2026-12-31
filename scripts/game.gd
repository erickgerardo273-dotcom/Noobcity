extends Node3D

const CITY_BLOCKS := 7
const BLOCK_SIZE := 24.0
var player: CharacterBody3D
var car: CharacterBody3D
var camera: Camera3D
var in_car := false
var move_input := Vector2.ZERO
var joystick_touch := -1
var joystick_center := Vector2.ZERO
var status_label: Label
var weapon: Node3D

func _ready() -> void:
	randomize()
	_build_world()
	_build_player()
	_build_car()
	_build_camera()
	_build_ui()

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
		npc.position = Vector3(randf_range(-95, 95), 0, randf_range(-95, 95))
		add_child(npc)
		_make_noob(npc)

func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	instance.material_override = material
	instance.position = pos
	add_child(instance)
	return instance

func _make_noob(parent: Node3D) -> void:
	var model_path := "res://assets/3d/roblox-noob.glb"
	if ResourceLoader.exists(model_path):
		var packed := load(model_path) as PackedScene
		if packed:
			var model := packed.instantiate()
			model.scale = Vector3.ONE * 1.4
			parent.add_child(model)
			return
	_part(parent, Vector3(0, 1.45, 0), Vector3(0.8, 0.8, 0.8), Color(1, 0.82, 0.12))
	_part(parent, Vector3(0, 0.65, 0), Vector3(0.85, 1.1, 0.45), Color(0.15, 0.38, 0.9))
	_part(parent, Vector3(-0.25, -0.15, 0), Vector3(0.3, 0.65, 0.35), Color(0.12, 0.2, 0.65))
	_part(parent, Vector3(0.25, -0.15, 0), Vector3(0.3, 0.65, 0.35), Color(0.12, 0.2, 0.65))

func _part(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	instance.material_override = material
	instance.position = pos
	parent.add_child(instance)
	return instance

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.position = Vector3(0, 1, 0)
	add_child(player)
	var visual := Node3D.new()
	player.add_child(visual)
 	_make_noob(visual)
	var weapon_path := "res://assets/3d/ak-47.glb"
	if ResourceLoader.exists(weapon_path):
		var weapon_scene := load(weapon_path) as PackedScene
		if weapon_scene:
			weapon = weapon_scene.instantiate()
			weapon.scale = Vector3.ONE * 0.35
			weapon.position = Vector3(0.55, 1.15, -0.3)
			visual.add_child(weapon)
			weapon.visible = false
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = 2.0
	capsule.radius = 0.42
	collision.shape = capsule
	player.add_child(collision)

func _build_car() -> void:
	car = CharacterBody3D.new()
	car.position = Vector3(5, 0.7, 5)
	add_child(car)
	var car_path := "res://assets/3d/corvette_stingray.glb"
	if ResourceLoader.exists(car_path):
		var packed := load(car_path) as PackedScene
		if packed:
			var model := packed.instantiate()
			model.scale = Vector3.ONE
			car.add_child(model)
	else:
		_part(car, Vector3(0, 0.55, 0), Vector3(2.2, 0.7, 4.5), Color(0.82, 0.08, 0.06))
	if not ResourceLoader.exists(car_path):
		_part(car, Vector3(0, 1.12, -0.15), Vector3(1.65, 0.65, 2.1), Color(0.12, 0.18, 0.22))
		for x in [-1.0, 1.0]:
			for z in [-1.45, 1.45]:
				_part(car, Vector3(x, 0.25, z), Vector3(0.42, 0.5, 0.7), Color(0.04, 0.04, 0.04))
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.2, 1.5, 4.5)
	collision.shape = shape
	car.add_child(collision)
	car.visible = false

func _build_camera() -> void:
	camera = Camera3D.new()
	add_child(camera)
	camera.current = true
	camera.fov = 72

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := Control.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(panel)
	var title := Label.new()
	title.text = "NOOBCITY"
	title.position = Vector2(24, 18)
	title.add_theme_font_size_override("font_size", 28)
	panel.add_child(title)
	status_label = Label.new()
	status_label.text = "A pie | Explora la ciudad"
	status_label.position = Vector2(26, 58)
	panel.add_child(status_label)
	var hint := Label.new()
	hint.text = "Mantén y arrastra el círculo izquierdo para moverte"
	hint.position = Vector2(24, -42)
	hint.anchor_top = 1
	hint.anchor_bottom = 1
	panel.add_child(hint)
	_add_button(panel, "NOOB", Vector2(-170, 24), func(): _respawn())
	_add_button(panel, "ENTRAR / SALIR", Vector2(-190, 88), func(): _toggle_car())
	_add_button(panel, "ACCIÓN", Vector2(-170, 152), func():
		if weapon:
			weapon.visible = not weapon.visible
		status_label.text = "Objeto equipado" if weapon and weapon.visible else "Acción arcade ficticia"
	)
	var pad := ColorRect.new()
	pad.color = Color(0.05, 0.05, 0.08, 0.38)
	pad.position = Vector2(35, -205)
	pad.size = Vector2(170, 170)
	pad.anchor_top = 1
	pad.anchor_bottom = 1
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(pad)

func _add_button(parent: Control, label: String, offset: Vector2, action: Callable) -> void:
	var button := Button.new()
	button.text = label
	button.size = Vector2(145, 52)
	button.anchor_left = 1
	button.anchor_right = 1
	button.offset_left = offset.x
	button.offset_right = offset.x + 145
	button.offset_top = offset.y
	button.offset_bottom = offset.y + 52
	button.pressed.connect(action)
	parent.add_child(button)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x < get_viewport().get_visible_rect().size.x * 0.48 and event.position.y > get_viewport().get_visible_rect().size.y * 0.55:
			joystick_touch = event.index
			joystick_center = event.position
			move_input = Vector2.ZERO
		elif not event.pressed and event.index == joystick_touch:
			joystick_touch = -1
			move_input = Vector2.ZERO
	elif event is InputEventScreenDrag and event.index == joystick_touch:
		var delta := (event.position - joystick_center) / 65.0
		move_input = Vector2(clamp(delta.x, -1.0, 1.0), clamp(delta.y, -1.0, 1.0))
	elif event is InputEventKey:
		move_input = Vector2.ZERO
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			move_input.x -= 1
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			move_input.x += 1
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			move_input.y -= 1
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			move_input.y += 1

func _toggle_car() -> void:
	in_car = not in_car
	if in_car:
		car.global_position = player.global_position + Vector3(2, 0, 0)
		player.visible = false
		car.visible = true
		status_label.text = "Conduciendo | Corvette"
	else:
		player.global_position = car.global_position + Vector3(2, 0, 0)
		player.visible = true
		car.visible = false
		status_label.text = "A pie | Explora la ciudad"

func _respawn() -> void:
	in_car = false
	player.visible = true
	car.visible = false
	player.global_position = Vector3.ZERO
	player.velocity = Vector3.ZERO
	status_label.text = "¡Noob reaparecido!"

func _physics_process(delta: float) -> void:
	if in_car:
		car.rotate_y(-move_input.x * delta * 1.8)
		var forward := -car.global_transform.basis.z
		car.velocity.x = forward.x * -move_input.y * 22.0
		car.velocity.z = forward.z * -move_input.y * 22.0
		car.move_and_slide()
	else:
		var direction := Vector3(move_input.x, 0, move_input.y)
		player.velocity.x = direction.x * 7.0
		player.velocity.z = direction.z * 7.0
		player.move_and_slide()
	var target := car.global_position if in_car else player.global_position
	var desired := target + Vector3(0, 8, 12)
	camera.global_position = camera.global_position.lerp(desired, min(delta * 5.0, 1.0))
	camera.look_at(target + Vector3(0, 1, 0))
