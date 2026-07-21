extends SceneTree


func _init() -> void:
	var library_script = load("res://scripts/ds5_haptic_library.gd")
	_assert(library_script != null, "haptic library script must load")
	var library = Reference.new()
	library.set_script(library_script)
	_assert(library.has_method("get_pattern"), "haptic library API missing")
	for pattern_name in ["menu_tick", "medium_impact", "heavy_impact", "crowd_impact", "kill_impact", "burst_fire", "flame", "landing", "charge_tension", "thrust_release", "sweep_release"]:
		var pattern = library.get_pattern(pattern_name)
		_assert(pattern.amplitude is PoolVector2Array, pattern_name + " amplitude must be PoolVector2Array")
		_assert(pattern.frequency is PoolVector2Array, pattern_name + " frequency must be PoolVector2Array")
		_assert(pattern.amplitude.size() >= 2, pattern_name + " amplitude envelope is too short")
		_assert(pattern.amplitude[0].x <= pattern.amplitude[pattern.amplitude.size() - 1].x, pattern_name + " time order is invalid")
	_assert(library.get_pattern("burst_fire").amplitude[-1].x < 0.11, "burst-fire tail must stay below the weapon overlap budget")
	_assert(library.get_pattern("heavy_impact").amplitude[-1].x < 0.35, "heavy-impact tail must stay responsive")
	print("DS5 haptic library tests passed")
	quit(0)


func _assert(condition: bool, message: String) -> void:
	assert(condition, message)
