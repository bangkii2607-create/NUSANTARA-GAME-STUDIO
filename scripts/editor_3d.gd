extends Control

const BG := Color("#101827")
var model: MeshInstance3D
var viewport: SubViewport

func _ready() -> void:
    _build()

func _process(delta: float) -> void:
    if is_instance_valid(model):
        model.rotate_y(delta * 0.55)

func _build() -> void:
    var bg := ColorRect.new()
    bg.color = BG
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)

    var layout := VBoxContainer.new()
    layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layout.add_theme_constant_override("separation", 10)
    layout.add_theme_constant_override("margin_left", 12)
    layout.add_theme_constant_override("margin_right", 12)
    layout.add_theme_constant_override("margin_top", 12)
    layout.add_theme_constant_override("margin_bottom", 12)
    add_child(layout)

    var header := HBoxContainer.new()
    layout.add_child(header)
    var back := Button.new()
    back.text = "← HOME"
    back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main.tscn"))
    header.add_child(back)
    var title := Label.new()
    title.text = "  3D WORKSPACE"
    title.add_theme_color_override("font_color", Color.WHITE)
    header.add_child(title)

    var tools := HBoxContainer.new()
    layout.add_child(tools)
    _add_shape_button(tools, "CUBE", BoxMesh.new())
    _add_shape_button(tools, "SPHERE", SphereMesh.new())
    _add_shape_button(tools, "CYLINDER", CylinderMesh.new())

    var container := SubViewportContainer.new()
    container.size_flags_vertical = Control.SIZE_EXPAND_FILL
    container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    container.stretch = true
    layout.add_child(container)

    viewport = SubViewport.new()
    viewport.size = Vector2i(720, 900)
    viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    container.add_child(viewport)

    var world := Node3D.new()
    viewport.add_child(world)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 1.2, 4.2)
    camera.look_at(Vector3.ZERO)
    world.add_child(camera)
    var light := DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-35, -30, 0)
    light.light_energy = 1.4
    world.add_child(light)
    var fill := OmniLight3D.new()
    fill.position = Vector3(2, 2, 2)
    fill.light_energy = 0.7
    world.add_child(fill)
    var floor := MeshInstance3D.new()
    var floor_mesh := PlaneMesh.new()
    floor_mesh.size = Vector2(8, 8)
    floor.mesh = floor_mesh
    floor.position.y = -1.1
    var floor_mat := StandardMaterial3D.new()
    floor_mat.albedo_color = Color("#26364d")
    floor.mesh.surface_set_material(0, floor_mat)
    world.add_child(floor)
    model = MeshInstance3D.new()
    model.mesh = BoxMesh.new()
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color("#19b6a2")
    model.material_override = mat
    world.add_child(model)

    var hint := Label.new()
    hint.text = "Choose a primitive. The preview rotates automatically."
    hint.add_theme_color_override("font_color", Color("#a9b7ca"))
    layout.add_child(hint)

func _add_shape_button(parent: HBoxContainer, caption: String, mesh: Mesh) -> void:
    var button := Button.new()
    button.text = caption
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.pressed.connect(func():
        if is_instance_valid(model):
            model.mesh = mesh
    )
    parent.add_child(button)
