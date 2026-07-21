extends SceneTree

const COUNTS = [1, 2, 3, 6, 12]
const CADENCES = ["discrete", "automatic", "continuous"]
const LAYOUTS = ["same", "mixed", "alternating"]
const DPS_SHAPES = ["equal", "ascending", "one_dominant"]
const ORDERS = ["forward", "reverse", "outside_in"]
const SPACINGS_MS = [2, 12, 40, 100]

var _scenario_count = 0
var _failure_count = 0


func _init() -> void:
	var mixer_script = load("res://scripts/ds5_combat_mixer.gd")
	_assert(mixer_script != null, "combat mixer script must load")
	var mixer = Reference.new()
	mixer.set_script(mixer_script)

	for count in COUNTS:
		for cadence in CADENCES:
			for layout in LAYOUTS:
				for dps_shape in DPS_SHAPES:
					for order_name in ORDERS:
						for spacing_msec in SPACINGS_MS:
							_run_density_scenario(mixer, count, cadence, layout, dps_shape, order_name, spacing_msec)
	_test_phase_interleavings(mixer)
	_test_key_event_permutations(mixer)
	_test_player_isolation(mixer)
	_test_budget_recovers_after_quiet_window(mixer)
	if _failure_count > 0:
		push_error("DS5 combat combination tests failed: " + str(_failure_count) + " failures")
		quit(1)
	else:
		print("DS5 combat combination tests passed: " + str(_scenario_count) + " matrix scenarios")
		quit(0)


func _run_density_scenario(mixer, count: int, cadence: String, layout: String, dps_shape: String, order_name: String, spacing_msec: int) -> void:
	mixer.reset()
	var order = _make_order(count, order_name)
	for source_index in range(count):
		var source_id = source_index + 1
		mixer.register_weapon(0, source_id, _family_for(source_index, layout), _dps_for(source_index, count, dps_shape), 0)

	var played = 0
	var foreground = 0
	var non_key_played = 0
	var played_times = []
	var foreground_times = []
	for order_index in range(order.size()):
		var source_index = int(order[order_index])
		var payload = {
			"source_id": source_index + 1,
			"family": _family_for(source_index, layout),
			"cadence": cadence,
			"salience": 0.72,
			"energy": 0.72,
		}
		var shaped = mixer.shape_event("combat_contact", 0, payload, 100 + order_index * spacing_msec)
		_assert(_is_valid_shape(shaped), "invalid shape in " + _scenario_name(count, cadence, layout, dps_shape, order_name, spacing_msec))
		if bool(shaped.play):
			played += 1
			non_key_played += 1
			played_times.append(100 + order_index * spacing_msec)
			if str(shaped.lane) == "foreground":
				foreground += 1
				foreground_times.append(100 + order_index * spacing_msec)

	if layout == "same" and count >= 3:
		_assert(_max_in_window(played_times, 36) <= 3, "same-family window exceeded three peaks: " + _scenario_name(count, cadence, layout, dps_shape, order_name, spacing_msec))
	if layout != "same" and count >= 3:
		_assert(_max_in_window(foreground_times, 24) <= 2, "mixed window exceeded two foreground voices: " + _scenario_name(count, cadence, layout, dps_shape, order_name, spacing_msec))
	if count == 1:
		_assert(played == 1 and foreground == 1, "single weapon lost direct feedback: " + _scenario_name(count, cadence, layout, dps_shape, order_name, spacing_msec))
	if count == 12 and layout == "mixed" and spacing_msec == 2:
		_assert(played < count, "twelve mixed weapons bypassed the density budget: " + _scenario_name(count, cadence, layout, dps_shape, order_name, spacing_msec))
	if spacing_msec == 100:
		_assert(played == count, "well-spaced attacks were permanently starved: " + _scenario_name(count, cadence, layout, dps_shape, order_name, spacing_msec))
	_scenario_count += 1


