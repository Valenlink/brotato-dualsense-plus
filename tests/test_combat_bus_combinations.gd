extends SceneTree

var _contacts = []
var _summaries = []
var _failure_count = 0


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

	var scenario_count = 0
	for source_count in [1, 6, 12]:
		for hits_per_source in [1, 4, 12]:
			for branch in ["main", "primary_projectile", "projectiles_on_hit", "burn", "explosion"]:
				_run_bus_scenario(bus, source_count, hits_per_source, branch)
				scenario_count += 1
	if _failure_count > 0:
		push_error("DS5 combat bus combination tests failed: " + str(_failure_count) + " failures")
		quit(1)
	else:
		print("DS5 combat bus combination tests passed: " + str(scenario_count) + " scenarios")
		quit(0)


func _run_bus_scenario(bus, source_count: int, hits_per_source: int, branch: String) -> void:
	_contacts.clear()
	_summaries.clear()
	bus._pending_hits.clear()
	var detail = "fire" if branch == "burn" else ("explosion" if branch == "explosion" else "melee")
	for source_index in range(source_count):
		var source_id = 1000 + source_index
		for hit_index in range(hits_per_source):
			var damage = hit_index + 1
			var killed = hit_index == hits_per_source - 1 and source_index % 2 == 0
			var profile = {
				"family":"family_" + str(source_index % 3),
				"branch":branch,
				"cadence":"automatic" if source_index % 2 == 0 else "discrete",
				"motion":"thrust" if source_index % 2 == 0 else "projectile",
				"theoretical_dps":50.0 + source_index,
				"attack_cycle_seconds":0.5,
			}
			var hit_context = {
				"full_damage":damage + hit_index,
				"overkill":hit_index if killed else 0,
				"critical":hit_index == hits_per_source - 1,
				"one_shot":killed and hits_per_source == 1,
				"armor":hit_index % 2 == 0,
			}
			bus.emit_combat_hit(0, damage, Vector2(hit_index * 10, source_index * 5), source_id, 77, detail, killed, profile, hit_context)
	_assert(_contacts.size() == source_count, "each source must emit exactly one immediate contact")
	for key in bus._pending_hits:
		bus._pending_hits[key].last_msec -= 100
	bus._process(0.0)
	_assert(_summaries.size() == source_count, "each source must retain an independent summary")
	var expected_hits = hits_per_source
	var expected_damage = hits_per_source * (hits_per_source + 1) / 2
	var expected_full_damage = hits_per_source * hits_per_source
	for summary in _summaries:
		_assert(int(summary.hits) == expected_hits, "summary hit total mismatch")
		_assert(int(summary.damage) == expected_damage, "summary actual damage mismatch")
		_assert(int(summary.full_damage) == expected_full_damage, "summary full damage mismatch")
		_assert(int(summary.crits) == 1, "summary critical count mismatch")
		_assert(str(summary.branch) == branch, "summary branch identity changed")
		_assert(float(summary.min_x) == 0.0, "summary minimum X mismatch")
		_assert(float(summary.max_x) == float((hits_per_source - 1) * 10), "summary maximum X mismatch")


func record_event(event_type: String, _player_index: int, payload: Dictionary) -> void:
	if event_type == "combat_contact":
		_contacts.append(payload)
	elif event_type == "combat_summary":
		_summaries.append(payload)


func _assert(condition: bool, message: String) -> void:
	if not condition:
		_failure_count += 1
		push_error(message)
