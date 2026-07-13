extends Node

const MOD_ID = "wangerry-DualSensePlus"
const CONFIG_UI_SCRIPT = "res://mods-unpacked/wangerry-DualSensePlus/scripts/ds5_config_popup.gd"

var _settings_menu = null
var _tab_container = null
var _config_controller = null
var _config_root = null


func _ready() -> void:
	pause_mode = Node.PAUSE_MODE_PROCESS
	set_process(true)
	set_process_input(true)


func _process(_delta: float) -> void:
	_poll_settings_menu()


func _input(event: InputEvent) -> void:
	if _settings_menu == null or not is_instance_valid(_settings_menu) or not _settings_menu.is_visible_in_tree():
		return
	if _tab_container == null or not is_instance_valid(_tab_container):
		return

	if event.is_action_pressed("ltrigger"):
		var prev_tab = max(_tab_container.current_tab - 1, 0)
		if prev_tab != _tab_container.current_tab:
			_tab_container.current_tab = prev_tab
			get_tree().set_input_as_handled()
	elif event.is_action_pressed("rtrigger"):
		var next_tab = min(_tab_container.current_tab + 1, _tab_container.get_child_count() - 1)
		if next_tab != _tab_container.current_tab:
			_tab_container.current_tab = next_tab
			get_tree().set_input_as_handled()


func _poll_settings_menu() -> void:
	var menu_options = _find_menu_options(get_tree().root if get_tree() != null else null)
	if menu_options == null:
		_settings_menu = null
		_tab_container = null
		return

	if menu_options != _settings_menu:
		_settings_menu = menu_options
		_tab_container = null

	if not is_instance_valid(_settings_menu) or not _settings_menu.is_visible_in_tree():
		return

	_ensure_config_tab(_settings_menu)


func _ensure_config_tab(menu_options: Node) -> void:
	var tab_container = menu_options.get_node_or_null("Buttons/HBoxContainer3/TabContainer")
	if tab_container == null:
		ModLoaderLog.warning("[DS5] Can't add config tab: TabContainer missing.", MOD_ID)
		return

	_tab_container = tab_container
	_ensure_config_button(menu_options, tab_container)

	var existing_tab = tab_container.get_node_or_null("DualSensePlus")
	if existing_tab != null and is_instance_valid(existing_tab):
		_ensure_config_controller()
		_load_config()
		return

	_ensure_config_controller()
	if _config_root == null or not is_instance_valid(_config_root):
		ModLoaderLog.error("[DS5] Config UI root was not created.", MOD_ID)
		return

	if _config_root.get_parent() != null:
		_config_root.get_parent().remove_child(_config_root)

	var tab = ScrollContainer.new()
	tab.name = "DualSensePlus"
	tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tab.scroll_horizontal_enabled = false
	tab.scroll_vertical_enabled = true
	tab_container.add_child(tab)

	tab_container.move_child(tab, tab_container.get_child_count() - 1)

	_config_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_config_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tab.add_child(_config_root)
	_load_config()
	ModLoaderLog.info("[DS5] Config tab injected into settings.", MOD_ID)


func _ensure_config_button(menu_options: Node, tab_container: Control) -> void:
	var button_row = menu_options.get_node_or_null("Buttons/HBoxContainer2")
	if button_row == null:
		ModLoaderLog.warning("[DS5] Can't add config button: button row missing.", MOD_ID)
		return

	var existing = button_row.get_node_or_null("DualSensePlus_but")
	if existing != null and existing is Button:
		return

	var template_button = button_row.get_node_or_null("Accessibility_but")
	if template_button == null:
		ModLoaderLog.warning("[DS5] Can't add config button: template button missing.", MOD_ID)
		return

	var button = Button.new()
	button.name = "DualSensePlus_but"
	button.text = _ui_text("震动设置", "Vibration Settings")
	button.icon = load("res://items/characters/streamer/streamer_gamepad.png")
	button.expand_icon = true
	button.toggle_mode = true
	button.focus_mode = Control.FOCUS_ALL
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_copy_button_visuals(template_button, button)
	button.text = _ui_text("震动设置", "Vibration Settings")
	button.icon = load("res://items/characters/streamer/streamer_gamepad.png")
	button.expand_icon = true
	if button.has_method("set_text"):
		button.set_text(_ui_text("震动设置", "Vibration Settings"))
	button.connect("pressed", self, "_on_config_button_pressed")
	button_row.add_child(button)
	button_row.move_child(button, button_row.get_node("empty_space_right").get_index())
	if not tab_container.is_connected("tab_changed", self, "_on_settings_tab_changed"):
		tab_container.connect("tab_changed", self, "_on_settings_tab_changed")
	_on_settings_tab_changed(tab_container.current_tab)