func _test_phase_interleavings(mixer) -> void:
	var phase_orders = [
		["weapon_release", "combat_contact", "combat_summary"],
		["combat_contact", "weapon_release", "combat_summary"],
		["weapon_release", "combat_summary", "combat_contact"],
	]
	for weapon_count in [1, 6, 12]:
		for phases in phase_orders:
			mixer.reset()
			for source_id in range(1, weapon_count + 1):
				mixer.register_weapon(0, source_id, "phase_family_" + str(source_id % 3), 20.0 + source_id, 0)
			var now = 100
			for phase in phases:
				for source_id in range(1, weapon_count + 1):
					var is_summary = phase == "combat_summary"
					var payload = {
						"source_id": source_id,
						"family": "phase_family_" + str(source_id % 3),
						"cadence": "automatic" if source_id % 2 == 0 else "discrete",
						"branch": "primary_projectile" if source_id % 3 == 0 else "main",
						"salience": 0.75,
						"energy": 0.75,
						"hits": 4 if is_summary else 1,
						"special": is_summary and source_id == weapon_count,
					}
					var shaped = mixer.shape_event(phase, 0, payload, now)
					_assert(_is_valid_shape(shaped), "phase interleave produced an invalid shape")
					if is_summary and source_id == weapon_count:
						_assert(bool(shaped.play), "special summary was lost after phase interleaving")
					now += 2


func _test_key_event_permutations(mixer) -> void:
	for key_index in [0, 3, 7, 11]:
		mixer.reset()
		var key_played = false
		for index in range(12):
			var is_key = index == key_index
			var shaped = mixer.shape_event("combat_contact", 0, {
				"source_id": index + 1,
				"family": "automatic",
				"cadence": "automatic",
				"salience": 0.9,
				"kills": 1 if is_key else 0,
				"critical": is_key,
			}, 100 + index * 2)
			if is_key:
				key_played = bool(shaped.play)
		_assert(key_played, "key event was lost at permutation index " + str(key_index))


func _test_player_isolation(mixer) -> void:
	mixer.reset()
	for index in range(12):
		mixer.shape_event("combat_contact", 0, {"source_id":index + 1, "family":"p0", "energy":1.0}, 100 + index)
	var player_one = mixer.shape_event("combat_contact", 1, {"source_id":100, "family":"p1", "energy":1.0}, 115)
	_assert(bool(player_one.play), "player 0 saturation leaked into player 1")
	_assert(str(player_one.lane) == "foreground", "player 1 did not retain an independent foreground lane")
	_assert(float(player_one.mult) >= 0.95, "player 1 inherited attenuation from another player")


func _test_budget_recovers_after_quiet_window(mixer) -> void:
	mixer.reset()
	for index in range(12):
		mixer.shape_event("combat_contact", 0, {"source_id":index + 1, "family":"mixed_" + str(index), "energy":1.0}, 100 + index)
	var recovered = mixer.shape_event("combat_contact", 0, {"source_id":99, "family":"hammer", "energy":1.0}, 400)
	_assert(bool(recovered.play), "energy budget did not recover after its quiet window")
	_assert(str(recovered.lane) == "foreground", "quiet-window recovery did not restore foreground feedback")


func _make_order(count: int, order_name: String) -> Array:
	var order = []
	for index in range(count):
		order.append(index)
	if order_name == "reverse":
		order.invert()
	elif order_name == "outside_in":
		order.clear()
		var left = 0
		var right = count - 1
		while left <= right:
			order.append(left)
			if right != left:
				order.append(right)
			left += 1
			right -= 1
	return order


func _family_for(index: int, layout: String) -> String:
	if layout == "same":
		return "same_family"
	if layout == "alternating":
		return "family_" + str(index % 2)
	return "family_" + str(index)


func _dps_for(index: int, count: int, shape: String) -> float:
	if shape == "ascending":
		return 5.0 + index * 30.0
	if shape == "one_dominant":
		return 2000.0 if index == count - 1 else 5.0
	return 40.0


func _is_valid_shape(shaped: Dictionary) -> bool:
	if not shaped.has("play") or not shaped.has("mult") or not shaped.has("lane"):
		return false
	var mult = float(shaped.mult)
	return not is_nan(mult) and not is_inf(mult) and mult >= 0.0 and mult <= 1.5


func _max_in_window(times: Array, window_msec: int) -> int:
	var maximum = 0
	for start_index in range(times.size()):
		var count = 0
		for end_index in range(start_index, times.size()):
			if int(times[end_index]) - int(times[start_index]) <= window_msec:
				count += 1
		maximum = max(maximum, count)
	return maximum


func _scenario_name(count: int, cadence: String, layout: String, dps_shape: String, order_name: String, spacing_msec: int) -> String:
	return str(count) + "/" + cadence + "/" + layout + "/" + dps_shape + "/" + order_name + "/" + str(spacing_msec) + "ms"


func _assert(condition: bool, message: String) -> void:
	if not condition:
		_failure_count += 1
		push_error(message)
