extends Node3D

const CITY_RADIUS := 5
const BLOCK_SIZE := 18.0
const ROAD_WIDTH := 8.0

var player: CharacterBody3D
var car: CharacterBody3D
var police: CharacterBody3D
var camera: Camera3D
var sun: DirectionalLight3D
var hud: Label
var wanted_label: Label
var clock_label: Label
var joystick_vector := Vector2.ZERO
var in_car := false
var wanted_level := 0
var wanted_timer := 0.0
var game_time := 0.25
var day_speed := 0.012
var npc_nodes: Array[CharacterBody3D] = []
var npc_directions: Array[Vector3] = []
var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.randomize()
    _setup_input()
    _build_world()
    _build_player()
    _build_car()
    _build_npcs()
    _build_hud()
    _build_camera()

func _process(delta: float) -> void:
    game_time = fposmod(game_time + delta * day_speed, 1.0)
    _update_day_night()
    _update_camera(delta)
    _update_hud()
    _update_police(delta)
    _update_npcs(delta)

func _physics_process(delta: float) -> void:
    if Input.is_action_just_pressed("enter_car"):
        _toggle_car()
    if in_car:
        _drive_car(delta)
    else:
        _move_player(delta)

func _setup_input() -> void:
    _add_key_action("move_forward", KEY_W)
    _add_key_action("move_back", KEY_S)
    _add_key_action("move_left", KEY_A)
    _add_key_action("move_right", KEY_D)
    _add_key_action("jump", KEY_SPACE)
    _add_key_action("enter_car", KEY_E)

func _add_key_action(action_name: String, keycode: Key) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
    var event := InputEventKey.new()
    event.physical_keycode = keycode
    InputMap.action_add_event(action_name, event)

func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    return material

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.position = pos
    mesh_instance.material_override = _material(color)
    parent.add_child(mesh_instance)
    return mesh_instance

func _build_world() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    world_env.environment = env
    add_child(world_env)

    sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.shadow_enabled = true
    sun.light_energy = 1.0
    add_child(sun)

    var ground := StaticBody3D.new()
    add_child(ground)
    _box(ground, Vector3(220, 0.3, 220), Vector3(0, -0.25, 0), Color(0.16, 0.38, 0.20))
    var ground_shape := CollisionShape3D.new()
    var ground_box := BoxShape3D.new()
    ground_box.size = Vector3(220, 0.3, 220)
    ground_shape.shape = ground_box
    ground_shape.position.y = -0.25
    ground.add_child(ground_shape)

    # A grid of roads and colorful low-poly city buildings.
    for i in range(-CITY_RADIUS, CITY_RADIUS + 1):
        var road_pos := float(i) * BLOCK_SIZE
        _box(self, Vector3(ROAD_WIDTH, 0.08, 220), Vector3(road_pos, -0.04, 0), Color(0.12, 0.13, 0.16))
        _box(self, Vector3(220, 0.08, ROAD_WIDTH), Vector3(0, -0.035, road_pos), Color(0.12, 0.13, 0.16))
        _box(self, Vector3(0.18, 0.03, 220), Vector3(road_pos, 0.015, 0), Color(0.95, 0.82, 0.36))
        _box(self, Vector3(220, 0.03, 0.18), Vector3(0, 0.02, road_pos), Color(0.95, 0.82, 0.36))

    var building_colors := [
        Color(0.88, 0.48, 0.34), Color(0.88, 0.72, 0.48),
        Color(0.42, 0.68, 0.76), Color(0.78, 0.58, 0.72),
        Color(0.82, 0.82, 0.72), Color(0.52, 0.68, 0.54)
    ]
    for x in range(-CITY_RADIUS, CITY_RADIUS):
        for z in range(-CITY_RADIUS, CITY_RADIUS):
            if rng.randf() < 0.12:
                continue
            var height := rng.randf_range(5.0, 19.0)
            var width := rng.randf_range(5.5, 9.0)
            var depth := rng.randf_range(5.5, 9.0)
            var bx := (float(x) + 0.5) * BLOCK_SIZE + rng.randf_range(-1.5, 1.5)
            var bz := (float(z) + 0.5) * BLOCK_SIZE + rng.randf_range(-1.5, 1.5)
            var building := StaticBody3D.new()
            add_child(building)
            _box(building, Vector3(width, height, depth), Vector3(bx, height * 0.5, bz), building_colors[rng.randi_range(0, building_colors.size() - 1)])
            var collision := CollisionShape3D.new()
            var shape := BoxShape3D.new()
            shape.size = Vector3(width, height, depth)
            collision.shape = shape
            collision.position = Vector3(bx, height * 0.5, bz)
            building.add_child(collision)
            _box(building, Vector3(width + 0.2, 0.35, depth + 0.2), Vector3(bx, height + 0.18, bz), Color(0.22, 0.25, 0.30))

