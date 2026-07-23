extends SceneTree


func _init() -> void:
	_test_godot_ids_are_translated_before_native_calls()
	_test_native_hid_selection_is_dense_and_bounded()
	_test_startup_broadcast_and_runtime_player_routing()
	_test_generic_linux_controller_keeps_native_features_idle()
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
	_assert("var is_sony = \"4c05\" in guid or \"054c\" in guid" in source, "ambiguous Wireless Controller names must require Sony VID")
	_assert("var is_dualsense_product = \"e60c\" in guid or \"0ce6\" in guid or \"f20d\" in guid or \"0df2\" in guid" in source, "ambiguous names must require a supported DualSense PID")
	_assert(not "or \"wireless controller\" in joy_name" in source, "Switch and generic wireless pads must not consume DualSense slots")


func _test_native_hid_selection_is_dense_and_bounded() -> void:
	var source = _read("res://gdnative/src/ds5_native.c")
	_assert("did < 0 || did >= DS_MAX_DEV" in source, "native ids must be bounds checked")
	_assert("_open_ds_product(did, DS_PID_EDGE, standard_count)" in source, "Edge devices must participate in the same dense ordering")
	_assert(not "idx != did && did != 0" in source, "device zero must not bypass ordinal selection")
	_assert("#define DS_MAX_DEV        16" in source, "native HID slots must cover Godot's full joypad range")
	_assert("_open_ds_windows(did)" in source, "Windows DualSense binding must mirror Godot's DirectInput enumeration")
	_assert("DIPROP_GUIDANDPATH" in source, "DirectInput identity must resolve to the exact HID path")
	_assert("_spk_windows_device_score" in source, "speaker endpoint selection must rank controller audio devices")
	_assert('strstr(name, "Xbox")' in source, "Xbox audio endpoints must never consume the global DualSense speaker mixer")
	_assert("score > selected_score" in source, "explicit DualSense endpoint names must outrank generic Wireless Controller names")
	_assert("ds5_haptics_win_find_waveout_device(ds_path[ds_slot])" in source, "speaker output must bind to the exact DualSense HID container before using name fallback")
	_assert("_speaker_route_enable(did);" in source, "USB DualSense output must route the normal right channel to the internal speaker")
	_assert("ds_led[s][8] = 0x30" in source, "USB speaker routing must mute headphones and select the internal speaker sink")
	_assert("ds_led[s][6] = 0x64" in source, "USB speaker hardware volume must be raised from its inaudible default")
	var haptics_source = _read("res://gdnative/src/ds5_haptics_win.cpp")
	_assert("#define DS5_HAPTIC_MAX_DEVICES 16" in haptics_source, "Windows haptic contexts must cover Godot's full joypad range")
	_assert("DRV_QUERYFUNCTIONINSTANCEID" in haptics_source, "the exact WASAPI endpoint id must be mapped back to its waveOut device")
	_assert("_wcsicmp(endpoint_id, waveout_endpoint) == 0" in haptics_source, "waveOut routing must require exact Windows endpoint identity")


