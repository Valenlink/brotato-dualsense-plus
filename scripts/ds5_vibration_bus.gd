extends Node

const HIT_SETTLE_MS = 32
const HIT_MAX_WAIT_MS = 80
const UI_EVENT_DEDUPE_MS = 30

var _pending_hits = {}
var _last_ui_events = {}
var _unit_health = {}
var _pending_unit_damage = {}
var _unit_refs = {}
var _manager = null
var _diag_elapsed = 0.0
var _diag_attacks = 0
var _diag_batches = 0
var _diag_hits = 0
var _diag_damage = 0
var _diag_kills = 0
var _diag_max_batch_hits = 0
var _diag_max_batch_damage = 0
var _diag_max_theoretical_dps = 0.0
var _diag_max_damage_share = 0.0


func _ready() -> void:
	pause_mode = Node.PAUSE_MODE_PROCESS
	set_process(true)
	var tree = get_tree()
	if tree != null and not tree.is_connected("node_added", self, "_on_tree_node_added"):
		tree.connect("node_added", self, "_on_tree_node_added")
	call_deferred("_connect_existing_runtime_nodes")


func _process(delta: float) -> void:
	var now = OS.get_ticks_msec()
	var ready_keys = []
	for key in _pending_hits:
		var batch = _pending_hits[key]
		if now - int(batch.last_msec) >= HIT_SETTLE_MS or now - int(batch.first_msec) >= HIT_MAX_WAIT_MS:
			ready_keys.append(key)
	for key in ready_keys:
		_flush_hit_batch(key)
	_diag_elapsed += delta
	if _diag_elapsed >= 1.0:
		_prune_ui_events(now)
		_log_and_reset_diagnostics()


func emit_weapon_attack(player_index: int, detail: String, base_damage: int) -> void:
	_diag_attacks += 1
	_emit("weapon_attack", player_index, {
		"detail": detail,
		"base_damage": max(0, base_damage),
	})


func emit_weapon_phase(player_index: int, phase: String, payload: Dictionary) -> void:
	if player_index < 0:
		return
	if phase == "release":
		_diag_attacks += 1
	_emit("weapon_" + phase, player_index, payload)


func emit_combat_hit(player_index: int, damage: int, position: Vector2, source_id: int, attack_id: int, detail: String, killed: bool, damage_profile: Dictionary = {}, hit_context: Dictionary = {}) -> void:
	if player_index < 0 or damage <= 0:
		return
	var batch_id = str(attack_id) if attack_id >= 0 else detail
	var key = str(player_index) + ":" + str(source_id) + ":" + batch_id
	var now = OS.get_ticks_msec()
	if not _pending_hits.has(key):
		_pending_hits[key] = {
			"player_index": player_index,
			"source_id": source_id,
			"attack_id": attack_id,
			"detail": detail,
			"family": str(damage_profile.get("family", detail)),
			"branch": str(damage_profile.get("branch", "main")),
			"cadence": str(damage_profile.get("cadence", "discrete")),
			"motion": str(damage_profile.get("motion", "projectile")),
			"contact": str(damage_profile.get("contact", "impact")),
			"special_confirm": str(damage_profile.get("special_confirm", "none")),
			"damage": 0,
			"full_damage": 0,
			"hits": 0,
			"kills": 0,
			"crits": 0,
			"one_shots": 0,
			"overkill": 0,
			"armor_hits": 0,
			"position": position,
			"weighted_position": Vector2.ZERO,
			"position_weight": 0.0,
			"min_x": position.x,
			"max_x": position.x,
			"expected_attack_damage": float(damage_profile.get("expected_attack_damage", max(1, damage))),
			"attack_cycle_seconds": float(damage_profile.get("attack_cycle_seconds", 1.0)),
			"theoretical_dps": float(damage_profile.get("theoretical_dps", max(1, damage))),
			"first_msec": now,
			"last_msec": now,
		}
	var batch = _pending_hits[key]
	batch.damage = int(batch.damage) + damage
	var full_damage = max(damage, int(hit_context.get("full_damage", damage)))
	batch.full_damage = int(batch.full_damage) + full_damage
	batch.hits = int(batch.hits) + 1
	batch.kills = int(batch.kills) + (1 if killed else 0)
	batch.crits = int(batch.crits) + (1 if bool(hit_context.get("critical", false)) else 0)
	batch.one_shots = int(batch.one_shots) + (1 if bool(hit_context.get("one_shot", false)) else 0)
	batch.overkill = int(batch.overkill) + max(0, int(hit_context.get("overkill", 0)))
	batch.armor_hits = int(batch.armor_hits) + (1 if bool(hit_context.get("armor", false)) else 0)
	var position_weight = max(1.0, float(damage))
	batch.weighted_position += position * position_weight
	batch.position_weight = float(batch.position_weight) + position_weight
	batch.position = batch.weighted_position / max(1.0, float(batch.position_weight))
	batch.min_x = min(float(batch.min_x), position.x)
	batch.max_x = max(float(batch.max_x), position.x)
	batch.last_msec = now
	if detail == "explosion" or detail == "fire":
		batch.detail = detail
	_pending_hits[key] = batch
	if int(batch.hits) == 1:
		var contact = batch.duplicate(true)
		contact.damage = damage
		contact.full_damage = full_damage
		contact.hits = 1
		contact.kills = 1 if killed else 0
		contact.crits = 1 if bool(hit_context.get("critical", false)) else 0
		contact.one_shots = 1 if bool(hit_context.get("one_shot", false)) else 0
		contact.overkill = max(0, int(hit_context.get("overkill", 0)))
		contact.armor_hits = 1 if bool(hit_context.get("armor", false)) else 0
		contact.position = position
		_emit("combat_contact", player_index, contact)


