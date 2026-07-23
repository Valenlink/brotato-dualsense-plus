extends SceneTree


func _init() -> void:
	_test_godot_ids_are_translated_before_native_calls()
	_test_native_hid_selection_is_dense_and_bounded()
	print("DS5 native device routing contract tests passed")
	quit(0)


func _test_godot_ids_are_translated_before_native_calls() -> void:
	var source = _read("res://scripts/ds5_vibration_manager.gd")
	_assert("func _get_native_dualsense_id(device_id: int) -> int:" in source, "manager must define a DualSense-only native id mapping")
	_assert("dualsense_device_ids.sort()" in source, "DualSense native ids must be deterministic")
	_assert("return dualsense_device_ids.find(device_id)" in source, "Xbox ids must not create gaps in native DualSense ids")
	_assert("nat.ds5_haptics_open(native_device_id)" in source, "advanced haptics must use the translated native id")
	_assert("nat.ds5_haptics_play(\n\t\tnative_device_id," in source, "haptic playback must use the translated native id")
	_assert("nat.ds5_set_lightbar(native_device_id" in source, "lightbar writes must use the translated native id")
	_assert(not "nat.ds5_haptics_open(device_id)" in source, "raw Godot joypad ids must not reach native haptic open")
	_assert(not "nat.ds5_set_lightbar(pi," in source, "player indices must not reach native lightbar writes")


func _test_native_hid_selection_is_dense_and_bounded() -> void:
	var source = _read("res://gdnative/src/ds5_native.c")
	_assert("did < 0 || did >= DS_MAX_DEV" in source, "native ids must be bounds checked")
	_assert("_open_ds_product(did, DS_PID_EDGE, standard_count)" in source, "Edge devices must participate in the same dense ordering")
	_assert(not "idx != did && did != 0" in source, "device zero must not bypass ordinal selection")


func _read(path: String) -> String:
	var file = File.new()
	_assert(file.open(path, File.READ) == OK, path + " must be readable")
	var source = file.get_as_text()
	file.close()
	return source


func _assert(condition: bool, message: String) -> void:
	assert(condition, message)