func _make_character(color: Color, at: Vector3) -> CharacterBody3D:
    var body := CharacterBody3D.new()
    body.position = at
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    collision.shape = capsule
    body.add_child(collision)
    var visual := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.42
    mesh.height = 1.8
    visual.mesh = mesh
    visual.material_override = _material(color)
    body.add_child(visual)
    return body

func _build_player() -> void:
    player = _make_character(Color(0.12, 0.28, 0.82), Vector3(0, 1, 3))
    player.name = "Player"
    add_child(player)

func _build_car() -> void:
    car = CharacterBody3D.new()
    car.name = "SportsCar"
    car.position = Vector3(4, 0.65, 2)
    add_child(car)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(2.2, 1.0, 4.0)
    collision.shape = shape
    car.add_child(collision)
    _box(car, Vector3(2.2, 0.8, 4.0), Vector3.ZERO, Color(0.9, 0.12, 0.16))
    _box(car, Vector3(1.7, 0.7, 1.8), Vector3(0, 0.65, -0.25), Color(0.12, 0.2, 0.28))
    for side in [-1.0, 1.0]:
        for front in [-1.0, 1.0]:
            var wheel := _box(car, Vector3(0.35, 0.55, 0.75), Vector3(side * 1.05, -0.18, front * 1.25), Color(0.04, 0.04, 0.05))
            wheel.rotation.z = PI * 0.5

func _build_npcs() -> void:
    for i in range(14):
        var npc := _make_character(Color(0.9, rng.randf_range(0.35, 0.8), rng.randf_range(0.25, 0.8)), Vector3(rng.randf_range(-65, 65), 1, rng.randf_range(-65, 65)))
        npc.name = "Pedestrian_%02d" % i
        add_child(npc)
        npc_nodes.append(npc)
        npc_directions.append(Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)).normalized())

func _build_camera() -> void:
    camera = Camera3D.new()
    camera.position = Vector3(0, 6, 10)
    camera.rotation_degrees = Vector3(-25, 0, 0)
    camera.current = true
    add_child(camera)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := ColorRect.new()
    panel.color = Color(0.02, 0.04, 0.08, 0.72)
    panel.position = Vector2(12, 12)
    panel.size = Vector2(290, 92)
    layer.add_child(panel)

    hud = Label.new()
    hud.position = Vector2(24, 18)
    hud.add_theme_font_size_override("font_size", 18)
    layer.add_child(hud)
    wanted_label = Label.new()
    wanted_label.position = Vector2(24, 48)
    wanted_label.add_theme_font_size_override("font_size", 20)
    layer.add_child(wanted_label)
    clock_label = Label.new()
    clock_label.position = Vector2(24, 76)
    clock_label.add_theme_font_size_override("font_size", 16)
    layer.add_child(clock_label)

    _add_touch_button(layer, "▲", Vector2(95, -150), "move_forward")
    _add_touch_button(layer, "▼", Vector2(95, -65), "move_back")
    _add_touch_button(layer, "◀", Vector2(12, -105), "move_left")
    _add_touch_button(layer, "▶", Vector2(178, -105), "move_right")
    _add_action_button(layer, "ПРЫЖОК", Vector2(-175, -150), "jump")
    _add_action_button(layer, "МАШИНА", Vector2(-175, -90), "enter_car")
    _add_action_button(layer, "РОЗЫСК", Vector2(-175, -30), "wanted")

func _add_touch_button(layer: CanvasLayer, caption: String, offset: Vector2, action_name: String) -> void:
    var button := Button.new()
    button.text = caption
    button.position = Vector2(24, 0) + offset
    button.size = Vector2(76, 76)
    button.anchor_left = 0.0
    button.anchor_top = 1.0
    button.anchor_right = 0.0
    button.anchor_bottom = 1.0
    button.add_theme_font_size_override("font_size", 25)
    layer.add_child(button)
    button.button_down.connect(func(): Input.action_press(action_name))
    button.button_up.connect(func(): Input.action_release(action_name))

func _add_action_button(layer: CanvasLayer, caption: String, offset: Vector2, action_name: String) -> void:
    var button := Button.new()
    button.text = caption
    button.position = Vector2(-24, 0) + offset
    button.size = Vector2(132, 52)
    button.anchor_left = 1.0
    button.anchor_top = 1.0
    button.anchor_right = 1.0
    button.anchor_bottom = 1.0
    button.add_theme_font_size_override("font_size", 16)
    layer.add_child(button)
    button.pressed.connect(func(): _handle_action(action_name))

