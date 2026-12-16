## Painel admin da versão offline (uso pessoal): abre ao entrar no jogo e dá dinheiro.
## Montado todo em código, sem .tscn. F1 abre/fecha.
class_name AdminPanel extends CanvasLayer

signal money_given(amount: int)

const TOGGLE_KEY := KEY_F1
const MONEY_STEPS: Array[int] = [1000, 10000, 100000, 1000000]
const PANEL_POS := Vector2(24.0, 140.0)
const FONT_SIZE := 30
const BUTTON_HEIGHT := 72.0

var save_manager: SaveManager

var _panel: PanelContainer
var _money_label: Label


func _ready() -> void:
	layer = 100
	_build_ui()


func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and !key.echo and key.keycode == TOGGLE_KEY:
		toggle_panel()
		get_viewport().set_input_as_handled()


func toggle_panel() -> void:
	if _panel.visible:
		close_panel()
	else:
		open_panel()


func open_panel() -> void:
	_refresh_money()
	_panel.show()
	# Em jogo o mouse fica preso à câmera; solta para dar para clicar.
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## Esconde sem mexer no mouse (usado quando o HUD sai de cena).
func hide_panel() -> void:
	_panel.hide()


func close_panel() -> void:
	_panel.hide()
	if !OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.position = PANEL_POS
	_panel.hide()
	add_child(_panel)

	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	_panel.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	margin.add_child(box)

	var title := Label.new()
	title.text = "PAINEL ADMIN"
	title.add_theme_font_size_override("font_size", FONT_SIZE)
	box.add_child(title)

	_money_label = Label.new()
	_money_label.add_theme_font_size_override("font_size", FONT_SIZE)
	box.add_child(_money_label)

	for amount in MONEY_STEPS:
		var btn := Button.new()
		btn.text = "+ %s" % MoneyLabel.format(amount)
		_style_button(btn)
		btn.pressed.connect(_give_money.bind(amount))
		box.add_child(btn)

	var close_btn := Button.new()
	close_btn.text = "Fechar (F1 abre de novo)"
	_style_button(close_btn)
	close_btn.pressed.connect(close_panel)
	box.add_child(close_btn)


func _style_button(btn: Button) -> void:
	btn.custom_minimum_size = Vector2(0.0, BUTTON_HEIGHT)
	btn.add_theme_font_size_override("font_size", FONT_SIZE)


func _give_money(amount: int) -> void:
	var player_def := save_manager.get_player_definition()
	player_def.money += amount
	save_manager.update_save("player_definition", player_def, true, true)
	_refresh_money()
	money_given.emit(amount)


func _refresh_money() -> void:
	_money_label.text = "Dinheiro: %s" % MoneyLabel.format(save_manager.get_player_definition().money)
