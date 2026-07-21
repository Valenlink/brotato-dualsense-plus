extends Reference

# Player-scoped perceptual arbitration. Combat events remain independently
# accounted for by the bus; this class only limits how many full haptic voices
# are rendered when several weapons act in the same perceptual instant.

const GROUP_WINDOW_MS = 36
const MIXED_WINDOW_MS = 24
const ENERGY_WINDOW_MS = 180
const WEAPON_STATE_TTL_MS = 5000
const MAX_FOREGROUND_ENERGY = 2.35
const MAX_GROUP_PEAKS = 3
const MAX_OVERLAPPING_FOREGROUND = 2
const MAX_OVERLAPPING_RENDERED = 6
const MELEE_ANCHOR_WINDOW_MS = 120
const MELEE_ANCHOR_MAX_ENERGY = 0.72

var _players = {}


func reset() -> void:
	_players.clear()


func register_weapon(player_index: int, source_id: int, family: String, theoretical_dps: float, now_msec: int = -1, detail: String = "") -> void:
	if player_index < 0 or source_id == 0:
		return
	var now = OS.get_ticks_msec() if now_msec < 0 else now_msec
	var state = _get_player_state(player_index)
	var previous = state.weapons.get(source_id, {})
	state.weapons[source_id] = {
		"family": family,
		"detail": detail if not detail.empty() else str(previous.get("detail", "")),
		"theoretical_dps": max(0.01, theoretical_dps),
		"actual_dps_ema": float(previous.get("actual_dps_ema", 0.0)),
		"last_seen_msec": now,
	}
	_prune_weapon_state(state, now)
	_players[player_index] = state


func record_damage(player_index: int, source_id: int, damage: float, delta_seconds: float, now_msec: int = -1) -> void:
	if player_index < 0 or source_id == 0 or damage <= 0.0:
		return
	var now = OS.get_ticks_msec() if now_msec < 0 else now_msec
	var state = _get_player_state(player_index)
	if not state.weapons.has(source_id):
		register_weapon(player_index, source_id, "default", max(1.0, damage), now)
		state = _get_player_state(player_index)
	var weapon = state.weapons[source_id]
	var sample_dps = damage / max(0.05, delta_seconds)
	weapon.actual_dps_ema = lerp(float(weapon.actual_dps_ema), sample_dps, 0.22)
	weapon.last_seen_msec = now
	state.weapons[source_id] = weapon
	_players[player_index] = state


func shape_event(event_type: String, player_index: int, payload: Dictionary, now_msec: int = -1) -> Dictionary:
	var result = {"play": true, "mult": 1.0, "lane": "foreground", "group_index": 0}
	if player_index < 0:
		return result
	var now = OS.get_ticks_msec() if now_msec < 0 else now_msec
	var state = _get_player_state(player_index)
	_prune_energy(state, now)
	_prune_foreground(state, now)
	_prune_rendered(state, now)
	_prune_weapon_state(state, now)

	var source_id = int(payload.get("source_id", 0))
	var family = str(payload.get("family", payload.get("detail", "default")))
	var branch = str(payload.get("branch", "main"))
	var cadence = str(payload.get("cadence", "discrete"))
	var detail = str(payload.get("detail", ""))
	var preserve_melee_anchor = event_type == "combat_contact" \
		and detail == "melee" \
		and branch == "main" \
		and _has_weapon_detail(state, "ranged") \
		and now - int(state.last_melee_anchor_msec) >= MELEE_ANCHOR_WINDOW_MS
	var base_score = max(0.05, float(payload.get("salience", 1.0)))
	var contribution = _get_contribution_weight(state, source_id)
	var score = base_score * contribution
	var is_key_event = bool(payload.get("critical", false)) \
		or int(payload.get("kills", 0)) > 0 \
		or bool(payload.get("one_shot", false)) \
		or bool(payload.get("special", false))
	if is_key_event:
		score = max(score, 1.05)

	if event_type == "weapon_charge":
		if now - int(state.last_charge_msec) < 220 and int(state.last_charge_source) != source_id:
			result.play = false
		else:
			state.last_charge_msec = now
			state.last_charge_source = source_id
			result.lane = "foreground"
			result.mult = clamp(0.55 * contribution, 0.25, 0.8)
		_players[player_index] = state
		return result

	var same_family = family == str(state.last_family)
	var since_last = now - int(state.last_event_msec)
	if same_family and since_last <= GROUP_WINDOW_MS:
		state.group_count = int(state.group_count) + 1
		result.group_index = int(state.group_count)
		if int(state.group_count) >= MAX_GROUP_PEAKS and not is_key_event and not preserve_melee_anchor:
			result.play = false
		else:
			result.lane = "background"
			result.mult *= 0.62 / sqrt(float(max(1, state.group_count)))
	else:
		state.group_count = 0

	if result.play and since_last <= MIXED_WINDOW_MS and not same_family and not preserve_melee_anchor:
		if state.foreground.size() >= MAX_OVERLAPPING_FOREGROUND and not is_key_event:
			result.lane = "background"
			result.mult *= 0.34
		elif score < float(state.last_foreground_score) * 0.9 and not is_key_event:
			result.lane = "background"
			result.mult *= 0.38
		else:
			result.mult *= 0.82

	if (cadence in ["continuous", "rapid", "automatic", "fast"] and state.weapons.size() > 1) or branch != "main":
		result.lane = "background" if not is_key_event else result.lane
		result.mult *= 0.62 if cadence == "continuous" else 0.76
		if branch != "main":
			result.mult *= 0.68

	if result.play and state.rendered.size() >= MAX_OVERLAPPING_RENDERED and not is_key_event and not preserve_melee_anchor:
		result.play = false

	result.mult *= clamp(contribution, 0.42, 1.2)
	# A single equipped weapon carries the entire combat rhythm (most notably
	# One-Armed's +200% attack-speed loadout), so keep it slightly more present.
	if source_id != 0 and state.weapons.size() == 1 and branch == "main":
		result.mult *= 1.08
	if preserve_melee_anchor:
		# Reserve one restrained foreground contact for a mixed melee/ranged
		# loadout. This restores the physical hit without reopening the dense
		# late-wave event flood that the shared energy budget suppresses.
		result.play = true
		result.lane = "foreground"
		result.mult = max(float(result.mult), 0.58)
	var requested_energy = max(0.05, float(payload.get("energy", base_score))) * float(result.mult)
	if preserve_melee_anchor:
		requested_energy = min(requested_energy, MELEE_ANCHOR_MAX_ENERGY)
	var used_energy = _sum_energy(state)
	var remaining = MAX_FOREGROUND_ENERGY - used_energy
	if result.play and remaining <= 0.05 and not is_key_event and not preserve_melee_anchor:
		result.play = false
	elif result.play and requested_energy > remaining and not is_key_event and not preserve_melee_anchor:
		result.mult *= clamp(remaining / requested_energy, 0.15, 1.0)
		requested_energy = remaining
	if result.play:
		state.energy.append({"msec": now, "amount": min(requested_energy, MAX_FOREGROUND_ENERGY)})
		state.rendered.append(now)
		state.last_event_msec = now
		state.last_family = family
		if str(result.lane) == "foreground":
			state.last_foreground_score = score
			state.foreground.append(now)
		if preserve_melee_anchor:
			state.last_melee_anchor_msec = now
	_players[player_index] = state
	return result


