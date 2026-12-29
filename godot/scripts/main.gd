extends Node3D

const ROAD_WIDTH := 11.0
const ROAD_LENGTH := 820.0
const MAX_SPEED := 32.0
const ENGINE_FORCE := 5200.0
const REVERSE_FORCE := 2600.0
const BRAKE_FORCE := 75.0
const MAX_STEERING_ANGLE := 0.48

var car: VehicleBody3D
var camera: Camera3D
var hud: Label
var speed := 0.0
var steering := 0.0
var touch_left := false
var touch_right := false
var touch_accel := false
var touch_brake := false
var gyro_enabled := false
var gyro_center := 0.0
var gyro_button: Button
var camera_button: Button
var camera_mode := 0
var wheel_nodes: Array[VehicleWheel3D] = []
var brake_lights: Array[MeshInstance3D] = []
var plate_nodes: Array[Label3D] = []
var steering_visual: Button
var distance := 0.0
var fuel := 100.0
var checkpoint_index := 0
var checkpoint_z := -160.0
var mission_complete := false
var checkpoint_gates: Array[Node3D] = []
var roadside_barriers: Array[StaticBody3D] = []
var lateral_speed := 0.0
var world_environment: WorldEnvironment
var sun_light: DirectionalLight3D
var environment_profile: OptionButton
var traffic_vehicles: Array[CharacterBody3D] = []
var traffic_lanes: Array[float] = []
var traffic_speeds: Array[float] = []
var river_surface: MeshInstance3D
var bridge_body: StaticBody3D
var engine_player: AudioStreamPlayer3D
var horn_player: AudioStreamPlayer3D
var horn_active := false
var engine_phase := 0.0
var horn_phase := 0.0
var horn_button: Button
var rain_particles: GPUParticles3D
var weather_button: Button
var time_button: Button
var rain_enabled := false
var night_mode := false
var sky_material: ProceduralSkyMaterial

func _ready() -> void:
    randomize()
    _make_world()
    _make_terrain()
    _make_road()
    _make_river_bridge()
    _make_checkpoint_gates()
    _make_forest()
    _make_traffic()
    _make_vehicle()
    _make_audio()
    _make_camera()
    _make_hud()

func _road_x(z: float) -> float:
    return sin(-z * 0.006) * 15.0 + sin(-z * 0.017) * 4.0

func _road_yaw(z: float) -> float:
    # Align each road segment with the local road tangent instead of leaving
    # every segment axis-aligned on a curved mountain route.
    var derivative := -0.09 * cos(-z * 0.006) - 0.068 * cos(-z * 0.017)
    return atan(derivative)

func _make_world() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color("#35658a")
    sky_mat.sky_horizon_color = Color("#b8c8c2")
    sky_mat.ground_bottom_color = Color("#263b32")
    sky_mat.ground_horizon_color = Color("#7d8b79")
    sky_material = sky_mat
    sky.sky_material = sky_mat
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.62, 0.69, 0.72)
    var mobile_profile := OS.has_feature("mobile")
    env.ambient_light_energy = 1.0 if mobile_profile else 0.82
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.glow_enabled = not mobile_profile
    env.glow_intensity = 0.32
    if not mobile_profile:
        env.ssao_enabled = true
        env.ssao_radius = 2.0
        env.ssao_intensity = 1.15
    env.fog_enabled = true
    env.fog_light_color = Color("#aab8ad")
    env.fog_density = 0.0015 if mobile_profile else 0.0018
    world.environment = env
    world_environment = world
    add_child(world)
    sun_light = DirectionalLight3D.new()
    sun_light.rotation_degrees = Vector3(-42, -32, 0)
    sun_light.light_energy = 1.15 if mobile_profile else 1.35
    sun_light.shadow_enabled = true
    if not mobile_profile:
        sun_light.directional_shadow_max_distance = 180.0
    add_child(sun_light)

func _make_terrain() -> void:
    var floor_body := StaticBody3D.new()
    floor_body.position = Vector3(0, -1.1, -390)
    var floor_mesh := BoxMesh.new()
    floor_mesh.size = Vector3(300, 1.0, 900)
    var floor := MeshInstance3D.new()
    floor.mesh = floor_mesh
    var floor_mat := StandardMaterial3D.new()
    floor_mat.albedo_color = Color("#294b36")
    floor_mat.roughness = 1.0
    floor.material_override = floor_mat
    floor_body.add_child(floor)
    var floor_shape := CollisionShape3D.new()
    var floor_box := BoxShape3D.new()
    floor_box.size = floor_mesh.size
    floor_shape.shape = floor_box
    floor_body.add_child(floor_shape)
    add_child(floor_body)

    for i in range(22):
        for side in [-1.0, 1.0]:
            var z := -float(i) * 42.0 - 35.0
            var center := Vector3(_road_x(z) + side * randf_range(76.0, 118.0), -0.58, z)
            _make_hill_terrain(center, randf_range(48.0, 64.0), randf_range(34.0, 49.0), randf_range(28.0, 46.0), i * 17 + int(side * 5.0))

func _make_hill_terrain(center: Vector3, radius_x: float, radius_z: float, peak_height: float, seed_value: int) -> void:
    # Layered noise over an elliptical mountain profile creates irregular ridges
    # instead of the smooth primitive spheres used in the first prototype.
    var noise := FastNoiseLite.new()
    noise.seed = seed_value
    noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
    noise.frequency = 0.035
    noise.fractal_octaves = 4
    noise.fractal_lacunarity = 2.1
    var surface := SurfaceTool.new()
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)
    var resolution := 18
    for ix in range(resolution):
        for iz in range(resolution):
            var x0 := -1.0 + 2.0 * float(ix) / float(resolution)
            var x1 := -1.0 + 2.0 * float(ix + 1) / float(resolution)
            var z0 := -1.0 + 2.0 * float(iz) / float(resolution)
            var z1 := -1.0 + 2.0 * float(iz + 1) / float(resolution)
            var p00 := _hill_vertex(x0, z0, radius_x, radius_z, peak_height, noise)
            var p10 := _hill_vertex(x1, z0, radius_x, radius_z, peak_height, noise)
            var p01 := _hill_vertex(x0, z1, radius_x, radius_z, peak_height, noise)
            var p11 := _hill_vertex(x1, z1, radius_x, radius_z, peak_height, noise)
            _push_hill_triangle(surface, p00, p01, p10, peak_height)
            _push_hill_triangle(surface, p10, p01, p11, peak_height)
    surface.generate_normals()
    var hill := MeshInstance3D.new()
    hill.mesh = surface.commit()
    hill.position = center
    var material := StandardMaterial3D.new()
    material.vertex_color_use_as_albedo = true
    material.roughness = 0.96
    material.cull_mode = BaseMaterial3D.CULL_DISABLED
    hill.material_override = material
    add_child(hill)

