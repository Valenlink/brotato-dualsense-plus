extends SceneTree


func _init() -> void:
	var source = _read_source("res://mod_main.gd")
	_assert('if OS.get_name() == "OSX":' in source, "macOS must use the safe Unit-extension path")
	_assert("macOS compatibility mode: Unit hit extension disabled" in source, "macOS fallback must be visible in diagnostics")
	_assert(source.find('if OS.get_name() == "OSX":') < source.find('_install_extension("extensions/unit_vibration_ext.gd"'), "Unit extension must be guarded by the macOS check")
	_assert('_install_extension("extensions/weapon_vibration_ext.gd"' in source, "weapon attack timing must remain event-driven on macOS")
	_assert('_install_extension("extensions/player_ext.gd"' in source, "player damage and landing feedback must remain installed")
	_assert('call_deferred("_ensure_default_config")' in source, "first-launch config activation must wait for the user profile")
	_assert("default_config.save_to_file()" in source, "generated schema defaults must be persisted")
	print("DS5 platform extension contract tests passed")
	quit(0)


func _read_source(path: String) -> String:
	var file = File.new()
	_assert(file.open(path, File.READ) == OK, "source must be readable: " + path)
	var source = file.get_as_text()
	file.close()
	return source


func _assert(condition: bool, message: String) -> void:
	assert(condition, message)
