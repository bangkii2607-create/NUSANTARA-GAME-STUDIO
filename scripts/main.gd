extends Control

const BG := Color("#101827")
const PANEL := Color("#1b2940")
const ACCENT := Color("#19b6a2")
const MUTED := Color("#a9b7ca")

func _ready() -> void:
    _build_ui()

func _build_ui() -> void:
    var bg := ColorRect.new()
    bg.color = BG
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)

    var scroll := ScrollContainer.new()
    scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    scroll.offset_left = 20
    scroll.offset_top = 20
    scroll.offset_right = -20
    scroll.offset_bottom = -20
    add_child(scroll)

    var content := VBoxContainer.new()
    content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    content.add_theme_constant_override("separation", 18)
    scroll.add_child(content)

    var brand := Label.new()
    brand.text = "NUSANTARA"
    brand.add_theme_font_size_override("font_size", 17)
    brand.add_theme_color_override("font_color", ACCENT)
    content.add_child(brand)

    var heading := Label.new()
    heading.text = "GAME STUDIO"
    heading.add_theme_font_size_override("font_size", 32)
    heading.add_theme_color_override("font_color", Color.WHITE)
    content.add_child(heading)

    var subtitle := Label.new()
    subtitle.text = "Create your next world. 2D and 3D tools in one place."
    subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    subtitle.add_theme_color_override("font_color", MUTED)
    content.add_child(subtitle)

    var project_card := _card()
    content.add_child(project_card)
    var project_title := Label.new()
    project_title.text = "MY FIRST PROJECT"
    project_title.add_theme_color_override("font_color", Color.WHITE)
    project_title.add_theme_font_size_override("font_size", 20)
    project_card.add_child(project_title)

    var project_info := Label.new()
    project_info.text = "No project opened yet. Start by choosing a workspace."
    project_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    project_info.add_theme_color_override("font_color", MUTED)
    project_card.add_child(project_info)

    content.add_child(_action_button("CREATE 2D PROJECT", "res://scenes/editor_2d.tscn"))
    content.add_child(_action_button("CREATE 3D PROJECT", "res://scenes/editor_3d.tscn"))

    var section := Label.new()
    section.text = "DEVELOPMENT STATUS"
    section.add_theme_font_size_override("font_size", 17)
    section.add_theme_color_override("font_color", Color.WHITE)
    content.add_child(section)

    var status := _card()
    content.add_child(status)
    var status_text := Label.new()
    status_text.text = "✓ Project scaffold\n✓ Mobile dashboard\n✓ 2D drawing workspace (starter)\n✓ 3D preview workspace (starter)\n○ Android APK/AAB build"
    status_text.add_theme_color_override("font_color", MUTED)
    status_text.add_theme_font_size_override("font_size", 15)
    status.add_child(status_text)

    var note := Label.new()
    note.text = "Starter version — not yet a complete game editor. APK/AAB must be built and tested with the Android export toolchain."
    note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    note.add_theme_color_override("font_color", MUTED)
    content.add_child(note)

func _card() -> PanelContainer:
    var panel := PanelContainer.new()
    var style := StyleBoxFlat.new()
    style.bg_color = PANEL
    style.set_corner_radius_all(14)
    style.content_margin_left = 16
    style.content_margin_right = 16
    style.content_margin_top = 16
    style.content_margin_bottom = 16
    panel.add_theme_stylebox_override("panel", style)
    return panel

func _action_button(caption: String, target_scene: String) -> Button:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(0, 58)
    button.add_theme_font_size_override("font_size", 16)
    button.add_theme_color_override("font_color", Color.WHITE)
    var normal := StyleBoxFlat.new()
    normal.bg_color = ACCENT
    normal.set_corner_radius_all(12)
    button.add_theme_stylebox_override("normal", normal)
    button.pressed.connect(func() -> void:
        var error := get_tree().change_scene_to_file(target_scene)
        if error != OK:
            _show_notice("Could not open workspace. Error code: %s" % error)
    )
    return button

func _show_notice(message: String) -> void:
    var dialog := AcceptDialog.new()
    dialog.dialog_text = message
    dialog.title = "NUSANTARA GAME STUDIO"
    add_child(dialog)
    dialog.popup_centered()
    dialog.confirmed.connect(dialog.queue_free)
    dialog.canceled.connect(dialog.queue_free)
