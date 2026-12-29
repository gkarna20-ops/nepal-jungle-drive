extends SceneTree

func _initialize() -> void:
    call_deferred("_run_checks")

func _run_checks() -> void:
    var packed := load("res://scenes/main.tscn") as PackedScene
    if packed == null:
        _fail("Main scene could not be loaded.")
        return

    var scene := packed.instantiate()
    root.add_child(scene)
    await process_frame
    await process_frame

    if scene.get("car") == null or not (scene.get("car") is VehicleBody3D):
        _fail("Suspension-enabled VehicleBody3D is missing or has the wrong type.")
        return
    if scene.get("camera") == null or not (scene.get("camera") is Camera3D):
        _fail("Follow camera is missing.")
        return
    if scene.get("hud") == null or not (scene.get("hud") is Label):
        _fail("Gameplay HUD is missing.")
        return
    if scene.get("gyro_button") == null or not (scene.get("gyro_button") is Button):
        _fail("Gyroscope steering toggle is missing.")
        return
    if scene.get("camera_button") == null or not (scene.get("camera_button") is Button):
        _fail("Camera view toggle is missing.")
        return
    if scene.get("wheel_nodes") == null or scene.get("wheel_nodes").size() != 4:
        _fail("Four suspension wheel nodes are required.")
        return
    for wheel in scene.get("wheel_nodes"):
        if not (wheel is VehicleWheel3D):
            _fail("A vehicle wheel is not a physics suspension wheel.")
            return
    if not scene.get("wheel_nodes")[0].use_as_steering or not scene.get("wheel_nodes")[0].use_as_traction:
        _fail("Front steering and traction configuration is missing.")
        return
    if scene.get("plate_nodes") == null or scene.get("plate_nodes").size() != 2:
        _fail("Nepali registration plates are missing from the vehicle.")
        return
    if scene.get("steering_visual") == null or not (scene.get("steering_visual") is Button):
        _fail("Steering wheel feedback indicator is missing.")
        return
    if scene.get("touch_accel") == null or scene.get("touch_brake") == null:
        _fail("Touch accelerator or brake state is missing.")
        return
    if scene.get("checkpoint_gates") == null or scene.get("checkpoint_gates").size() != 4:
        _fail("Route checkpoint gates are missing.")
        return
    if float(scene.get("fuel")) < 99.0 or scene.get("mission_complete") == null:
        _fail("Fuel and mission progression systems are missing.")
        return

    if scene.get("roadside_barriers") == null or scene.get("roadside_barriers").size() != 24:
        _fail("Mountain-road safety barriers are missing.")
        return

    if scene.get("roadside_barriers") == null or scene.get("roadside_barriers").size() != 24:
        _fail("Mountain-road safety barriers are missing.")
        return
    if scene.get("traffic_vehicles") == null or scene.get("traffic_vehicles").size() != 4:
        _fail("AI traffic vehicles are missing.")
        return
    if scene.get("river_surface") == null or scene.get("bridge_body") == null:
        _fail("River crossing and drivable bridge are missing.")
        return
    if scene.get("engine_player") == null or scene.get("horn_player") == null:
        _fail("Engine and horn audio generators are missing.")
        return
    if scene.get("horn_button") == null or not (scene.get("horn_button") is Button):
        _fail("Horn control is missing.")
        return

    if scene.get_child_count() < 10:
        _fail("Procedural mountain environment did not initialize.")
        return

    var mesh_count := _count_meshes(scene)
    if mesh_count < 200:
        _fail("Expected environment geometry was not created; mesh count: %d" % mesh_count)
        return

    var viewport_size := root.get_visible_rect().size
    if viewport_size.x < 640 or viewport_size.y < 360:
        _fail("Viewport size is unexpectedly small: %s" % viewport_size)
        return

    print("VISUAL STRUCTURE CHECK PASSED: %d meshes, vehicle, follow camera, HUD, viewport %s" % [mesh_count, viewport_size])
    quit(0)

func _count_meshes(node: Node) -> int:
    var total := 1 if node is MeshInstance3D else 0
    for child in node.get_children():
        total += _count_meshes(child)
    return total

func _fail(message: String) -> void:
    push_error("VISUAL CHECK FAILED: " + message)
    quit(1)
