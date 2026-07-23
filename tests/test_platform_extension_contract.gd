extends SceneTree


func _init() -> void:
	var source = _read_source("res://mod_main.gd")
	var bus_source = _read_source("res://scripts/ds5_vibration_bus.gd")
	_assert(not "unit_vibration_ext.gd" in source, "no platform may extend the widely inherited Unit base")
	_assert("_connect_unit_damage_signals" in bus_source, "Unit damage must be observed from runtime signals")
	_assert('node.connect("took_damage", self, "_on_unit_took_damage")' in bus_source, "runtime observer must consume exact Unit damage events")
	_assert('node.connect("health_updated", self, "_on_unit_health_updated")' in bus_source, "runtime observer must retain pre-hit health for overkill")
	_assert('_install_extension("extensions/weapon_vibration_ext.gd"' in source, "weapon attack timing must remain event-driven")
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