func _handle_action(action_name: String) -> void:
    if action_name == "jump" and not in_car:
        Input.action_press("jump")
        await get_tree().create_timer(0.12).timeout
        Input.action_release("jump")
    elif action_name == "enter_car":
        _toggle_car()
    elif action_name == "wanted":
        wanted_level = mini(wanted_level + 1, 5)
        wanted_timer = 45.0
        _spawn_police()

func _move_player(delta: float) -> void:
    var input_vector := Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    ).normalized()
    var direction := Vector3(input_vector.x, 0, input_vector.y)
    player.velocity.x = direction.x * 6.0
    player.velocity.z = direction.z * 6.0
    if not player.is_on_floor():
        player.velocity.y -= 9.8 * delta
    elif Input.is_action_just_pressed("jump"):
        player.velocity.y = 4.5
    player.move_and_slide()

func _toggle_car() -> void:
    if not in_car and player.global_position.distance_to(car.global_position) < 5.0:
        in_car = true
        player.visible = false
        player.set_physics_process(false)
        hud.text = "Ты за рулём! Используй кнопки движения."
    elif in_car:
        in_car = false
        player.global_position = car.global_position + Vector3(2.5, 0, 0)
        player.visible = true
        player.set_physics_process(true)

func _drive_car(delta: float) -> void:
    var input_vector := Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    )
    var throttle := -input_vector.y
    car.rotation.y -= input_vector.x * delta * 1.8 * sign(throttle if abs(throttle) > 0.1 else 1.0)
    var forward := -car.global_transform.basis.z
    car.velocity.x = forward.x * throttle * 15.0
    car.velocity.z = forward.z * throttle * 15.0
    car.velocity.y -= 9.8 * delta
    car.move_and_slide()

func _spawn_police() -> void:
    if is_instance_valid(police):
        police.queue_free()
    police = CharacterBody3D.new()
    police.name = "PoliceCar"
    police.position = player.global_position + Vector3(0, 0, -24)
    add_child(police)
    var shape_node := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(2.1, 1.1, 4.0)
    shape_node.shape = shape
    police.add_child(shape_node)
    _box(police, Vector3(2.1, 0.9, 4.0), Vector3.ZERO, Color(0.08, 0.12, 0.2))
    _box(police, Vector3(1.4, 0.22, 0.35), Vector3(0, 0.58, 0), Color(0.9, 0.08, 0.08))

func _update_police(delta: float) -> void:
    if wanted_level <= 0 or not is_instance_valid(police):
        return
    var target := car.global_position if in_car else player.global_position
    var direction := (target - police.global_position)
    direction.y = 0
    if direction.length() > 1.5:
        direction = direction.normalized()
        police.velocity.x = direction.x * (5.0 + wanted_level * 1.2)
        police.velocity.z = direction.z * (5.0 + wanted_level * 1.2)
        police.look_at(Vector3(target.x, police.global_position.y, target.z), Vector3.UP)
    police.velocity.y -= 9.8 * delta
    police.move_and_slide()
    wanted_timer -= delta
    if wanted_timer <= 0:
        wanted_level = 0
        police.queue_free()
        police = null

func _update_npcs(delta: float) -> void:
    for i in range(npc_nodes.size()):
        var npc := npc_nodes[i]
        if not is_instance_valid(npc):
            continue
        if rng.randf() < 0.006:
            npc_directions[i] = Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)).normalized()
        npc.velocity.x = npc_directions[i].x * 1.2
        npc.velocity.z = npc_directions[i].z * 1.2
        npc.velocity.y -= 9.8 * delta
        npc.move_and_slide()

func _update_day_night() -> void:
    var daylight := clampf(sin(game_time * TAU - PI * 0.5) * 0.5 + 0.5, 0.12, 1.0)
    sun.light_energy = daylight
    sun.rotation_degrees.x = -15.0 - daylight * 55.0

func _update_camera(delta: float) -> void:
    var target := car.global_position if in_car else player.global_position
    var desired := target + Vector3(0, 7, 11)
    camera.global_position = camera.global_position.lerp(desired, minf(delta * 4.0, 1.0))
    camera.look_at(target + Vector3(0, 1, 0), Vector3.UP)

func _update_hud() -> void:
    var subject := car if in_car else player
    hud.text = "VICE CITY MOBILE  |  Скорость: %d" % int(Vector2(subject.velocity.x, subject.velocity.z).length())
    wanted_label.text = "Розыск: " + ("★".repeat(wanted_level) + "☆".repeat(5 - wanted_level))
    var total_minutes := int(game_time * 24.0 * 60.0)
    clock_label.text = "Время: %02d:%02d" % [int(total_minutes / 60) % 24, total_minutes % 60]
