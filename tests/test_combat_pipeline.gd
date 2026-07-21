extends SceneTree

var _shaped_events = []


func _init() -> void:
	var mod_loader = Node.new()
	mod_loader.name = "ModLoader"
	get_root().add_child(mod_loader)
	var mod_node = Node.new()
	mod_node.name = "wangerry-DualSensePlus"
	mod_loader.add_child(mod_node)
	var manager = Node.new()
	manager.name = "DS5VibrationManager"
	manager.set_script(load("res://tests/combat_pipeline_manager_stub.gd"))
	manager.event_sink = self
	mod_node.add_child(manager)
	var bus = Node.new()
	bus.name = "DS5VibrationBus"
	bus.set_script(load("res://scripts/ds5_vibration_bus.gd"))
	mod_node.add_child(bus)

	for source_id in range(1, 13):
		var hit_context = {"critical": source_id == 12}
		var profile = {"family":"stick", "cadence":"fast", "theoretical_dps":20.0, "attack_cycle_seconds":0.3, "special":source_id == 12}
		bus.emit_combat_hit(0, 8, Vector2(source_id * 10, 0), source_id, 1, "melee", source_id == 12, profile, hit_context)
	var played = 0
	var key_survived = false
	for entry in _shaped_events:
		if bool(entry.shaped.play):
			played += 1
		if int(entry.payload.source_id) == 12:
			key_survived = bool(entry.shaped.play)
	_assert(played <= 4, "twelve same-family contacts plus one critical confirmation must stay bounded")
	_assert(key_survived, "critical/kill contact must survive an overlapping twelve-weapon salvo")

	_shaped_events.clear()
	manager.mixer.reset()
	manager.now_msec = 500
	for source_id in range(1, 13):
		var family = "mixed_" + str(source_id)
		bus.emit_combat_hit(1, 6, Vector2(source_id * 5, 0), 100 + source_id, 2, "ranged", false, {"family":family, "theoretical_dps":12.0 + source_id, "attack_cycle_seconds":0.5})
	var mixed_played = 0
	var mixed_foreground = 0
	for entry in _shaped_events:
		if bool(entry.shaped.play):
			mixed_played += 1
			if str(entry.shaped.lane) == "foreground":
				mixed_foreground += 1
	_assert(mixed_played < 12, "mixed twelve-weapon pipeline must enforce the energy budget")
	_assert(mixed_foreground <= 2, "mixed twelve-weapon pipeline must cap foreground contacts")
	print("DS5 combat pipeline tests passed")
	quit(0)


func record_shaped(payload: Dictionary, shaped: Dictionary) -> void:
	_shaped_events.append({"payload":payload, "shaped":shaped})


func _assert(condition: bool, message: String) -> void:
	assert(condition, message)
