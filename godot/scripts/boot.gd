extends Control

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var bg := ColorRect.new()
    bg.color = Color("#08131b")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var panel := VBoxContainer.new()
    panel.set_anchors_preset(Control.PRESET_CENTER)
    panel.position = Vector2(-320, -180)
    panel.size = Vector2(640, 360)
    panel.alignment = BoxContainer.ALIGNMENT_CENTER
    panel.add_theme_constant_override("separation", 18)
    add_child(panel)
    var title := Label.new()
    title.text = "NEPAL JUNGLE DRIVE"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 42)
    title.add_theme_color_override("font_color", Color("#e8bd60"))
    panel.add_child(title)
    var tagline := Label.new()
    tagline.text = "REALISTIC NEPAL DRIVING EXPERIENCE"
    tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    tagline.add_theme_font_size_override("font_size", 18)
    panel.add_child(tagline)
    var country := Label.new()
    country.text = "MADE IN NEPAL  |  DEVELOPER: GANESH KARNA"
    country.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    country.add_theme_color_override("font_color", Color("#e8bd60"))
    panel.add_child(country)
    var progress := ProgressBar.new()
    progress.custom_minimum_size = Vector2(480, 20)
    progress.show_percentage = false
    panel.add_child(progress)
    var status := Label.new()
    status.text = "Preparing the Himalayan roads..."
    status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    panel.add_child(status)
    var tween := create_tween()
    tween.tween_property(progress, "value", 100.0, 1.8)
    await tween.finished
    get_tree().change_scene_to_file("res://scenes/main.tscn")