func _on_config_button_pressed() -> void:
	if _tab_container == null or not is_instance_valid(_tab_container):
		return
	var target = _tab_container.get_child_count() - 1
	if target >= 0:
		_tab_container.current_tab = target
		call_deferred("_focus_config_page")


func _on_settings_tab_changed(tab_index: int) -> void:
	var button_row = _settings_menu.get_node_or_null("Buttons/HBoxContainer2") if _settings_menu != null and is_instance_valid(_settings_menu) else null
	if button_row == null:
		return
	var button = button_row.get_node_or_null("DualSensePlus_but")
	if button == null or not (button is Button):
		return
	button.text = _ui_text("震动设置", "Vibration Settings")
	button.icon = load("res://items/characters/streamer/streamer_gamepad.png")
	button.expand_icon = true
	button.pressed = tab_index == _tab_container.get_child_count() - 1
	if button.pressed:
		call_deferred("_focus_config_page")


func _ensure_config_controller() -> void:
	if _config_controller != null and is_instance_valid(_config_controller):
		return

	var script_res = load(CONFIG_UI_SCRIPT)
	if script_res == null:
		ModLoaderLog.error("[DS5] Failed to load config UI script: " + CONFIG_UI_SCRIPT, MOD_ID)
		return

	_config_controller = script_res.new()
	_config_controller.set("embedded_mode", true)
	if _config_controller.has_method("_build_ui"):
		_config_controller._build_ui()
	if _config_controller.get_child_count() > 0:
		_config_root = _config_controller.get_child(0)
	else:
		_config_root = null


func _load_config() -> void:
	if _config_controller != null and is_instance_valid(_config_controller) and _config_controller.has_method("_load_config_into_ui"):
		_config_controller._load_config_into_ui()


func _find_menu_options(root: Node) -> Node:
	if root == null:
		return null
	var direct = root.get_node_or_null("MenuOptions")
	if direct != null:
		return direct
	for child in root.get_children():
		var found = _find_menu_options(child)
		if found != null:
			return found
	return null


func _ui_text(zh_text: String, en_text: String) -> String:
	return zh_text if _get_ui_language_code() == "zh" else en_text


func _get_ui_language_code() -> String:
	var language = ""
	if ProgressData != null and typeof(ProgressData.settings) == TYPE_DICTIONARY:
		language = str(ProgressData.settings.get("language", ""))
	if language == "":
		language = str(TranslationServer.get_locale())
	language = language.to_lower()
	if language.begins_with("zh"):
		return "zh"
	return "en"


func _copy_button_visuals(source: Control, target: Control) -> void:
	for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
		if source.has_stylebox(style_name):
			target.add_stylebox_override(style_name, source.get_stylebox(style_name).duplicate())
	for color_name in ["font_color", "font_color_hover", "font_color_pressed", "font_color_disabled", "font_color_focus", "font_color_hover_pressed"]:
		if source.has_color(color_name):
			target.add_color_override(color_name, source.get_color(color_name))
	if source.has_font("font"):
		target.add_font_override("font", source.get_font("font"))


func _focus_config_page() -> void:
	if _config_controller != null and is_instance_valid(_config_controller) and _config_controller.has_method("_focus_first_control"):
		_config_controller.call_deferred("_focus_first_control")
