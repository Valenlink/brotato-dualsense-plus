extends Node

const MOD_ID = "wangerry-DualSensePlus"
const CONFIG_UI_SCRIPT = "res://mods-unpacked/wangerry-DualSensePlus/scripts/ds5_config_popup.gd"
const CONFIG_TAB_ICON_PATH = "res://ui/menus/global/gameplay_icon.png"
const SETTINGS_POLL_INTERVAL_SECONDS = 0.2

var _settings_menu = null
var _tab_container = null
var _config_controller = null
var _config_root = null
var _last_navigation_warning = ""
var _poll_elapsed = SETTINGS_POLL_INTERVAL_SECONDS


func _ready() -> void:
	pause_mode = Node.PAUSE_MODE_PROCESS
	set_process(true)


func _process(_delta: float) -> void:
	_poll_elapsed += _delta
	if _poll_elapsed < SETTINGS_POLL_INTERVAL_SECONDS:
		return
	_poll_elapsed = 0.0
	_poll_settings_menu()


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
		_sync_tab_navigation(menu_options, tab_container)
		_ensure_config_controller()
		_load_config()
		return

	_ensure_config_controller()
	if _config_root == null or not is_instance_valid(_config_root):
		ModLoaderLog.error("[DS5] Config UI root was not created.", MOD_ID)
		return

	if _config_root.get_parent() != null:
		_config_root.get_parent().remove_child(_config_root)

	var tab = MarginContainer.new()
	tab.name = "DualSensePlus"
	tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tab_container.add_child(tab)

	_sync_tab_navigation(menu_options, tab_container)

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
		_apply_config_button_content(existing, menu_options)
		var existing_audio_button = button_row.get_node_or_null("Audio_but")
		if existing_audio_button != null and existing_audio_button is Button:
			existing.group = existing_audio_button.group
		if not tab_container.is_connected("tab_changed", self, "_on_settings_tab_changed"):
			tab_container.connect("tab_changed", self, "_on_settings_tab_changed")
		return

	var template_button = button_row.get_node_or_null("Accessibility_but")
	if template_button == null:
		ModLoaderLog.warning("[DS5] Can't add config button: template button missing.", MOD_ID)
		return

	# Match Mod Options' integration model: duplicate an original tab button so
	# theme, script, focus sounds, and the original ButtonGroup are preserved.
	# Exclude DUPLICATE_SIGNALS (flag value 1); this button gets its own handler.
	var button = template_button.duplicate(14)
	button.name = "DualSensePlus_but"
	_apply_config_button_content(button, menu_options)
	button.connect("pressed", self, "_on_config_button_pressed")
	var right_spacer = button_row.get_node_or_null("empty_space_right")
	if right_spacer != null and right_spacer.get_index() > 0:
		var insertion_anchor = button_row.get_child(right_spacer.get_index() - 1)
		button_row.add_child_below_node(insertion_anchor, button)
	else:
		button_row.add_child(button)
	var audio_button = button_row.get_node_or_null("Audio_but")
	if audio_button != null and audio_button is Button:
		button.group = audio_button.group
	if not tab_container.is_connected("tab_changed", self, "_on_settings_tab_changed"):
		tab_container.connect("tab_changed", self, "_on_settings_tab_changed")
	_on_settings_tab_changed(tab_container.current_tab)


func _apply_config_button_content(button: Button, menu_options: Node) -> void:
	button.text = _ui_text("震动设置", "Vibration Settings")
	var gameplay_button = menu_options.get_node_or_null("Buttons/HBoxContainer2/Gameplay_but")
	if gameplay_button != null and gameplay_button is Button and gameplay_button.icon != null:
		button.icon = gameplay_button.icon
	else:
		button.icon = load(CONFIG_TAB_ICON_PATH)
	button.expand_icon = true


func _sync_tab_navigation(menu_options: Node, tab_container: TabContainer) -> void:
	var better_tabs = menu_options.get_node_or_null("Buttons")
	var button_row = menu_options.get_node_or_null("Buttons/HBoxContainer2")
	var button = menu_options.get_node_or_null("Buttons/HBoxContainer2/DualSensePlus_but")
	if better_tabs == null or button_row == null or button == null or not (button is Button):
		return

	var button_paths = []
	var buttons = []
	for child in button_row.get_children():
		if child is Button and child.visible and not child.disabled:
			button_paths.append(better_tabs.get_path_to(child))
			buttons.append(child)
	better_tabs.set("buttons_tab_np", button_paths)
	better_tabs.set("buttons_tab", buttons)

	if button_paths.size() != tab_container.get_child_count():
		var warning = "[DS5] Settings navigation count mismatch: " + str(button_paths.size()) \
			+ " buttons, " + str(tab_container.get_child_count()) + " tabs."
		if warning != _last_navigation_warning:
			ModLoaderLog.warning(warning, MOD_ID)
			_last_navigation_warning = warning
	else:
		_last_navigation_warning = ""


func _on_config_button_pressed() -> void:
	if _tab_container == null or not is_instance_valid(_tab_container):
		return
	var config_tab = _tab_container.get_node_or_null("DualSensePlus")
	if config_tab != null:
		_tab_container.current_tab = config_tab.get_index()
		call_deferred("_focus_config_page")


func _on_settings_tab_changed(tab_index: int) -> void:
	if _tab_container == null or not is_instance_valid(_tab_container):
		return
	var config_tab = _tab_container.get_node_or_null("DualSensePlus")
	if config_tab != null and tab_index == config_tab.get_index():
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
	if root.name == "MenuOptions" and root is Control and root.is_visible_in_tree():
		return root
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


func _focus_config_page() -> void:
	if _config_controller != null and is_instance_valid(_config_controller) and _config_controller.has_method("_focus_first_control"):
		_config_controller.call_deferred("_focus_first_control")