func _hill_vertex(nx: float, nz: float, radius_x: float, radius_z: float, peak_height: float, noise: FastNoiseLite) -> Vector3:
    var radial := sqrt(nx * nx + nz * nz)
    var falloff := maxf(0.0, 1.0 - radial)
    var profile := pow(falloff, 1.28)
    var ridge_noise := noise.get_noise_2d(nx * radius_x, nz * radius_z)
    var detail_noise := noise.get_noise_2d(nx * radius_x * 2.8 + 91.0, nz * radius_z * 2.8 - 37.0)
    var y := peak_height * profile + (ridge_noise * 3.2 + detail_noise * 1.1) * falloff
    return Vector3(nx * radius_x, maxf(0.0, y), nz * radius_z)

func _push_hill_triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, peak_height: float) -> void:
    for vertex in [a, b, c]:
        var elevation := clampf(vertex.y / peak_height, 0.0, 1.0)
        var color := Color("#354d3b").lerp(Color("#73796f"), clampf(elevation * 1.15, 0.0, 1.0))
        if elevation > 0.86:
            color = color.lerp(Color("#d4d7d0"), clampf((elevation - 0.86) * 6.0, 0.0, 0.72))
        surface.set_color(color)
        surface.add_vertex(vertex)

func _make_road() -> void:
    var asphalt := StandardMaterial3D.new()
    asphalt.albedo_color = Color("#343737")
    asphalt.roughness = 0.96
    var edge_mat := StandardMaterial3D.new()
    edge_mat.albedo_color = Color("#d7cba8")
    for i in range(26):
        var z := -float(i) * 32.0 - 12.0
        var center := Vector3(_road_x(z), -0.32, z)
        var road_body := StaticBody3D.new()
        road_body.position = center
        road_body.rotation.y = _road_yaw(z)
        var road_mesh := BoxMesh.new()
        road_mesh.size = Vector3(ROAD_WIDTH, 0.28, 33.0)
        var road_visual := MeshInstance3D.new()
        road_visual.mesh = road_mesh
        road_visual.material_override = asphalt
        road_body.add_child(road_visual)
        var road_collision := CollisionShape3D.new()
        var road_shape := BoxShape3D.new()
        road_shape.size = road_mesh.size
        road_collision.shape = road_shape
        road_body.add_child(road_collision)
        add_child(road_body)
        for side in [-1.0, 1.0]:
            var line := MeshInstance3D.new()
            var line_mesh := BoxMesh.new()
            line_mesh.size = Vector3(0.16, 0.035, 32.0)
            line.mesh = line_mesh
            line.position = Vector3(side * (ROAD_WIDTH * 0.47), 0.16, 0)
            line.material_override = edge_mat
            road_body.add_child(line)

func _make_river_bridge() -> void:
    # A river crossing with a drivable concrete deck, collision and guard rails.
    var river_z := -400.0
    river_surface = MeshInstance3D.new()
    var water_mesh := PlaneMesh.new()
    water_mesh.size = Vector2(180.0, 20.0)
    water_mesh.subdivide_width = 48
    water_mesh.subdivide_depth = 8
    river_surface.mesh = water_mesh
    river_surface.position = Vector3(_road_x(river_z), -2.35, river_z)
    var water_shader := Shader.new()
    water_shader.code = """
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
uniform vec4 deep_water : source_color = vec4(0.025, 0.19, 0.22, 1.0);
uniform vec4 shallow_water : source_color = vec4(0.12, 0.42, 0.43, 1.0);
void vertex() {
    float wave_a = sin(VERTEX.x * 0.22 + TIME * 1.35) * 0.075;
    float wave_b = sin(VERTEX.z * 0.48 - TIME * 1.8) * 0.035;
    float wave_c = sin((VERTEX.x + VERTEX.z) * 0.12 + TIME * 0.8) * 0.045;
    VERTEX.y += wave_a + wave_b + wave_c;
}
void fragment() {
    float ripple = sin(UV.x * 115.0 + TIME * 2.2) * sin(UV.y * 72.0 - TIME * 1.7);
    float depth_mix = clamp(0.38 + ripple * 0.09 + sin(UV.x * 18.0 + TIME * 0.35) * 0.12, 0.0, 1.0);
    vec3 water_color = mix(deep_water.rgb, shallow_water.rgb, depth_mix);
    float glint = smoothstep(0.91, 1.0, ripple * 0.5 + 0.5);
    ALBEDO = water_color + vec3(glint * 0.22);
    ROUGHNESS = 0.19;
    METALLIC = 0.18;
    SPECULAR = 0.82;
}
"""
    var water_material := ShaderMaterial.new()
    water_material.shader = water_shader
    river_surface.material_override = water_material
    add_child(river_surface)

    bridge_body = StaticBody3D.new()
    bridge_body.position = Vector3(_road_x(river_z), -0.43, river_z)
    bridge_body.rotation.y = _road_yaw(river_z)
    var deck := MeshInstance3D.new()
    var deck_mesh := BoxMesh.new()
    deck_mesh.size = Vector3(ROAD_WIDTH + 2.0, 0.5, 24.0)
    deck.mesh = deck_mesh
    var concrete := StandardMaterial3D.new()
    concrete.albedo_color = Color("#777b76")
    concrete.roughness = 0.88
    deck.material_override = concrete
    bridge_body.add_child(deck)
    var deck_collision := CollisionShape3D.new()
    var deck_shape := BoxShape3D.new()
    deck_shape.size = deck_mesh.size
    deck_collision.shape = deck_shape
    bridge_body.add_child(deck_collision)

    var rail_material := StandardMaterial3D.new()
    rail_material.albedo_color = Color("#c1c5bd")
    rail_material.metallic = 0.42
    rail_material.roughness = 0.52
    for side in [-1.0, 1.0]:
        var rail := MeshInstance3D.new()
        var rail_mesh := BoxMesh.new()
        rail_mesh.size = Vector3(0.2, 0.9, 24.0)
        rail.mesh = rail_mesh
        rail.position = Vector3(side * (ROAD_WIDTH * 0.5 + 0.65), 0.65, 0)
        rail.material_override = rail_material
        bridge_body.add_child(rail)
        var rail_collision := CollisionShape3D.new()
        var rail_shape := BoxShape3D.new()
        rail_shape.size = rail_mesh.size
        rail_collision.shape = rail_shape
        rail_collision.position = rail.position
        bridge_body.add_child(rail_collision)

    var pier_material := StandardMaterial3D.new()
    pier_material.albedo_color = Color("#686e69")
    pier_material.roughness = 0.94
    for x_side in [-1.0, 1.0]:
        for z_side in [-1.0, 1.0]:
            var pier := MeshInstance3D.new()
            var pier_mesh := BoxMesh.new()
            pier_mesh.size = Vector3(0.9, 2.6, 0.9)
            pier.mesh = pier_mesh
            pier.position = Vector3(x_side * 5.0, -1.95, z_side * 8.5)
            pier.material_override = pier_material
            bridge_body.add_child(pier)
    add_child(bridge_body)