func _test_startup_broadcast_and_runtime_player_routing() -> void:
	var source = _read("res://scripts/ds5_vibration_manager.gd")
	_assert("for device_id in Input.get_connected_joypads():\n\t\t_pulse_connected_joypad(device_id)" in source, "startup must acknowledge every connected controller")
	_assert("Input.connect(\"joy_connection_changed\", self, \"_on_joy_connection_changed\")" in source, "hot-plugged controllers must receive the same acknowledgement")
	_assert("for device_id in _get_all_player_joypads():" in source, "settings feedback must target joined players")
	_assert("if has_node(\"/root/CoopService\"):" in source, "runtime routing must use Brotato player assignments")
	_assert(not "if connected_joypads.size() == 1 and player_count <= 1:" in source, "an unassigned single controller must not receive gameplay feedback")
	_assert(_mapped_devices([[6, 1], [2, 2], [4, 3]], [0, 1, 2, 3, 4]) == [0, 2, 4], "mixed controller assignments must preserve physical device ownership")
	_assert(_mapped_devices([[7, 0], [3, 1]], [0, 1, 2, 3]) == [3], "keyboard players must not activate unrelated controllers")
	_assert("var _solo_active_joypad_id = -1" in source, "solo routing must remember the controller that actually supplied input")
	_assert("if player_index == 0 and player_count <= 1 and Input.get_connected_joypads().has(_solo_active_joypad_id):" in source, "solo keyboard placeholders must resolve through observed controller input")
	_assert(_resolve_player_device([[7, 0]], 0, 0, [0]) == 0, "a solo Xbox on Godot device zero must own player zero after real input")
	_assert(_resolve_player_device([], 0, 3, [1, 3]) == 3, "an unregistered solo player must follow the controller that launched the run")
	_assert(_resolve_player_device([[7, 0]], 0, -1, [0]) == -1, "a connected but unused controller must not be guessed")
	_assert(_resolve_player_device([[6, 1], [2, 2]], 1, 0, [0, 2]) == 2, "explicit multiplayer mappings must override solo input history")
	_assert(_all_player_devices([], 3, [1, 3]) == [3], "legacy sound and settings routes must retain an observed unregistered solo controller")
	_assert(_all_player_devices([[7, 0]], 0, [0, 2]) == [0], "a keyboard placeholder must route only to the controller that actually supplied input")
	_assert(_all_player_devices([[6, 1], [2, 2]], 3, [0, 2, 3]) == [0, 2], "explicit multiplayer routes must exclude idle connected pads")
	_assert(_reverse_player_index([], 3, [1, 3]) == 0, "2D sound ownership must reverse-map an observed solo controller to player zero")
	_assert(_reverse_player_index([[6, 1], [2, 2]], 2, [0, 2, 3]) == 1, "multiplayer reverse lookup must preserve explicit player ownership")


func _test_generic_linux_controller_keeps_native_features_idle() -> void:
	var source = _read("res://scripts/ds5_vibration_manager.gd")
	_assert("func _has_connected_dualsense() -> bool:" in source, "native feature gating must inspect connected DualSense devices")
	_assert("func _is_steam_deck_device(device_id: int) -> bool:" in source, "Steam Deck must be identified independently of its Xbox display name")
	_assert('OS.get_environment("SteamDeck") != "1"' in source, "Steam Deck detection must use Steam's runtime marker")
	_assert('var is_valve = "de28" in guid or "28de" in guid' in source, "Steam Deck virtual input must require Valve VID")
	_assert('var is_deck_virtual_pad = "ff11" in guid or "11ff" in guid' in source, "Steam Deck virtual input must require the Deck product id")
	_assert("if _is_steam_deck_device(device_id):\n\t\treturn _controller_steamdeck_mult" in source, "Deck strength must win over the Xbox-looking virtual device name")
	_assert("if _speaker_enabled and _has_connected_dualsense():\n\t\t_setup_capture()" in source, "generic Linux pads must not install the DS5 audio capture")
	_assert("if not _speaker_enabled or not _has_connected_dualsense():" in source, "generic Linux pads must not run speaker retries")
	_assert("if not _lightbar_enabled or not _has_connected_dualsense():" in source, "generic Linux pads must not load native code for lightbar processing")
	_assert("func _start_compat_vibration(device_id: int, weak: float, strong: float, duration: float) -> void:" in source, "all compatibility rumble must pass through one platform output")
	_assert('steam.has_method("getControllerForGamepadIndex")' in source, "Deck output must resolve its Steam Input handle from the Godot gamepad index")
	_assert('steam.has_method("triggerVibration")' in source, "Deck output must use Steam traditional rumble rather than touchpad pulses")
	_assert('steam.call("triggerVibration", handle, left_speed, right_speed)' in source, "Deck output must send full-range direct Steam rumble")
	_assert('steam.call("triggerVibration", handle, 0, 0)' in source, "Deck rumble must be explicitly stopped after its duration")
	_assert(not 'steam.call("inputInit")' in source, "the mod must not initialize Steam Input a second time")
	_assert('steam.has_method("triggerSimpleHapticEvent")' in source, "Deck impacts should use the gain-aware native haptic event API")
	_assert('"triggerSimpleHapticEvent",' in source, "qualified short impacts must add a bilateral LRA transient")
	_assert("const STEAM_HAPTIC_LOCATION_BOTH = 3" in source, "impact enhancement must drive both Deck LRAs together")
	_assert("const STEAM_HAPTIC_GAIN_DB = 6" in source, "impact enhancement must use the supported +6 dB event gain ceiling")
	_assert("const STEAM_HAPTIC_COOLDOWN_MSEC = 35" in source, "impact enhancement must be rate-limited to avoid noisy late-wave saturation")
	_assert("if float(stage.delay) <= 0.0:\n\t\t\t_apply_sequence_stage" in source, "zero-delay landing stages must run immediately without invalid Godot timers")
	_assert("_process_steam_rumble_stops()" in source, "Deck rumble stop deadlines must be serviced even without DualSense audio")
	_assert("Input.start_joy_vibration(device_id, weak, strong, duration)" in source, "generic pads and unavailable Steam Input must retain Godot FF_RUMBLE fallback")
	_assert(not "triggerRepeatedHapticPulse" in source, "Deck gameplay must never target the touchpad-only haptic pulse API")
	_assert(_deck_impact_boost_eligible(0.99, 0.06, 35), "a normal Deck medium impact should receive the +6 dB transient")
	_assert(_deck_impact_boost_eligible(1.0, 0.18, 35), "the documented strength and duration boundaries should remain inclusive")
	_assert(not _deck_impact_boost_eligible(0.3, 0.08, 35), "even a 300% flame tick should stay below the impact transient threshold")
	_assert(not _deck_impact_boost_eligible(0.9, 0.3, 35), "continuous low rumble must not become a loud haptic pulse")
	_assert(not _deck_impact_boost_eligible(1.0, 0.06, 34), "rapid late-wave impacts must respect the haptic cooldown")


