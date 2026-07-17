extends SceneTree

var _events = []


func _init() -> void:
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

	bus.emit_combat_hit(0, 12, Vector2.ZERO, 101, 7, "melee", false)
	bus.emit_combat_hit(0, 18, Vector2.ONE, 101, 7, "melee", true)
	bus.emit_combat_hit(0, 5, Vector2.ZERO, 202, 7, "ranged", false)
	_assert(bus._pending_hits.size() == 2, "different attack sources must not share a batch")
	for key in bus._pending_hits:
		bus._pending_hits[key].last_msec -= 100
	bus._process(0.0)

	_assert(_events.size() == 2, "both settled batches must be emitted")
	var melee = _find_event("melee")
	_assert(melee != null, "melee batch missing")
	_assert(int(melee.damage) == 30, "melee damage must be summed")
	_assert(int(melee.hits) == 2, "melee hit count must be summed")
	_assert(int(melee.kills) == 1, "melee kill count must be summed")
	print("DS5 vibration bus tests passed")
	quit(0)


func record_event(event_type: String, _player_index: int, payload: Dictionary) -> void:
	if event_type == "combat_hit":
		_events.append(payload)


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