func _make_checkpoint_gates() -> void:
    var post_mat := StandardMaterial3D.new()
    post_mat.albedo_color = Color("#d7a94c")
    post_mat.metallic = 0.28
    post_mat.roughness = 0.42
    var beam_mat := StandardMaterial3D.new()
    beam_mat.albedo_color = Color("#263d48")
    beam_mat.metallic = 0.35
    for index in range(4):
        var z := -160.0 - float(index) * 160.0
        var gate := Node3D.new()
        gate.position = Vector3(_road_x(z), -0.2, z)
        gate.rotation.y = _road_yaw(z)
        var left_post := MeshInstance3D.new()
        var post_mesh := BoxMesh.new()
        post_mesh.size = Vector3(0.38, 4.0, 0.38)
        left_post.mesh = post_mesh
        left_post.position = Vector3(-6.0, 2.0, 0)
        left_post.material_override = post_mat
        gate.add_child(left_post)
        var right_post := MeshInstance3D.new()
        right_post.mesh = post_mesh
        right_post.position = Vector3(6.0, 2.0, 0)
        right_post.material_override = post_mat
        gate.add_child(right_post)
        var beam := MeshInstance3D.new()
        var beam_mesh := BoxMesh.new()
        beam_mesh.size = Vector3(12.4, 0.42, 0.5)
        beam.mesh = beam_mesh
        beam.position.y = 4.0
        beam.material_override = beam_mat
        gate.add_child(beam)
        var sign := Label3D.new()
        sign.text = "CHECKPOINT %02d" % [index + 1]
        sign.font_size = 34
        sign.position = Vector3(0, 4.45, 0)
        sign.pixel_size = 0.012
        sign.modulate = Color("#ffe2a0")
        gate.add_child(sign)
        add_child(gate)
        checkpoint_gates.append(gate)

func _make_tree(at: Vector3, size: float) -> void:
    var tree := Node3D.new()
    tree.position = at
    tree.scale = Vector3.ONE * size
    var trunk := MeshInstance3D.new()
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.18
    trunk_mesh.bottom_radius = 0.3
    trunk_mesh.height = 2.7
    trunk.mesh = trunk_mesh
    trunk.position.y = 1.35
    var bark := StandardMaterial3D.new()
    bark.albedo_color = Color("#59402e")
    trunk.material_override = bark
    tree.add_child(trunk)
    for j in range(3):
        var crown := MeshInstance3D.new()
        var crown_mesh := SphereMesh.new()
        crown_mesh.radius = 1.5 - float(j) * 0.18
        crown_mesh.height = 2.7 - float(j) * 0.25
        crown.mesh = crown_mesh
        crown.position = Vector3(0, 2.8 + float(j) * 0.75, 0)
        var leaves := StandardMaterial3D.new()
        leaves.albedo_color = [Color("#174b32"), Color("#23613b"), Color("#2c7043")].pick_random()
        leaves.roughness = 1.0
        crown.material_override = leaves
        tree.add_child(crown)
    add_child(tree)

func _make_roadside_barrier(z: float, side: float) -> void:
    var barrier := StaticBody3D.new()
    barrier.position = Vector3(_road_x(z) + side * (ROAD_WIDTH * 0.66), 0.35, z)
    barrier.rotation.y = _road_yaw(z)
    var rail := MeshInstance3D.new()
    var rail_mesh := BoxMesh.new()
    rail_mesh.size = Vector3(0.22, 0.28, 18.0)
    rail.mesh = rail_mesh
    var metal := StandardMaterial3D.new()
    metal.albedo_color = Color("#777f80")
    metal.metallic = 0.72
    metal.roughness = 0.38
    rail.material_override = metal
    barrier.add_child(rail)
    var shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = rail_mesh.size
    shape.shape = box
    barrier.add_child(shape)
    add_child(barrier)
    roadside_barriers.append(barrier)