func emit_player_damage(player_index: int, damage: int) -> void:
	_emit("player_damage", player_index, {"damage": max(0, damage)})


func emit_player_landing(player_index: int) -> void:
	_emit("player_landing", player_index)


func emit_menu_action(pressed: bool, player_index: int = -1) -> void:
	_emit("menu_press" if pressed else "menu_focus", player_index)


func emit_ui_control_action(control_id: int, pressed: bool, player_index: int = -1) -> void:
	var event_key = str(control_id) + (":press" if pressed else ":focus")
	var now = OS.get_ticks_msec()
	if now - int(_last_ui_events.get(event_key, -UI_EVENT_DEDUPE_MS)) < UI_EVENT_DEDUPE_MS:
		return
	_last_ui_events[event_key] = now
	emit_menu_action(pressed, player_index)


func _connect_existing_runtime_nodes() -> void:
	var tree = get_tree()
	if tree != null and tree.root != null:
		_connect_runtime_nodes_recursive(tree.root)


func _connect_runtime_nodes_recursive(node: Node) -> void:
	if node is Control:
		_connect_ui_control(node)
	_connect_unit_damage_signals(node)
	for child in node.get_children():
		_connect_runtime_nodes_recursive(child)


func _on_tree_node_added(node: Node) -> void:
	if node is Control:
		_connect_ui_control(node)
	_connect_unit_damage_signals(node)


func _connect_unit_damage_signals(node: Node) -> void:
	if not ("current_stats" in node):
		return
	if node.has_signal("health_updated") and not node.is_connected("health_updated", self, "_on_unit_health_updated"):
		node.connect("health_updated", self, "_on_unit_health_updated")
	if node.has_signal("took_damage") and not node.is_connected("took_damage", self, "_on_unit_took_damage"):
		node.connect("took_damage", self, "_on_unit_took_damage")
	var current_health = _get_unit_health(node)
	if current_health >= 0:
		var unit_id = node.get_instance_id()
		_unit_health[unit_id] = current_health
		_unit_refs[unit_id] = weakref(node)


func _on_unit_health_updated(unit, current_health, _max_health) -> void:
	if unit == null or not is_instance_valid(unit):
		return
	var unit_id = unit.get_instance_id()
	var previous_health = int(_unit_health.get(unit_id, current_health))
	var updated_health = int(current_health)
	if updated_health < previous_health:
		_pending_unit_damage[unit_id] = {
			"health_before": previous_health,
			"health_after": updated_health,
		}
	else:
		_pending_unit_damage.erase(unit_id)
	_unit_health[unit_id] = updated_health


