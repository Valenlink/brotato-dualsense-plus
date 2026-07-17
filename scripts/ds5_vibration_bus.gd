extends Node

const HIT_SETTLE_MS = 45
const HIT_MAX_WAIT_MS = 100
const UI_EVENT_DEDUPE_MS = 30

var _pending_hits = {}
var _last_ui_events = {}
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
	call_deferred("_connect_existing_ui_controls")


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


func emit_combat_hit(player_index: int, damage: int, position: Vector2, source_id: int, attack_id: int, detail: String, killed: bool, damage_profile: Dictionary = {}) -> void:
	if player_index < 0 or damage <= 0:
		return
	var batch_id = str(attack_id) if attack_id >= 0 else detail
	var key = str(player_index) + ":" + str(source_id) + ":" + batch_id
	var now = OS.get_ticks_msec()
	if not _pending_hits.has(key):
		_pending_hits[key] = {
			"player_index": player_index,
			"detail": detail,
			"damage": 0,
			"hits": 0,
			"kills": 0,
			"position": position,
			"expected_attack_damage": float(damage_profile.get("expected_attack_damage", max(1, damage))),
			"attack_cycle_seconds": float(damage_profile.get("attack_cycle_seconds", 1.0)),
			"theoretical_dps": float(damage_profile.get("theoretical_dps", max(1, damage))),
			"first_msec": now,
			"last_msec": now,
		}
	var batch = _pending_hits[key]
	batch.damage = int(batch.damage) + damage
	batch.hits = int(batch.hits) + 1
	batch.kills = int(batch.kills) + (1 if killed else 0)
	batch.position = position
	batch.last_msec = now
	if detail == "explosion" or detail == "fire":
		batch.detail = detail
	_pending_hits[key] = batch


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


func _connect_existing_ui_controls() -> void:
	var tree = get_tree()
	if tree != null and tree.root != null:
		_connect_ui_controls_recursive(tree.root)


func _connect_ui_controls_recursive(node: Node) -> void:
	if node is Control:
		_connect_ui_control(node)
	for child in node.get_children():
		_connect_ui_controls_recursive(child)


func _on_tree_node_added(node: Node) -> void:
	if node is Control:
		_connect_ui_control(node)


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
	_emit("combat_hit", int(batch.player_index), batch)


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