func _make_forest() -> void:
    for i in range(180):
        var z := -randf_range(8.0, ROAD_LENGTH)
        var side := -1.0 if i % 2 == 0 else 1.0
        var x := _road_x(z) + side * randf_range(10.0, 38.0)
        _make_tree(Vector3(x, -0.75, z), randf_range(0.75, 1.65))
    # Guard rails are placed on selected exposed bends; collision is enabled.
    for i in range(24):
        var z_barrier := -float(i) * 32.0 - 28.0
        var exposed_side := -1.0 if i % 2 == 0 else 1.0
        _make_roadside_barrier(z_barrier, exposed_side)

    _make_rock_and_understory_scatter()

func _make_rock_and_understory_scatter() -> void:
    # Batched low-poly rock and shrub instances add visual density without
    # creating hundreds of independent scene nodes on mobile hardware.
    var rock_mesh := SphereMesh.new()
    rock_mesh.radius = 1.0
    rock_mesh.height = 2.0
    rock_mesh.radial_segments = 9
    rock_mesh.rings = 5
    var rock_material := StandardMaterial3D.new()
    rock_material.vertex_color_use_as_albedo = true
    rock_material.roughness = 1.0
    var rocks := MultiMesh.new()
    rocks.transform_format = MultiMesh.TRANSFORM_3D
    rocks.use_colors = true
    rocks.mesh = rock_mesh
    rocks.instance_count = 150
    var rock_colors := [Color("#555b55"), Color("#686c65"), Color("#77766d"), Color("#484f4d")]
    for i in range(rocks.instance_count):
        var z := -randf_range(12.0, ROAD_LENGTH - 8.0)
        var side := -1.0 if i % 2 == 0 else 1.0
        var x := _road_x(z) + side * randf_range(13.0, 49.0)
        var scale := Vector3(randf_range(0.45, 1.8), randf_range(0.28, 1.0), randf_range(0.5, 1.6))
        var rotation := Basis(Vector3.UP, randf_range(-PI, PI)).scaled(scale)
        rocks.set_instance_transform(i, Transform3D(rotation, Vector3(x, -0.35 + scale.y * 0.35, z)))
        rocks.set_instance_color(i, rock_colors[randi() % rock_colors.size()])
    var rock_batch := MultiMeshInstance3D.new()
    rock_batch.multimesh = rocks
    rock_batch.material_override = rock_material
    add_child(rock_batch)

    var shrub_mesh := SphereMesh.new()
    shrub_mesh.radius = 1.0
    shrub_mesh.height = 1.25
    shrub_mesh.radial_segments = 7
    shrub_mesh.rings = 4
    var shrub_material := StandardMaterial3D.new()
    shrub_material.vertex_color_use_as_albedo = true
    shrub_material.roughness = 1.0
    var shrubs := MultiMesh.new()
    shrubs.transform_format = MultiMesh.TRANSFORM_3D
    shrubs.use_colors = true
    shrubs.mesh = shrub_mesh
    shrubs.instance_count = 260
    var foliage_colors := [Color("#183d2a"), Color("#245337"), Color("#32633b"), Color("#3e7043")]
    for i in range(shrubs.instance_count):
        var z := -randf_range(8.0, ROAD_LENGTH - 4.0)
        var side := -1.0 if i % 2 == 0 else 1.0
        var x := _road_x(z) + side * randf_range(9.0, 31.0)
        var scale := Vector3(randf_range(0.45, 1.3), randf_range(0.35, 0.9), randf_range(0.45, 1.25))
        var rotation := Basis(Vector3.UP, randf_range(-PI, PI)).scaled(scale)
        shrubs.set_instance_transform(i, Transform3D(rotation, Vector3(x, -0.38 + scale.y * 0.35, z)))
        shrubs.set_instance_color(i, foliage_colors[randi() % foliage_colors.size()])
    var shrub_batch := MultiMeshInstance3D.new()
    shrub_batch.multimesh = shrubs
    shrub_batch.material_override = shrub_material
    add_child(shrub_batch)

func _make_traffic() -> void:
    # Lightweight AI traffic follows the curved road in the same direction.
    # It is intentionally kept simple until full traffic behaviour is profiled.
    for i in range(4):
        var z := -90.0 - float(i) * 170.0
        var lane := -2.45 if i % 2 == 0 else 2.45
        var traffic := CharacterBody3D.new()
        traffic.position = Vector3(_road_x(z) + lane, 0.35, z)
        traffic.rotation.y = _road_yaw(z)
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = Vector3(1.72, 0.9, 3.35)
        collision.shape = shape
        traffic.add_child(collision)
        var body := MeshInstance3D.new()
        var body_mesh := BoxMesh.new()
        body_mesh.size = Vector3(1.72, 0.62, 3.35)
        body.mesh = body_mesh
        body.position.y = 0.02
        var paint := StandardMaterial3D.new()
        paint.albedo_color = [Color("#d6d0c0"), Color("#315d86"), Color("#b6a34d"), Color("#6e7775")][i]
        paint.metallic = 0.18
        paint.roughness = 0.48
        body.material_override = paint
        traffic.add_child(body)
        var cabin := MeshInstance3D.new()
        var cabin_mesh := BoxMesh.new()
        cabin_mesh.size = Vector3(1.36, 0.52, 1.45)
        cabin.mesh = cabin_mesh
        cabin.position = Vector3(0, 0.55, -0.12)
        var glass := StandardMaterial3D.new()
        glass.albedo_color = Color("#233c4a")
        glass.metallic = 0.22
        glass.roughness = 0.26
        cabin.material_override = glass
        traffic.add_child(cabin)
        add_child(traffic)
        traffic_vehicles.append(traffic)
        traffic_lanes.append(lane)
        traffic_speeds.append(8.5 + float(i % 2) * 2.0)