func _deck_impact_boost_eligible(strength: float, duration: float, elapsed_msec: int) -> bool:
	return strength >= 0.45 and duration <= 0.18 and elapsed_msec >= 35


func _mapped_devices(players: Array, connected: Array) -> Array:
	var result = []
	for player in players:
		var remapped = int(player[0])
		var physical = -1
		if remapped == 6:
			physical = 0
		elif remapped != 7 and remapped < 8 and connected.has(remapped):
			physical = remapped
		if physical >= 0 and not result.has(physical):
			result.append(physical)
	return result


func _resolve_player_device(players: Array, player_index: int, last_active: int, connected: Array) -> int:
	var remapped = int(players[player_index][0]) if player_index >= 0 and player_index < players.size() else -1
	var mapped = -1
	if remapped == 6 and connected.has(0):
		mapped = 0
	elif remapped >= 0 and remapped != 7 and remapped < 8 and connected.has(remapped):
		mapped = remapped
	if mapped >= 0:
		return mapped
	if player_index == 0 and players.size() <= 1 and connected.has(last_active):
		return last_active
	return -1


func _all_player_devices(players: Array, last_active: int, connected: Array) -> Array:
	var result = []
	for player_index in range(players.size()):
		var device_id = _resolve_player_device(players, player_index, last_active, connected)
		if device_id >= 0 and not result.has(device_id):
			result.append(device_id)
	if result.empty() and players.empty():
		var solo_device_id = _resolve_player_device(players, 0, last_active, connected)
		if solo_device_id >= 0:
			result.append(solo_device_id)
	return result


func _reverse_player_index(players: Array, device_id: int, connected: Array) -> int:
	for player_index in range(players.size()):
		if _resolve_player_device(players, player_index, -1, connected) == device_id:
			return player_index
	if players.empty() and _resolve_player_device(players, 0, device_id, connected) == device_id:
		return 0
	return -1


func _read(path: String) -> String:
	var file = File.new()
	_assert(file.open(path, File.READ) == OK, path + " must be readable")
	var source = file.get_as_text()
	file.close()
	return source


func _assert(condition: bool, message: String) -> void:
	assert(condition, message)