func get_debug_state(player_index: int) -> Dictionary:
	return _get_player_state(player_index).duplicate(true)


func _get_contribution_weight(state: Dictionary, source_id: int) -> float:
	if source_id == 0 or not state.weapons.has(source_id):
		return 1.0
	var total = 0.0
	var own = 0.0
	for weapon_source in state.weapons:
		var weapon = state.weapons[weapon_source]
		var blended = float(weapon.theoretical_dps) * 0.7 + float(weapon.actual_dps_ema) * 0.3
		total += max(0.01, blended)
		if int(weapon_source) == source_id:
			own = max(0.01, blended)
	if total <= 0.0:
		return 1.0
	var share = own / total
	var equal_share = 1.0 / float(max(1, state.weapons.size()))
	# Normalize against an equal loadout, then compress hard so a high-DPS
	# automatic weapon cannot starve a rare heavy release.
	return clamp(pow(share / equal_share, 0.35), 0.42, 1.35)


func _get_player_state(player_index: int) -> Dictionary:
	if not _players.has(player_index):
		_players[player_index] = {
			"weapons": {},
			"energy": [],
			"foreground": [],
			"rendered": [],
			"last_event_msec": -100000,
			"last_family": "",
			"last_foreground_score": 0.0,
			"group_count": 0,
			"last_charge_msec": -100000,
			"last_charge_source": 0,
			"last_melee_anchor_msec": -100000,
		}
	return _players[player_index]


func _has_weapon_detail(state: Dictionary, detail: String) -> bool:
	for source_id in state.weapons:
		if str(state.weapons[source_id].get("detail", "")) == detail:
			return true
	return false


func _prune_energy(state: Dictionary, now: int) -> void:
	var retained = []
	for entry in state.energy:
		if now - int(entry.msec) <= ENERGY_WINDOW_MS:
			retained.append(entry)
	state.energy = retained


func _sum_energy(state: Dictionary) -> float:
	var total = 0.0
	for entry in state.energy:
		total += float(entry.amount)
	return total


func _prune_foreground(state: Dictionary, now: int) -> void:
	var retained = []
	for event_msec in state.foreground:
		if now - int(event_msec) <= MIXED_WINDOW_MS:
			retained.append(event_msec)
	state.foreground = retained


func _prune_rendered(state: Dictionary, now: int) -> void:
	var retained = []
	for event_msec in state.rendered:
		if now - int(event_msec) <= GROUP_WINDOW_MS:
			retained.append(event_msec)
	state.rendered = retained


func _prune_weapon_state(state: Dictionary, now: int) -> void:
	for source_id in state.weapons.keys():
		if now - int(state.weapons[source_id].last_seen_msec) > WEAPON_STATE_TTL_MS:
			state.weapons.erase(source_id)