func _make_vehicle() -> void:
    car = VehicleBody3D.new()
    car.position = Vector3(_road_x(4.0), 0.3, 4.0)
    car.mass = 1450.0
    car.linear_damp = 0.08
    car.angular_damp = 1.2
    car.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
    car.center_of_mass = Vector3(0, -0.32, 0)
    add_child(car)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(1.85, 1.0, 3.8)
    collision.shape = shape
    car.add_child(collision)
    var body := MeshInstance3D.new()
    var body_mesh := BoxMesh.new()
    body_mesh.size = Vector3(1.9, 0.68, 3.8)
    body.mesh = body_mesh
    body.position.y = 0.1
    var paint := StandardMaterial3D.new()
    paint.albedo_color = Color("#bd392c")
    paint.metallic = 0.42
    paint.roughness = 0.3
    body.material_override = paint
    car.add_child(body)
    var cabin := MeshInstance3D.new()
    var cabin_mesh := BoxMesh.new()
    cabin_mesh.size = Vector3(1.48, 0.68, 1.7)
    cabin.mesh = cabin_mesh
    cabin.position = Vector3(0, 0.73, -0.22)
    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color("#244657")
    glass.metallic = 0.35
    glass.roughness = 0.2
    cabin.material_override = glass
    car.add_child(cabin)
    for side in [-1.0, 1.0]:
        for z in [-1.25, 1.25]:
            var wheel := VehicleWheel3D.new()
            wheel.position = Vector3(side * 0.96, -0.05, z)
            wheel.wheel_radius = 0.39
            wheel.wheel_rest_length = 0.18
            wheel.suspension_travel = 0.22
            wheel.suspension_stiffness = 28.0
            wheel.damping_compression = 0.82
            wheel.damping_relaxation = 0.9
            wheel.wheel_friction_slip = 1.65
            wheel.wheel_roll_influence = 0.08
            wheel.use_as_traction = true
            wheel.use_as_steering = z < 0.0
            car.add_child(wheel)
            var wheel_visual := MeshInstance3D.new()
            var wheel_mesh := CylinderMesh.new()
            wheel_mesh.top_radius = 0.39
            wheel_mesh.bottom_radius = 0.39
            wheel_mesh.height = 0.24
            wheel_visual.mesh = wheel_mesh
            wheel_visual.rotation_degrees.z = 90
            var rubber := StandardMaterial3D.new()
            rubber.albedo_color = Color("#151719")
            rubber.roughness = 0.92
            wheel_visual.material_override = rubber
            wheel.add_child(wheel_visual)
            wheel_nodes.append(wheel)

    # Front bumper, grille, headlamps and rear brake lamps add vehicle definition.
    var bumper_mat := StandardMaterial3D.new()
    bumper_mat.albedo_color = Color("#252a2b")
    bumper_mat.metallic = 0.55
    bumper_mat.roughness = 0.42
    for z_pos in [-1.94, 1.94]:
        var bumper := MeshInstance3D.new()
        var bumper_mesh := BoxMesh.new()
        bumper_mesh.size = Vector3(1.98, 0.18, 0.16)
        bumper.mesh = bumper_mesh
        bumper.position = Vector3(0, -0.12, z_pos)
        bumper.material_override = bumper_mat
        car.add_child(bumper)

    for side in [-1.0, 1.0]:
        var headlamp := MeshInstance3D.new()
        var lamp_mesh := BoxMesh.new()
        lamp_mesh.size = Vector3(0.38, 0.2, 0.08)
        headlamp.mesh = lamp_mesh
        headlamp.position = Vector3(side * 0.62, 0.22, -1.94)
        var lamp_mat := StandardMaterial3D.new()
        lamp_mat.albedo_color = Color("#fff1c2")
        lamp_mat.emission_enabled = true
        lamp_mat.emission = Color("#fff0bf")
        lamp_mat.emission_energy_multiplier = 1.4
        headlamp.material_override = lamp_mat
        car.add_child(headlamp)

        var headlight := OmniLight3D.new()
        headlight.position = Vector3(side * 0.62, 0.18, -1.95)
        headlight.light_color = Color("#ffe7b3")
        headlight.light_energy = 0.75
        headlight.omni_range = 22.0
        headlight.shadow_enabled = false
        car.add_child(headlight)

        var tail := MeshInstance3D.new()
        var tail_mesh := BoxMesh.new()
        tail_mesh.size = Vector3(0.34, 0.22, 0.08)
        tail.mesh = tail_mesh
        tail.position = Vector3(side * 0.66, 0.2, 1.94)
        var tail_mat := StandardMaterial3D.new()
        tail_mat.albedo_color = Color("#8d1717")
        tail_mat.emission_enabled = true
        tail_mat.emission = Color("#9e0909")
        tail_mat.emission_energy_multiplier = 0.7
        tail.material_override = tail_mat
        car.add_child(tail)
        brake_lights.append(tail)

    # Nepal-style registration plates on both ends of the vehicle.
    _add_nepal_plate(Vector3(0, 0.02, -2.035), PI)
    _add_nepal_plate(Vector3(0, 0.02, 2.035), 0.0)

func _add_nepal_plate(at: Vector3, facing: float) -> void:
    var plate := MeshInstance3D.new()
    var plate_mesh := BoxMesh.new()
    plate_mesh.size = Vector3(1.12, 0.27, 0.045)
    plate.mesh = plate_mesh
    plate.position = at
    var plate_material := StandardMaterial3D.new()
    plate_material.albedo_color = Color("#f4f1df")
    plate_material.metallic = 0.12
    plate_material.roughness = 0.48
    plate.material_override = plate_material
    car.add_child(plate)

    var registration := Label3D.new()
    registration.text = "को १-०१-००१ च १२३४"
    registration.font_size = 30
    registration.pixel_size = 0.0038
    registration.position = at + Vector3(0, 0, -0.027 if facing == PI else 0.027)
    registration.rotation.y = facing
    registration.modulate = Color("#17212a")
    registration.outline_size = 3
    registration.outline_modulate = Color("#ffffff")
    registration.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    registration.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    car.add_child(registration)
    plate_nodes.append(registration)

func _make_audio() -> void:
    # Procedural engine and horn tones avoid bundling unlicensed audio samples.
    var engine_stream := AudioStreamGenerator.new()
    engine_stream.mix_rate = 22050
    engine_stream.buffer_length = 0.18
    engine_player = AudioStreamPlayer3D.new()
    engine_player.stream = engine_stream
    engine_player.volume_db = -8.0
    engine_player.unit_size = 8.0
    car.add_child(engine_player)
    engine_player.play()

    var horn_stream := AudioStreamGenerator.new()
    horn_stream.mix_rate = 22050
    horn_stream.buffer_length = 0.18
    horn_player = AudioStreamPlayer3D.new()
    horn_player.stream = horn_stream
    horn_player.volume_db = -2.0
    horn_player.unit_size = 12.0
    car.add_child(horn_player)

