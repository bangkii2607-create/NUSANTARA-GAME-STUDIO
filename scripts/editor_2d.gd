extends Control

const BG := Color("#111827")
const PANEL := Color("#1f2d43")
const ACCENT := Color("#19b6a2")
var strokes: Array[PackedVector2Array] = []
var current_stroke := PackedVector2Array()
var drawing := false
var grid_enabled := true
var canvas: Control

func _ready() -> void:
    _build()

func _build() -> void:
    var bg := ColorRect.new()
    bg.color = BG
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)

    var layout := VBoxContainer.new()
    layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layout.add_theme_constant_override("separation", 8)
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
    title.text = "  2D WORKSPACE"
    title.add_theme_color_override("font_color", Color.WHITE)
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(title)

    var tools := HBoxContainer.new()
    layout.add_child(tools)
    _add_tool_button(tools, "CLEAR", _clear_canvas)
    _add_tool_button(tools, "UNDO", _undo)
    _add_tool_button(tools, "GRID", _toggle_grid)

    canvas = Control.new()
    canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
    canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    canvas.custom_minimum_size = Vector2(0, 400)
    canvas.mouse_filter = Control.MOUSE_FILTER_STOP
    canvas.draw.connect(_draw_canvas)
    canvas.gui_input.connect(_on_canvas_input)
    layout.add_child(canvas)

    var hint := Label.new()
    hint.text = "Draw with your finger or mouse. Use UNDO or CLEAR to edit."
    hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    hint.add_theme_color_override("font_color", Color("#a9b7ca"))
    layout.add_child(hint)

func _add_tool_button(parent: HBoxContainer, caption: String, action: Callable) -> void:
    var button := Button.new()
    button.text = caption
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.pressed.connect(action)
    parent.add_child(button)

func _on_canvas_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        drawing = event.pressed
        if drawing:
            current_stroke = PackedVector2Array([event.position])
        elif current_stroke.size() > 1:
            strokes.append(current_stroke)
            current_stroke = PackedVector2Array()
        canvas.queue_redraw()
    elif event is InputEventMouseMotion and drawing:
        current_stroke.append(event.position)
        canvas.queue_redraw()
    elif event is InputEventScreenTouch:
        drawing = event.pressed
        if drawing:
            current_stroke = PackedVector2Array([event.position])
        elif current_stroke.size() > 1:
            strokes.append(current_stroke)
            current_stroke = PackedVector2Array()
        canvas.queue_redraw()
    elif event is InputEventScreenDrag and drawing:
        current_stroke.append(event.position)
        canvas.queue_redraw()

func _draw_canvas() -> void:
    var rect := Rect2(Vector2.ZERO, canvas.size)
    canvas.draw_rect(rect, Color("#f4f1e8"), true)
    if grid_enabled:
        var step := 32.0
        for x in range(0, int(canvas.size.x), int(step)):
            canvas.draw_line(Vector2(x, 0), Vector2(x, canvas.size.y), Color(0.75, 0.77, 0.78, 0.35), 1.0)
        for y in range(0, int(canvas.size.y), int(step)):
            canvas.draw_line(Vector2(0, y), Vector2(canvas.size.x, y), Color(0.75, 0.77, 0.78, 0.35), 1.0)
    for stroke in strokes:
        if stroke.size() > 1:
            canvas.draw_polyline(stroke, Color("#17243a"), 4.0, true)
    if current_stroke.size() > 1:
        canvas.draw_polyline(current_stroke, ACCENT, 4.0, true)

func _clear_canvas() -> void:
    strokes.clear()
    current_stroke = PackedVector2Array()
    canvas.queue_redraw()

func _undo() -> void:
    if not strokes.is_empty():
        strokes.pop_back()
    canvas.queue_redraw()

func _toggle_grid() -> void:
    grid_enabled = not grid_enabled
    canvas.queue_redraw()
