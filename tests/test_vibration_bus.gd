extends SceneTree

var _events = []
var _contacts = []
var _menu_events = []


func _init() -> void:
	_test_rhythmic_timer_connects_once()
	var mod_loader = Node.new()
	mod_loader.name = "ModLoader"
	get_root().add_child(mod_loader)
	var mod_node = Node.new()
	mod_node.name = "wangerry-DualSensePlus"
	mod_loader.add_child(mod_node)
	var manager = Node.new()
	manager.name = "DS5VibrationManager"
	manager.set_script(load("res://tests/vibration_bus_manager_stub.gd"))
	manager.event_sink = self
	mod_node.add_child(manager)

	var bus = Node.new()
	bus.name = "DS5VibrationBus"
	bus.set_script(load("res://scripts/ds5_vibration_bus.gd"))
	mod_node.add_child(bus)

	var damage_source = Node2D.new()
	damage_source.set_script(load("res://tests/vibration_bus_damage_source_stub.gd"))
	get_root().add_child(damage_source)
	damage_source.simulate_overkill()
	_assert(bus._pending_hits.size() == 1, "runtime Unit signal observer must queue a combat hit")
	var observed_hit = bus._pending_hits.values()[0]
	_assert(int(observed_hit.damage) == 30, "runtime observer must clamp overkill to pre-hit health")
	_assert(int(observed_hit.overkill) == 50, "runtime observer must retain overkill context")
	_assert(int(observed_hit.kills) == 1, "runtime observer must recognize a killed Unit")
	bus._pending_hits.clear()
	_contacts.clear()

	var melee_profile = {"expected_attack_damage": 15.0, "attack_cycle_seconds": 0.5, "theoretical_dps": 30.0}
	bus.emit_combat_hit(0, 12, Vector2.ZERO, 101, 7, "melee", false, melee_profile)
	bus.emit_combat_hit(0, 18, Vector2.ONE, 101, 7, "melee", true, melee_profile)
	bus.emit_combat_hit(0, 5, Vector2.ZERO, 202, 7, "ranged", false, {"expected_attack_damage": 5.0, "attack_cycle_seconds": 0.25, "theoretical_dps": 20.0})
	_assert(bus._pending_hits.size() == 2, "different attack sources must not share a batch")
	for key in bus._pending_hits:
		bus._pending_hits[key].last_msec -= 100
	bus._process(0.0)

	_assert(_contacts.size() == 2, "the first contact from each source must be emitted immediately")
	_assert(_events.size() == 2, "both settled summaries must be emitted")
	var melee = _find_event("melee")
	_assert(melee != null, "melee batch missing")
	_assert(int(melee.damage) == 30, "melee damage must be summed")
	_assert(int(melee.hits) == 2, "melee hit count must be summed")
	_assert(int(melee.kills) == 1, "melee kill count must be summed")
	_assert(melee.position == Vector2(0.6, 0.6), "contact direction must use a damage-weighted centroid")
	_assert(is_equal_approx(float(melee.min_x), 0.0) and is_equal_approx(float(melee.max_x), 1.0), "batch must retain horizontal hit spread")
	_assert(is_equal_approx(float(melee.theoretical_dps), 30.0), "theoretical DPS must survive aggregation")
	bus.emit_ui_control_action(123, false, 2)
	bus.emit_ui_control_action(123, false, 2)
	_assert(_menu_events.size() == 1, "menu focus event must be emitted")
	_assert(int(_menu_events[0].player_index) == 2, "menu focus must retain controller player ownership")
	bus.emit_ui_control_action(123, true, 2)
	_assert(_menu_events.size() == 2, "focus and press must be distinct UI events")
	print("DS5 vibration bus tests passed")
	quit(0)


func _test_rhythmic_timer_connects_once() -> void:
	var file = File.new()
	_assert(file.open("res://scripts/ds5_vibration_manager.gd", File.READ) == OK, "vibration manager source must be readable")
	var source = file.get_as_text()
	file.close()
	_assert("t.set_meta(\"remaining_ticks\", 2)" in source, "rhythmic timer must retain its countdown without rebinding the signal")
	_assert("timer.set_meta(\"remaining_ticks\", remaining)" in source, "rhythmic callback must update the timer countdown")
	_assert(not "timer.disconnect(\"timeout\", self, \"_on_rhythmic_tick\")" in source, "rhythmic callback must not reconnect an active timeout signal")


func record_event(event_type: String, player_index: int, payload: Dictionary) -> void:
	if event_type == "combat_summary":
		_events.append(payload)
	elif event_type == "combat_contact":
		_contacts.append(payload)
	elif event_type == "menu_focus" or event_type == "menu_press":
		_menu_events.append({"event_type": event_type, "player_index": player_index})


func _find_event(detail: String):
	for event in _events:
		if str(event.detail) == detail:
			return event
	return null


func _assert(condition: bool, message: String) -> void:
	if condition:
		return
	push_error(message)
	quit(1)