func _set_horn(active: bool) -> void:
    horn_active = active
    if horn_player == null:
        return
    if active and not horn_player.playing:
        horn_player.play()
    elif not active and horn_player.playing:
        horn_player.stop()

func _process(_delta: float) -> void:
    if engine_player != null and engine_player.playing:
        var engine_playback := engine_player.get_stream_playback() as AudioStreamGeneratorPlayback
        if engine_playback != null:
            var engine_frames := engine_playback.get_frames_available()
            var engine_buffer := PackedVector2Array()
            engine_buffer.resize(engine_frames)
            var engine_frequency := 48.0 + absf(speed) * 4.2
            for i in range(engine_frames):
                var sample := sin(engine_phase) * 0.105 + sin(engine_phase * 2.0) * 0.035 + sin(engine_phase * 3.0) * 0.012
                engine_buffer[i] = Vector2(sample, sample)
                engine_phase = fposmod(engine_phase + TAU * engine_frequency / 22050.0, TAU)
            engine_playback.push_buffer(engine_buffer)
    if horn_active and horn_player != null and horn_player.playing:
        var horn_playback := horn_player.get_stream_playback() as AudioStreamGeneratorPlayback
        if horn_playback != null:
            var horn_frames := horn_playback.get_frames_available()
            var horn_buffer := PackedVector2Array()
            horn_buffer.resize(horn_frames)
            for i in range(horn_frames):
                var sample := (sin(horn_phase) * 0.12 + sin(horn_phase * 1.26) * 0.08) * 0.72
                horn_buffer[i] = Vector2(sample, sample)
                horn_phase = fposmod(horn_phase + TAU * 440.0 / 22050.0, TAU)
            horn_playback.push_buffer(horn_buffer)

func _make_camera() -> void:
    camera = Camera3D.new()
    camera.position = car.position + Vector3(0, 6.4, 10.5)
    camera.current = true
    camera.fov = 72.0
    add_child(camera)
    camera.look_at(car.position + Vector3(0, 0.7, -5.0), Vector3.UP)

func _make_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    hud = Label.new()
    hud.position = Vector2(22, 18)
    hud.add_theme_font_size_override("font_size", 22)
    hud.add_theme_color_override("font_color", Color("#ffe0a0"))
    layer.add_child(hud)
    var hint := Label.new()
    hint.text = "W / ↑ ACCELERATE     S / ↓ BRAKE / REVERSE     A D / ← → STEER"
    hint.position = Vector2(22, 72)
    hint.add_theme_font_size_override("font_size", 14)
    hint.add_theme_color_override("font_color", Color.WHITE)
    layer.add_child(hint)

    # Large, press-and-hold touch controls for mobile driving.
    _touch_button(layer, "◀", Vector2(22, -112), "left", false)
    _touch_button(layer, "▶", Vector2(116, -112), "right", false)
    _touch_button(layer, "BRAKE", Vector2(-224, -112), "brake", true)
    _touch_button(layer, "ACCEL", Vector2(-112, -112), "go", true)

    gyro_button = Button.new()
    gyro_button.text = "GYRO: OFF"
    gyro_button.toggle_mode = true
    gyro_button.custom_minimum_size = Vector2(116, 54)
    gyro_button.anchor_left = 1.0
    gyro_button.anchor_right = 1.0
    gyro_button.position = Vector2(-136, 22)
    gyro_button.focus_mode = Control.FOCUS_NONE
    gyro_button.add_theme_font_size_override("font_size", 16)
    gyro_button.toggled.connect(_set_gyro_enabled)
    layer.add_child(gyro_button)
    gyro_button.visible = OS.has_feature("mobile")

    # A visible steering-wheel indicator rotates with the steering input.
    steering_visual = Button.new()
    steering_visual.text = "◉"
    steering_visual.custom_minimum_size = Vector2(112, 112)
    steering_visual.position = Vector2(22, -250)
    steering_visual.anchor_top = 1.0
    steering_visual.anchor_bottom = 1.0
    steering_visual.focus_mode = Control.FOCUS_NONE
    steering_visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
    steering_visual.add_theme_font_size_override("font_size", 66)
    steering_visual.add_theme_color_override("font_color", Color("#f2d7a0"))
    steering_visual.add_theme_color_override("font_hover_color", Color("#f2d7a0"))
    layer.add_child(steering_visual)

    camera_button = Button.new()
    camera_button.text = "CAMERA"
    camera_button.custom_minimum_size = Vector2(116, 48)
    camera_button.anchor_left = 1.0
    camera_button.anchor_right = 1.0
    camera_button.position = Vector2(-136, 84)
    camera_button.focus_mode = Control.FOCUS_NONE
    camera_button.pressed.connect(_toggle_camera)
    layer.add_child(camera_button)
    camera_button.visible = OS.has_feature("mobile")

    environment_profile = OptionButton.new()
    environment_profile.add_item("GRAPHICS: LOW", 0)
    environment_profile.add_item("GRAPHICS: MEDIUM", 1)
    environment_profile.add_item("GRAPHICS: HIGH", 2)
    environment_profile.add_item("GRAPHICS: ULTRA", 3)
    environment_profile.selected = 1 if OS.has_feature("mobile") else 2
    environment_profile.anchor_left = 1.0
    environment_profile.anchor_right = 1.0
    environment_profile.position = Vector2(-184, 146)
    environment_profile.custom_minimum_size = Vector2(164, 42)
    environment_profile.focus_mode = Control.FOCUS_NONE
    environment_profile.item_selected.connect(_apply_graphics_preset)
    layer.add_child(environment_profile)
    _apply_graphics_preset(environment_profile.selected)

    horn_button = Button.new()
    horn_button.text = "HORN"
    horn_button.custom_minimum_size = Vector2(104, 58)
    horn_button.anchor_left = 1.0
    horn_button.anchor_right = 1.0
    horn_button.anchor_top = 1.0
    horn_button.anchor_bottom = 1.0
    horn_button.position = Vector2(-112, -198)
    horn_button.focus_mode = Control.FOCUS_NONE
    horn_button.button_down.connect(func(): _set_horn(true))
    horn_button.button_up.connect(func(): _set_horn(false))
    layer.add_child(horn_button)

    time_button = Button.new()
    time_button.text = "TIME: DAY"
    time_button.custom_minimum_size = Vector2(116, 44)
    time_button.anchor_left = 1.0
    time_button.anchor_right = 1.0
    time_button.position = Vector2(-136, 202)
    time_button.focus_mode = Control.FOCUS_NONE
    time_button.pressed.connect(_toggle_time_of_day)
    layer.add_child(time_button)

    weather_button = Button.new()
    weather_button.text = "WEATHER: CLEAR"
    weather_button.custom_minimum_size = Vector2(150, 44)
    weather_button.anchor_left = 1.0
    weather_button.anchor_right = 1.0
    weather_button.position = Vector2(-170, 252)
    weather_button.focus_mode = Control.FOCUS_NONE
    weather_button.pressed.connect(_toggle_weather)
    layer.add_child(weather_button)
    _make_rain_system()

