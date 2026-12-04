extends CanvasLayer
var objective: Label
var stats: Label
var prompt: Label
var toast_label: Label
var title_label: Label
var card: PanelContainer
var card_text: Label
var card_button: Button
var action: Callable
var sound: AudioStreamPlayer
var toast_left: float = 0.0
var font: Font = preload("res://assets/korean_font.tres")

func _ready() -> void:
    layer = 10
    sound = AudioStreamPlayer.new()
    add_child(sound)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)
    move_child(root,0)
    var theme := Theme.new()
    theme.default_font = font
    theme.default_font_size = 20
    root.theme = theme
    title_label = label(root, Vector2(32,24), Vector2(700,32), 18, Color("8fe4d5"))
    objective = label(root, Vector2(32,62), Vector2(950,78), 25, Color("f2ead7"))
    stats = label(root, Vector2(32,144), Vector2(900,36), 18, Color("b8cbd0"))
    prompt = label(root, Vector2(290,690), Vector2(700,50), 23, Color("ffe0a0"))
    prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    toast_label = label(root, Vector2(230,612), Vector2(820,65), 21, Color("faf4dd"))
    toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    var help := label(root, Vector2(32,760), Vector2(1210,26), 15, Color("c4d2d5"))
    help.name = "Help"
    card = PanelContainer.new()
    card.position = Vector2(250,200)
    card.size = Vector2(780,390)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.035,0.08,0.105,0.98)
    style.border_color = Color("487b81")
    style.set_border_width_all(2)
    style.set_corner_radius_all(18)
    style.content_margin_left = 38
    style.content_margin_right = 38
    style.content_margin_top = 30
    style.content_margin_bottom = 30
    card.add_theme_stylebox_override("panel", style)
    root.add_child(card)
    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 24)
    card.add_child(box)
    card_text = Label.new()
    card_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    card_text.custom_minimum_size = Vector2(700,230)
    card_text.add_theme_font_size_override("font_size",24)
    box.add_child(card_text)
    card_button = Button.new()
    card_button.custom_minimum_size.y = 58
    card_button.text = "시작하기"
    box.add_child(card_button)
    card_button.pressed.connect(func():
        card.hide()
        if action.is_valid(): action.call())
    card.hide()

func label(parent: Control, pos: Vector2, dims: Vector2, size_: int, tint: Color) -> Label:
    var item := Label.new()
    item.position = pos
    item.size = dims
    item.mouse_filter = Control.MOUSE_FILTER_IGNORE
    item.add_theme_font_size_override("font_size",size_)
    item.add_theme_color_override("font_color",tint)
    item.add_theme_color_override("font_shadow_color",Color(0,0,0,0.9))
    item.add_theme_constant_override("shadow_offset_x",2)
    item.add_theme_constant_override("shadow_offset_y",2)
    parent.add_child(item)
    return item

func help_text(value: String) -> void:
    get_child(0).get_node("Help").text = value

func toast(value: String) -> void:
    toast_label.text = value
    toast_left = 4.5
    sound.stream = preload("res://assets/notice.wav")
    sound.play()

func show_card(value: String, button: String, callback: Callable) -> void:
    card_text.text = value
    card_button.text = button
    action = callback
    card.show()
    card_button.grab_focus()

func _process(delta: float) -> void:
    toast_left -= delta
    if toast_left <= 0.0: toast_label.text = ""
