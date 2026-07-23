extends SceneTree

const HELPER_PATH = "res://scripts/ds5_steamdeck_haptics.gd"


class FakeSteam:
	extends Reference
	var calls = []
	var vibration_calls = []
	var handle = 4242
	var connected_handles = [4242]
	var input_type = 15

	func inputInit(_explicit_runframe = false) -> bool:
		return true

	func runFrame(_reserved = true) -> void:
		pass

	func getControllerForGamepadIndex(_index: int) -> int:
		return handle

	func getConnectedControllers() -> Array:
		return connected_handles

	func getInputTypeForHandle(_handle: int) -> int:
		return input_type

	func triggerRepeatedHapticPulse(input_handle: int, pad: int, duration: int, offset: int, repeat_count: int, flags: int) -> void:
		calls.append({
			"handle": input_handle,
			"pad": pad,
			"duration": duration,
			"offset": offset,
			"repeat": repeat_count,
			"flags": flags,
		})

	func triggerVibration(input_handle: int, left: int, right: int) -> void:
		vibration_calls.append([input_handle, left, right])


func _init() -> void:
	var helper_script = load(HELPER_PATH)
	_assert(helper_script != null, "Steam Deck helper must load")
	var helper = Reference.new()
	helper.set_script(helper_script)
	var steam = FakeSteam.new()
	_assert(helper.initialize(steam), "Steam Input pulse API must initialize")

	_assert(helper.play(0, "medium_impact", 1.0, 1.0, 1.0), "balanced impact must play")
	_assert(steam.calls.size() == 2, "balanced impact must address both Deck LRAs")
	_assert(steam.calls[0].pad == 0 and steam.calls[1].pad == 1, "left and right pads must remain distinct")
	_assert(steam.calls[0].duration > 15000 and steam.calls[0].duration <= 60000, "impact pulse duration must stay perceptible and bounded")

	var direction_helper = Reference.new()
	direction_helper.set_script(helper_script)
	var direction_steam = FakeSteam.new()
	_assert(direction_helper.initialize(direction_steam), "directional helper must initialize")
	_assert(direction_helper.play(0, "sweep_release", 1.0, 1.0, 0.02), "directional sweep must play")
	_assert(direction_steam.calls.size() == 1 and direction_steam.calls[0].pad == 0, "hard-left event must not leak into the right LRA")

	steam.calls.clear()
	_assert(helper.play(0, "explosion", 2.2, 1.0, 1.0), "strong explosion must play")
	_assert(steam.calls.size() == 2, "strong explosion must remain bilateral")
	_assert(steam.calls[0].repeat == 4, "high Deck strength may add one bounded impact repeat")
	_assert(steam.calls[0].duration <= 60000, "pulse duration must never exceed Steam's safe ushort range")

	helper.stop(0)
	_assert(steam.vibration_calls == [[4242, 0, 0]], "stop must clear any traditional Steam rumble fallback")

	var fallback_helper = Reference.new()
	fallback_helper.set_script(helper_script)
	var fallback_steam = FakeSteam.new()
	fallback_steam.handle = 0
	fallback_steam.connected_handles = [9191]
	_assert(fallback_helper.initialize(fallback_steam), "single-controller fallback must initialize")
	_assert(fallback_helper.get_handle(3) == 9191, "single Deck handle must survive Godot/Steam index mismatches")

	print("DS5 Steam Deck haptic tests passed")
	quit(0)


func _assert(condition: bool, message: String) -> void:
	if condition:
		return
	push_error("Assertion failed: " + message)
	quit(1)