func _apply_graphics_preset(index: int) -> void:
    if world_environment == null or sun_light == null:
        return
    var preset := mini(index, 2) if OS.has_feature("mobile") else clampi(index, 0, 3)
    var env := world_environment.environment
    env.glow_enabled = preset >= 2 and not OS.has_feature("mobile")
    env.ssao_enabled = preset >= 2 and not OS.has_feature("mobile")
    sun_light.shadow_enabled = preset >= 1
    if preset == 0:
        sun_light.light_energy = 1.0
        env.ambient_light_energy = 0.85
        env.fog_density = 0.0012
    elif preset == 1:
        sun_light.light_energy = 1.15
        env.ambient_light_energy = 1.0
        env.fog_density = 0.0015
    else:
        sun_light.light_energy = 1.35
        env.ambient_light_energy = 1.05
        env.fog_density = 0.0018
    if preset == 3:
        env.glow_enabled = true
        env.ssao_enabled = true
        sun_light.directional_shadow_max_distance = 240.0
    elif not OS.has_feature("mobile"):
        sun_light.directional_shadow_max_distance = 180.0
    if environment_profile != null and environment_profile.selected != preset:
        environment_profile.select(preset)

func _toggle_camera() -> void:
    camera_mode = 1 - camera_mode
    if camera_button != null:
        camera_button.text = "CHASE VIEW" if camera_mode == 1 else "COCKPIT VIEW"

func _toggle_time_of_day() -> void:
    night_mode = not night_mode
    if night_mode:
        sun_light.light_energy = 0.18
        sun_light.rotation_degrees = Vector3(-12, -48, 0)
        world_environment.environment.ambient_light_color = Color("#26384e")
        world_environment.environment.ambient_light_energy = 0.38
        world_environment.environment.fog_light_color = Color("#344657")
        sky_material.sky_top_color = Color("#07152c")
        sky_material.sky_horizon_color = Color("#34465a")
        sky_material.ground_bottom_color = Color("#111b1c")
        sky_material.ground_horizon_color = Color("#263a3c")
        if time_button != null:
            time_button.text = "TIME: NIGHT"
    else:
        sun_light.light_energy = 1.15 if OS.has_feature("mobile") else 1.35
        sun_light.rotation_degrees = Vector3(-42, -32, 0)
        world_environment.environment.ambient_light_color = Color(0.62, 0.69, 0.72)
        world_environment.environment.ambient_light_energy = 1.0 if OS.has_feature("mobile") else 0.82
        world_environment.environment.fog_light_color = Color("#aab8ad")
        sky_material.sky_top_color = Color("#35658a")
        sky_material.sky_horizon_color = Color("#b8c8c2")
        sky_material.ground_bottom_color = Color("#263b32")
        sky_material.ground_horizon_color = Color("#7d8b79")
        if time_button != null:
            time_button.text = "TIME: DAY"

func _make_rain_system() -> void:
    rain_particles = GPUParticles3D.new()
    rain_particles.amount = 900
    rain_particles.lifetime = 1.35
    rain_particles.preprocess = 0.8
    rain_particles.emitting = false
    rain_particles.local_coords = false
    var process := ParticleProcessMaterial.new()
    process.direction = Vector3(0.0, -1.0, 0.0)
    process.spread = 5.0
    process.gravity = Vector3(0.0, -20.0, 0.0)
    process.initial_velocity_min = 20.0
    process.initial_velocity_max = 27.0
    process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
    process.emission_box_extents = Vector3(34.0, 12.0, 34.0)
    rain_particles.process_material = process
    var rain_drop := QuadMesh.new()
    rain_drop.size = Vector2(0.025, 0.52)
    var rain_material := StandardMaterial3D.new()
    rain_material.albedo_color = Color(0.62, 0.76, 0.88, 0.62)
    rain_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    rain_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    rain_drop.material = rain_material
    rain_particles.draw_pass_1 = rain_drop
    add_child(rain_particles)

func _toggle_weather() -> void:
    rain_enabled = not rain_enabled
    if rain_particles != null:
        rain_particles.emitting = rain_enabled
    var env := world_environment.environment
    if rain_enabled:
        env.fog_density = 0.0038 if OS.has_feature("mobile") else 0.0045
        env.fog_light_color = Color("#687d88")
        sun_light.light_energy = 0.58 if not night_mode else 0.10
        if weather_button != null:
            weather_button.text = "WEATHER: RAIN"
    else:
        env.fog_density = 0.0015 if OS.has_feature("mobile") else 0.0018
        env.fog_light_color = Color("#aab8ad") if not night_mode else Color("#344657")
        sun_light.light_energy = (1.15 if OS.has_feature("mobile") else 1.35) if not night_mode else 0.18
        if weather_button != null:
            weather_button.text = "WEATHER: CLEAR"