func _on_unit_took_damage(unit, full_damage: int, _knockback_direction: Vector2, is_crit: bool, _is_dodge: bool, _is_protected: bool, armor_did_something: bool, args, hit_type: int, is_one_shot: bool) -> void:
	if unit == null or not is_instance_valid(unit) or args == null:
		return
	var player_index = int(args.from_player_index)
	if player_index < 0:
		return
	var unit_id = unit.get_instance_id()
	var current_health = _get_unit_health(unit)
	var damage_context = _pending_unit_damage.get(unit_id, {})
	var health_before = int(damage_context.get("health_before", max(0, current_health + full_damage)))
	var actual_damage = clamp(full_damage, 0, health_before)
	_pending_unit_damage.erase(unit_id)
	if current_health >= 0:
		_unit_health[unit_id] = current_health
	if actual_damage <= 0:
		return

	var hitbox = args.hitbox
	var attack_id = int(hitbox.player_attack_id) if hitbox != null else -1
	var source = _resolve_weapon_source(unit, args)
	var source_id = int(source.get_instance_id()) if source != null else 0
	var branch = _get_hit_branch(args, source)
	var damage_profile = _get_damage_profile(source, attack_id, branch, actual_damage)
	var detail = _get_hit_detail(branch, damage_profile)
	var killed = current_health == 0
	var hit_context = {
		"full_damage": full_damage,
		"overkill": max(0, full_damage - actual_damage),
		"critical": is_crit,
		"one_shot": is_one_shot,
		"armor": armor_did_something,
		"hit_type": hit_type,
	}
	if is_crit or is_one_shot or killed:
		damage_profile.special = true
	var position = unit.global_position if unit is Node2D else Vector2.ZERO
	emit_combat_hit(player_index, actual_damage, position, source_id, attack_id, detail, killed, damage_profile, hit_context)


func _get_unit_health(unit) -> int:
	if unit == null or not is_instance_valid(unit) or not ("current_stats" in unit):
		return -1
	var current_stats = unit.get("current_stats")
	if current_stats == null or not ("health" in current_stats):
		return -1
	return int(current_stats.get("health"))


func _resolve_weapon_source(unit, args):
	var candidates = []
	if args.from != null and is_instance_valid(args.from):
		candidates.append(args.from)
	if args.hitbox != null and args.hitbox.from != null and is_instance_valid(args.hitbox.from):
		candidates.append(args.hitbox.from)
	if bool(args.is_burning) and "_burning" in unit:
		var burning = unit.get("_burning")
		if burning != null and burning.from != null and is_instance_valid(burning.from):
			candidates.append(burning.from)
	for candidate in candidates:
		var current = candidate
		for _depth in range(4):
			if current == null or not is_instance_valid(current):
				break
			if current.has_method("_ds5_get_hit_payload"):
				return current
			var next = current.get("from") if "from" in current else null
			if next == current:
				break
			current = next
	return null


func _get_hit_branch(args, source) -> String:
	if bool(args.is_burning):
		return "burn"
	var hitbox = args.hitbox
	if hitbox == null:
		return "main"
	var parent = hitbox.get_parent()
	var parent_script = str(parent.get_script().resource_path).to_lower() if parent != null and parent.get_script() != null else ""
	if "explosion" in parent_script or "landmine" in parent_script:
		return "explosion"
	if source != null and "current_stats" in source and source.current_stats != null:
		var source_damage = max(1.0, float(source.current_stats.damage))
		if abs(float(hitbox.damage) - source_damage) > max(1.0, source_damage * 0.08):
			var source_profile = source._ds5_get_hit_payload(int(hitbox.player_attack_id), "main")
			if source_profile.get("branches", []).has("projectiles_on_hit"):
				return "projectiles_on_hit"
	if "projectile" in parent_script:
		return "primary_projectile"
	return "main"


func _get_hit_detail(branch: String, damage_profile: Dictionary) -> String:
	if branch == "burn":
		return "fire"
	if branch == "explosion":
		return "explosion"
	return str(damage_profile.get("detail", "default"))


func _get_damage_profile(source, attack_id: int, branch: String, fallback_damage: int) -> Dictionary:
	if source != null and source.has_method("_ds5_get_hit_payload"):
		return source._ds5_get_hit_payload(attack_id, branch)
	return {
		"family": "default",
		"branch": branch,
		"cadence": "discrete",
		"motion": "projectile",
		"contact": "impact",
		"special_confirm": "none",
		"expected_attack_damage": max(1.0, float(fallback_damage)),
		"attack_cycle_seconds": 1.0,
		"theoretical_dps": max(1.0, float(fallback_damage)),
		"detail": "default",
	}


