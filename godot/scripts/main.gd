extends Node3D

var car: CharacterBody3D
var camera: Camera3D
var speed := 0.0
var steering := 0.0
var hud: Label
var touch_left := false
var touch_right := false
var touch_accel := false
var touch_brake := false

const MAX_SPEED := 34.0
const ACCELERATION := 18.0
const BRAKING := 28.0
const TURN_RATE := 1.65

func _ready() -> void:
    _make_world()
    _make_road()
    _make_forest()
    _make_vehicle()
    _make_camera()
    _make_hud()

func _make_world() -> void:
    var env_node := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.58, 0.67, 0.73)
    env.ambient_light_energy = 0.85
    env_node.environment = env
    add_child(env_node)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.15
    add_child(sun)
    var ground := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(260, 900)
    ground.mesh = plane
    ground.position = Vector3(0, -0.5, -360)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color("#254b36")
    mat.roughness = 1.0
    ground.material_override = mat
    add_child(ground)

func _make_road() -> void:
    for i in range(18):
        var segment := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = Vector3(11.0, 0.22, 42.0)
        segment.mesh = mesh
        segment.position = Vector3(sin(float(i) * 0.28) * 5.0, -0.12, -float(i) * 42.0)
        var material := StandardMaterial3D.new()
        material.albedo_color = Color("#393b3a")
        material.roughness = 0.95
        segment.material_override = material
        add_child(segment)
        for side in [-1.0, 1.0]:
            var edge := MeshInstance3D.new()
            var edge_mesh := BoxMesh.new()
            edge_mesh.size = Vector3(0.18, 0.08, 42.0)
            edge.mesh = edge_mesh
            edge.position = segment.position + Vector3(side * 5.35, 0.13, 0)
            var edge_mat := StandardMaterial3D.new()
            edge_mat.albedo_color = Color("#e5d8b5")
            edge.material_override = edge_mat
            add_child(edge)

func _make_tree(at: Vector3, scale_factor: float) -> void:
    var trunk := MeshInstance3D.new()
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.22 * scale_factor
    trunk_mesh.bottom_radius = 0.35 * scale_factor
    trunk_mesh.height = 2.4 * scale_factor
    trunk.mesh = trunk_mesh
    trunk.position = at + Vector3(0, 1.2 * scale_factor, 0)
    var bark := StandardMaterial3D.new()
    bark.albedo_color = Color("#59402b")
    trunk.material_override = bark
    add_child(trunk)
    var crown := MeshInstance3D.new()
    var crown_mesh := SphereMesh.new()
    crown_mesh.radius = 1.65 * scale_factor
    crown_mesh.height = 3.3 * scale_factor
    crown.mesh = crown_mesh
    crown.position = at + Vector3(0, 3.1 * scale_factor, 0)
    var leaves := StandardMaterial3D.new()
    leaves.albedo_color = Color("#1d5938")
    leaves.roughness = 1.0
    crown.material_override = leaves
    add_child(crown)

func _make_forest() -> void:
    for i in range(110):
        var z := -randf_range(8.0, 760.0)
        var side := -1.0 if i % 2 == 0 else 1.0
        var x := side * randf_range(9.0, 42.0)
        _make_tree(Vector3(x, -0.35, z), randf_range(0.7, 1.5))

func _make_vehicle() -> void:
    car = CharacterBody3D.new()
    car.position = Vector3(0, 0.8, 4)
    add_child(car)
    var body := MeshInstance3D.new()
    var body_mesh := BoxMesh.new()
    body_mesh.size = Vector3(2.0, 0.75, 4.0)
    body.mesh = body_mesh
    var paint := StandardMaterial3D.new()
    paint.albedo_color = Color("#c43b2e")
    paint.metallic = 0.35
    paint.roughness = 0.32
    body.material_override = paint
    car.add_child(body)
    var cabin := MeshInstance3D.new()
    var cabin_mesh := BoxMesh.new()
    cabin_mesh.size = Vector3(1.55, 0.7, 1.8)
    cabin.mesh = cabin_mesh
    cabin.position = Vector3(0, 0.68, -0.25)
    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color("#294653")
    glass.metallic = 0.25
    cabin.material_override = glass
    car.add_child(cabin)

func _make_camera() -> void:
    camera = Camera3D.new()
    camera.position = Vector3(0, 6.5, 11)
    camera.current = true
    add_child(camera)

func _make_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    hud = Label.new()
    hud.position = Vector2(24, 18)
    hud.add_theme_font_size_override("font_size", 21)
    hud.add_theme_color_override("font_color", Color("#ffe0a0"))
    layer.add_child(hud)
    var help := Label.new()
    help.text = "W / ↑ ACCELERATE     S / ↓ BRAKE     A D / ← → STEER"
    help.position = Vector2(24, 78)
    help.add_theme_font_size_override("font_size", 15)
    help.add_theme_color_override("font_color", Color.WHITE)
    layer.add_child(help)
    _add_touch_button(layer, "◀", Vector2(24, -112), "left")
    _add_touch_button(layer, "▶", Vector2(112, -112), "right")
    _add_touch_button(layer, "BRAKE", Vector2(-230, -112), "brake")
    _add_touch_button(layer, "GO", Vector2(-112, -112), "go")

func _add_touch_button(layer: CanvasLayer, caption: String, offset: Vector2, action: String) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(82, 64)
    button.anchor_left = 0.0 if offset.x >= 0 else 1.0
    button.anchor_right = button.anchor_left
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.position = offset
    button.button_down.connect(func(): _set_touch(action, true))
    button.button_up.connect(func(): _set_touch(action, false))
    layer.add_child(button)

func _set_touch(action: String, pressed: bool) -> void:
    match action:
        "left": touch_left = pressed
        "right": touch_right = pressed
        "go": touch_accel = pressed
        "brake": touch_brake = pressed

func _physics_process(delta: float) -> void:
    var accelerating := Input.is_action_pressed("accelerate") or touch_accel
    var braking := Input.is_action_pressed("brake") or touch_brake
    var left := Input.is_action_pressed("steer_left") or touch_left
    var right := Input.is_action_pressed("steer_right") or touch_right
    if accelerating:
        speed = move_toward(speed, MAX_SPEED, ACCELERATION * delta)
    elif braking:
        speed = move_toward(speed, 0.0, BRAKING * delta)
    else:
        speed = move_toward(speed, 0.0, 5.0 * delta)
    var steer_input := float(right) - float(left)
    steering = move_toward(steering, steer_input, 3.0 * delta)
    car.rotation.y -= steering * TURN_RATE * delta * clampf(absf(speed) / MAX_SPEED, 0.15, 1.0)
    var forward := -car.global_transform.basis.z
    car.velocity = forward * speed
    car.move_and_slide()
    camera.global_position = camera.global_position.lerp(car.global_position + Vector3(0, 6.5, 11), 4.0 * delta)
    camera.look_at(car.global_position + Vector3(0, 0.8, -5), Vector3.UP)
    hud.text = "NEPAL JUNGLE DRIVE  |  MADE IN NEPAL 🇳🇵\nSPEED: %03d km/h" % int(absf(speed) * 3.6)