func _touch_button(layer: CanvasLayer, caption: String, offset: Vector2, action: String, right_side: bool) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(94, 72) if action == "left" or action == "right" else Vector2(104, 72)
    button.anchor_left = 1.0 if right_side else 0.0
    button.anchor_right = button.anchor_left
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.position = offset
    button.focus_mode = Control.FOCUS_NONE
    button.add_theme_font_size_override("font_size", 17)
    button.button_down.connect(func(): _set_touch(action, true))
    button.button_up.connect(func(): _set_touch(action, false))
    layer.add_child(button)

func _set_touch(action: String, pressed: bool) -> void:
    match action:
        "left": touch_left = pressed
        "right": touch_right = pressed
        "go": touch_accel = pressed
        "brake": touch_brake = pressed

func _set_gyro_enabled(enabled: bool) -> void:
    gyro_enabled = enabled
    gyro_center = Input.get_gravity().x
    if gyro_button != null:
        gyro_button.text = "GYRO: ON" if enabled else "GYRO: OFF"

func _update_traffic(delta: float) -> void:
    for i in range(traffic_vehicles.size()):
        var traffic := traffic_vehicles[i]
        var lane := traffic_lanes[i]
        var z := traffic.global_position.z
        if z < -790.0:
            z = -65.0 - float(i) * 24.0
            traffic.global_position.z = z
        var yaw := _road_yaw(z)
        traffic.rotation.y = yaw
        var forward := Vector3(-sin(yaw), 0.0, -cos(yaw))
        traffic.move_and_collide(forward * traffic_speeds[i] * delta)
        var target_x := _road_x(traffic.global_position.z) + lane
        traffic.global_position.x = lerpf(traffic.global_position.x, target_x, minf(delta * 3.0, 1.0))

func _physics_process(delta: float) -> void:
    _update_traffic(delta)
    if rain_particles != null and car != null:
        rain_particles.global_position = car.global_position + Vector3(0.0, 11.0, 0.0)
    var accelerating := Input.is_action_pressed("accelerate") or touch_accel
    var braking := Input.is_action_pressed("brake") or touch_brake
    var left := Input.is_action_pressed("steer_left") or touch_left
    var right := Input.is_action_pressed("steer_right") or touch_right
    var road_offset := absf(car.global_position.x - _road_x(car.global_position.z))
    var on_road := road_offset <= ROAD_WIDTH * 0.58
    speed = -car.linear_velocity.dot(car.global_transform.basis.z)

    var steer_input := float(right) - float(left)
    if gyro_enabled and OS.has_feature("mobile"):
        var tilt := Input.get_gravity().x - gyro_center
        var tilt_value := 0.0 if absf(tilt) < 0.10 else clampf(tilt * 0.24, -1.0, 1.0)
        steer_input = tilt_value
        if left or right:
            steer_input = float(right) - float(left)
    steering = move_toward(steering, steer_input, 2.8 * delta)
    if steering_visual != null:
        steering_visual.rotation = -steering * 0.72
    car.steering = -steering * MAX_STEERING_ANGLE * clampf(absf(speed) / 8.0, 0.18, 1.0)

    # Engine, brake and reverse forces are applied through the vehicle physics body.
    car.engine_force = 0.0
    car.brake = 0.0
    if fuel > 0.0:
        if accelerating:
            if speed < -0.8:
                car.brake = BRAKE_FORCE
            else:
                car.engine_force = ENGINE_FORCE if on_road else ENGINE_FORCE * 0.62
        elif braking:
            if speed > 0.8:
                car.brake = BRAKE_FORCE
            else:
                car.engine_force = -REVERSE_FORCE
    elif absf(speed) > 0.1:
        car.brake = BRAKE_FORCE * 0.7

    # Surface friction changes tyre slip behaviour between asphalt and loose ground.
    var surface_grip := 1.65 if on_road else 0.72
    for wheel in wheel_nodes:
        wheel.wheel_friction_slip = surface_grip


    distance += absf(speed) * delta
    fuel = maxf(fuel - absf(speed) * delta * 0.0008, 0.0)
    if not mission_complete and car.global_position.z <= checkpoint_z:
        checkpoint_index += 1
        checkpoint_z -= 160.0
        if checkpoint_index >= checkpoint_gates.size():
            mission_complete = true
    speed = -car.linear_velocity.dot(car.global_transform.basis.z)
    for lamp in brake_lights:
        lamp.visible = true
        var lamp_material := lamp.material_override as StandardMaterial3D
        if lamp_material != null:
            lamp_material.emission_energy_multiplier = 2.2 if braking else 0.45

    var target: Vector3
    if camera_mode == 0:
        target = car.global_position + car.global_transform.basis * Vector3(0, 6.2, 10.5)
        camera.fov = lerpf(camera.fov, 72.0, minf(delta * 3.0, 1.0))
        camera.global_position = camera.global_position.lerp(target, minf(5.0 * delta, 1.0))
        camera.look_at(car.global_position + Vector3(0, 0.7, -5.0), Vector3.UP)
    else:
        target = car.global_position + car.global_transform.basis * Vector3(0, 1.42, -0.18)
        camera.fov = lerpf(camera.fov, 82.0, minf(delta * 3.0, 1.0))
        camera.global_position = camera.global_position.lerp(target, minf(8.0 * delta, 1.0))
        camera.look_at(car.global_position + car.global_transform.basis * Vector3(0, 1.35, -12.0), Vector3.UP)
    var surface := "PAVED ROAD" if on_road else "SLOW DOWN • OFF ROAD"
    hud.text = "NEPAL JUNGLE DRIVE  |  MADE IN NEPAL 🇳🇵\nSPEED  %03d km/h     DISTANCE  %.2f km     %s" % [int(absf(speed) * 3.6), distance / 1000.0, surface]
