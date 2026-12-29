extends Control

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var background := ColorRect.new()
    background.color = Color("#07131b")
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(background)
    var stack := VBoxContainer.new()
    stack.set_anchors_preset(Control.PRESET_CENTER)
    stack.position = Vector2(-330, -205)
    stack.size = Vector2(660, 410)
    stack.alignment = BoxContainer.ALIGNMENT_CENTER
    stack.add_theme_constant_override("separation", 16)
    add_child(stack)
    var logo := TextureRect.new()
    logo.custom_minimum_size = Vector2(150, 150)
    logo.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
    logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    logo.texture = load("res://assets/nepal_jungle_drive_logo.svg")
    stack.add_child(logo)
    var title := Label.new()
    title.text = "NEPAL JUNGLE DRIVE"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 38)
    title.add_theme_color_override("font_color", Color("#f1cd77"))
    stack.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "HIMALAYAN ROADS • JUNGLE • ADVENTURE"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 16)
    stack.add_child(subtitle)
    var credit := Label.new()
    credit.text = "MADE IN NEPAL 🇳🇵   |   DEVELOPER: GANESH KARNA"
    credit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    credit.add_theme_color_override("font_color", Color("#f1cd77"))
    stack.add_child(credit)
    var progress := ProgressBar.new()
    progress.custom_minimum_size = Vector2(470, 18)
    progress.show_percentage = false
    stack.add_child(progress)
    var message := Label.new()
    message.text = "Preparing the mountain route..."
    message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    stack.add_child(message)
    logo.modulate.a = 0.0
    logo.scale = Vector2(0.78, 0.78)
    var tween := create_tween().set_parallel(true)
    tween.tween_property(logo, "modulate:a", 1.0, 0.9)
    tween.tween_property(logo, "scale", Vector2.ONE, 1.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    var bar_tween := create_tween()
    bar_tween.tween_property(progress, "value", 100.0, 2.4)
    await bar_tween.finished
    await get_tree().create_timer(0.25).timeout
    get_tree().change_scene_to_file("res://scenes/main.tscn")
