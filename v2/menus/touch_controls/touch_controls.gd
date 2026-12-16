## Controles de toque da versão Android: botões na tela que viram as ações do jogo.
## Montado todo em código. Usa TouchScreenButton (aceita vários dedos ao mesmo tempo).
class_name TouchControls extends CanvasLayer

signal admin_pressed

const MARGIN := 40.0
const COLOR_IDLE := Color(1, 1, 1, 0.22)
const COLOR_HELD := Color(1, 1, 1, 0.55)
const FONT_SIZE := 34

var _buttons: Array[TouchScreenButton] = []


func _ready() -> void:
	layer = 90
	get_viewport().size_changed.connect(_build)
	_build()


func _build() -> void:
	for btn in _buttons:
		btn.queue_free()
	_buttons.clear()

	var vp := get_viewport().get_visible_rect().size
	var right := vp.x - MARGIN
	var bottom := vp.y - MARGIN

	# Esquerda: virar e inclinar
	_add_button("<", "steer_left", Rect2(MARGIN, bottom - 200.0, 220.0, 200.0))
	_add_button(">", "steer_right", Rect2(MARGIN + 250.0, bottom - 200.0, 220.0, 200.0))
	_add_button("EMPINAR", "lean_back", Rect2(MARGIN, bottom - 360.0, 220.0, 140.0))
	_add_button("INCLINAR", "lean_forward", Rect2(MARGIN + 250.0, bottom - 360.0, 220.0, 140.0))

	# Direita: acelerar e frear
	_add_button("ACELERAR", "throttle_pct", Rect2(right - 300.0, bottom - 340.0, 300.0, 340.0))
	_add_button("FREIO", "brake_front_pct", Rect2(right - 600.0, bottom - 220.0, 280.0, 220.0))
	_add_button("FREIO TRAS.", "brake_rear", Rect2(right - 600.0, bottom - 440.0, 280.0, 200.0))
	_add_button("NITRO", "boost", Rect2(right - 600.0, bottom - 660.0, 280.0, 200.0))
	_add_button("MARCHA +", "gear_up", Rect2(right - 300.0, bottom - 560.0, 300.0, 100.0))
	_add_button("MARCHA -", "gear_down", Rect2(right - 300.0, bottom - 440.0, 300.0, 100.0))

	# Topo: pausar e painel admin
	_add_button("||", "pause", Rect2(right - 160.0, MARGIN, 160.0, 90.0))
	var admin_btn := _add_button("ADM", "", Rect2(right - 340.0, MARGIN, 160.0, 90.0))
	admin_btn.pressed.connect(admin_pressed.emit)


func _add_button(label: String, action: String, rect: Rect2) -> TouchScreenButton:
	var btn := TouchScreenButton.new()
	btn.position = rect.position
	btn.texture_normal = _make_texture(rect.size, COLOR_IDLE)
	btn.texture_pressed = _make_texture(rect.size, COLOR_HELD)
	btn.action = action

	var text := Label.new()
	text.text = label
	text.size = rect.size
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.add_theme_font_size_override("font_size", FONT_SIZE)
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(text)

	add_child(btn)
	_buttons.append(btn)
	return btn


func _make_texture(tex_size: Vector2, color: Color) -> ImageTexture:
	var img := Image.create_empty(int(tex_size.x), int(tex_size.y), false, Image.FORMAT_RGBA8)
	img.fill(color)
	return ImageTexture.create_from_image(img)
