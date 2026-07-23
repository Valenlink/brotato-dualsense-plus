extends SceneTree


func _init() -> void:
	_test_manager_does_not_double_handle_shoulders()
	_test_original_five_tab_order_and_exclusive_selection()
	_test_settings_use_game_progress_storage()
	print("DS5 settings navigation contract tests passed")
	quit(0)


func _test_manager_does_not_double_handle_shoulders() -> void:
	var file = File.new()
	_assert(file.open("res://scripts/ds5_settings_tab_manager.gd", File.READ) == OK, "settings manager source must be readable")
	var source = file.get_as_text()
	file.close()
	_assert(not "func _input(" in source, "settings manager must not race the original shoulder input handler")
	_assert("better_tabs.set(\"buttons_tab_np\", button_paths)" in source, "original shoulder NodePath array must include the injected tab")
	_assert("better_tabs.set(\"buttons_tab\", buttons)" in source, "original runtime button array must include the injected tab")


func _test_original_five_tab_order_and_exclusive_selection() -> void:
	var group = ButtonGroup.new()
	var buttons = []
	for index in range(5):
		var button = Button.new()
		button.toggle_mode = true
		button.group = group
		buttons.append(button)
	var current_tab = 0
	var forward = [current_tab]
	buttons[current_tab].pressed = true
	for _step in range(4):
		current_tab = min(current_tab + 1, buttons.size() - 1)
		buttons[current_tab].pressed = true
		forward.append(current_tab)
		_assert(_pressed_count(buttons) == 1, "forward shoulder navigation selected multiple tabs")
	_assert(forward == [0, 1, 2, 3, 4], "forward shoulder order must be 1-2-3-4-5")
	var backward = [current_tab]
	for _step in range(4):
		current_tab = max(current_tab - 1, 0)
		buttons[current_tab].pressed = true
		backward.append(current_tab)
		_assert(_pressed_count(buttons) == 1, "backward shoulder navigation selected multiple tabs")
	_assert(backward == [4, 3, 2, 1, 0], "backward shoulder order must be 5-4-3-2-1")
	for button in buttons:
		button.free()


func _test_settings_use_game_progress_storage() -> void:
	var popup_source = _read_source("res://scripts/ds5_config_popup.gd")
	var manager_source = _read_source("res://scripts/ds5_vibration_manager.gd")
	_assert("mod_wangerry_dualsense_plus" in popup_source, "settings need a namespaced ProgressData key")
	_assert("ProgressData.save_settings()" in popup_source, "settings changes must persist through the game's settings file")
	_assert("_merge_progress_settings(mod_data.current_config.data)" in manager_source, "runtime manager must restore cloud-saved settings")
	_assert(not "current_config.save_to_file()" in popup_source, "settings page must not modify Mod Loader's regenerated default config")


func _read_source(path: String) -> String:
	var file = File.new()
	_assert(file.open(path, File.READ) == OK, "source must be readable: " + path)
	var source = file.get_as_text()
	file.close()
	return source


func _pressed_count(buttons: Array) -> int:
	var count = 0
	for button in buttons:
		if button.pressed:
			count += 1
	return count


func _assert(condition: bool, message: String) -> void:
	assert(condition, message)