func _connect_ui_control(control: Control) -> void:
	var control_ref = weakref(control)
	if not control.is_connected("focus_entered", self, "_on_ui_control_focused"):
		control.connect("focus_entered", self, "_on_ui_control_focused", [control_ref])
	if control.has_signal("pressed") and not control.is_connected("pressed", self, "_on_ui_control_pressed"):
		control.connect("pressed", self, "_on_ui_control_pressed", [control_ref])


func _on_ui_control_focused(control_ref: WeakRef) -> void:
	var control = control_ref.get_ref()
	if control == null or not is_instance_valid(control):
		return
	emit_ui_control_action(control.get_instance_id(), false, _get_ui_control_player_index(control))


func _on_ui_control_pressed(control_ref: WeakRef) -> void:
	var control = control_ref.get_ref()
	if control == null or not is_instance_valid(control):
		return
	emit_ui_control_action(control.get_instance_id(), true, _get_ui_control_player_index(control))


func _get_ui_control_player_index(control: Control) -> int:
	var focus_signal = get_node_or_null("/root/FocusEmulatorSignal")
	if focus_signal != null and focus_signal.has_method("get_player_index"):
		return int(focus_signal.get_player_index(control))
	return -1


func _prune_ui_events(now: int) -> void:
	for event_key in _last_ui_events.keys():
		if now - int(_last_ui_events[event_key]) > 1000:
			_last_ui_events.erase(event_key)
	for unit_id in _unit_health.keys():
		var unit_ref = _unit_refs.get(unit_id, null)
		if unit_ref == null or unit_ref.get_ref() == null:
			_unit_health.erase(unit_id)
			_pending_unit_damage.erase(unit_id)
			_unit_refs.erase(unit_id)


func _flush_hit_batch(key: String) -> void:
	if not _pending_hits.has(key):
		return
	var batch = _pending_hits[key]
	_pending_hits.erase(key)
	_diag_batches += 1
	_diag_hits += int(batch.hits)
	_diag_damage += int(batch.damage)
	_diag_kills += int(batch.kills)
	_diag_max_batch_hits = max(_diag_max_batch_hits, int(batch.hits))
	_diag_max_batch_damage = max(_diag_max_batch_damage, int(batch.damage))
	var damage_budget = max(1.0, float(batch.theoretical_dps) * float(batch.attack_cycle_seconds))
	var damage_share = float(batch.damage) / damage_budget
	_diag_max_theoretical_dps = max(_diag_max_theoretical_dps, float(batch.theoretical_dps))
	_diag_max_damage_share = max(_diag_max_damage_share, damage_share)
	_emit("combat_summary", int(batch.player_index), batch)


func _log_and_reset_diagnostics() -> void:
	if _diag_attacks > 0 or _diag_batches > 0:
		print("[DS5-VIB-BUS] attacks=" + str(_diag_attacks) + " batches=" + str(_diag_batches) + " hits=" + str(_diag_hits) + " damage=" + str(_diag_damage) + " kills=" + str(_diag_kills) + " max_batch_hits=" + str(_diag_max_batch_hits) + " max_batch_damage=" + str(_diag_max_batch_damage) + " max_theoretical_dps=" + str(stepify(_diag_max_theoretical_dps, 0.01)) + " max_damage_share=" + str(stepify(_diag_max_damage_share, 0.01)))
	_diag_elapsed = 0.0
	_diag_attacks = 0
	_diag_batches = 0
	_diag_hits = 0
	_diag_damage = 0
	_diag_kills = 0
	_diag_max_batch_hits = 0
	_diag_max_batch_damage = 0
	_diag_max_theoretical_dps = 0.0
	_diag_max_damage_share = 0.0


func _emit(event_type: String, player_index: int, payload: Dictionary = {}) -> void:
	var manager = _get_manager()
	if manager != null and manager.has_method("trigger_bus_event"):
		manager.trigger_bus_event(event_type, player_index, payload)


func _get_manager():
	if _manager != null and is_instance_valid(_manager):
		return _manager
	var tree = get_tree()
	if tree != null and tree.root != null:
		_manager = tree.root.get_node_or_null("ModLoader/wangerry-DualSensePlus/DS5VibrationManager")
	return _manager


func _exit_tree() -> void:
	var tree = get_tree()
	if tree != null and tree.is_connected("node_added", self, "_on_tree_node_added"):
		tree.disconnect("node_added", self, "_on_tree_node_added")
	for key in _pending_hits.keys():
		_flush_hit_batch(key)
