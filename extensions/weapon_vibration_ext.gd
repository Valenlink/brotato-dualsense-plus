extends "res://weapons/weapon.gd"

var _ds5_vibration_bus = null
var _ds5_weapon_profiles = null
var _ds5_directional_haptics = null
var _ds5_pending_motion = "projectile"
var _ds5_pending_direction = 0.0
var _ds5_attack_snapshots = {}
var _ds5_charge_armed = true


func _ready() -> void:
	._ready()
	if _shooting_behavior != null and _shooting_behavior.has_signal("projectile_shot") and not _shooting_behavior.is_connected("projectile_shot", self, "_ds5_on_projectile_shot"):
		_shooting_behavior.connect("projectile_shot", self, "_ds5_on_projectile_shot")


func _physics_process(delta: float) -> void:
	_ds5_maybe_emit_charge()
	._physics_process(delta)


func shoot() -> void:
	_ds5_pending_motion = _ds5_get_current_motion()
	_ds5_pending_direction = rotation
	.shoot()


func enable_hitbox() -> void:
	.enable_hitbox()
	if current_stats is MeleeWeaponStats:
		var attack_id = int(_hitbox.player_attack_id)
		_ds5_commit_release(attack_id, _ds5_pending_motion, _ds5_pending_direction)


func _ds5_on_projectile_shot(projectile: Node) -> void:
	if is_instance_valid(projectile):
		call_deferred("_ds5_commit_projectile_release", weakref(projectile), _ds5_pending_direction)


func _ds5_commit_projectile_release(projectile_ref: WeakRef, direction: float) -> void:
	var projectile = projectile_ref.get_ref()
	if projectile == null or not is_instance_valid(projectile) or not ("_hitbox" in projectile):
		return
	var attack_id = int(projectile._hitbox.player_attack_id)
	if _ds5_attack_snapshots.has(attack_id):
		return
	_ds5_commit_release(attack_id, "projectile", direction)


func _ds5_commit_release(attack_id: int, motion: String, direction: float) -> void:
	var payload = _ds5_build_runtime_payload("main", motion, direction)
	_ds5_attack_snapshots[attack_id] = payload.duplicate(true)
	while _ds5_attack_snapshots.size() > 24:
		_ds5_attack_snapshots.erase(_ds5_attack_snapshots.keys()[0])
	_ds5_charge_armed = true
	var bus = _ds5_get_vibration_bus()
	if bus != null and bus.has_method("emit_weapon_phase"):
		bus.emit_weapon_phase(player_index, "release", payload)


func _ds5_maybe_emit_charge() -> void:
	if not _ds5_charge_armed or _is_shooting or current_stats == null:
		return
	var cycle = _ds5_get_attack_cycle_seconds()
	var profile = _ds5_get_profile()
	var charge = str(profile.get("charge", "none"))
	if charge == "none" or cycle < 0.72:
		return
	var lead_seconds = clamp(cycle * 0.18, 0.10, 0.28)
	if _current_cooldown <= 0.0 or _current_cooldown > lead_seconds * 60.0:
		return
	if not _manual_aim and (_current_target.empty() or not is_instance_valid(_current_target[0])):
		return
	_ds5_charge_armed = false
	_ds5_pending_direction = rotation
	var payload = _ds5_build_runtime_payload("main", _ds5_get_current_motion(), _ds5_pending_direction)
	payload.charge_lead_seconds = lead_seconds
	var bus = _ds5_get_vibration_bus()
	if bus != null and bus.has_method("emit_weapon_phase"):
		bus.emit_weapon_phase(player_index, "charge", payload)


func _ds5_get_hit_payload(attack_id: int, branch: String) -> Dictionary:
	var payload = _ds5_attack_snapshots.get(attack_id, {}).duplicate(true)
	if payload.empty():
		payload = _ds5_build_runtime_payload(branch, _ds5_get_current_motion(), rotation)
	payload.branch = branch
	return payload


func _ds5_build_runtime_payload(branch: String, motion: String, direction: float) -> Dictionary:
	var profile = _ds5_get_profile()
	var expected_damage = _ds5_get_expected_attack_damage()
	var cycle = _ds5_get_attack_cycle_seconds()
	var payload = profile.duplicate(true)
	payload.source_id = get_instance_id()
	payload.weapon_id = weapon_id
	payload.detail = "melee" if current_stats is MeleeWeaponStats else "ranged"
	payload.motion = motion
	payload.branch = branch
	payload.expected_attack_damage = expected_damage
	payload.attack_cycle_seconds = cycle
	payload.theoretical_dps = expected_damage / max(0.01, cycle)
	payload.base_damage = max(0, int(current_stats.damage))
	payload.release_strength = clamp(0.30 + sqrt(max(0.0, expected_damage)) / 18.0, 0.35, 1.15)
	payload.position = global_position + Vector2(cos(direction), sin(direction)) * 180.0
	payload.direction = direction
	if motion == "sweep":
		var sweep_sign = -1.0 if sprite != null and not sprite.flip_v else 1.0
		var directional = _ds5_get_directional_haptics()
		if directional != null:
			var positions = directional.sweep_positions(global_position, direction, sweep_sign)
			payload.sweep_from_position = positions.from
			payload.sweep_to_position = positions.to
	payload.salience = payload.release_strength
	payload.energy = payload.release_strength * (0.7 if branch != "main" else 1.0)
	return payload


func _ds5_get_profile() -> Dictionary:
	var profiles = _ds5_get_weapon_profiles()
	if profiles == null:
		return {"family": "melee" if current_stats is MeleeWeaponStats else "ranged", "cadence": _ds5_get_cadence(), "contact": "impact", "charge": "none", "special_confirm": "none"}
	return profiles.get_profile(weapon_id, _ds5_get_profile_runtime())


func _ds5_get_profile_runtime() -> Dictionary:
	var runtime = {
		"is_melee": current_stats is MeleeWeaponStats,
		"motion": _ds5_get_current_motion(),
		"attack_cycle_seconds": _ds5_get_attack_cycle_seconds(),
		"weapon_sets": weapon_sets,
		"effects": effects,
	}
	if current_stats is RangedWeaponStats:
		runtime.projectile_count = int(current_stats.nb_projectiles)
		runtime.piercing = int(current_stats.piercing)
		runtime.bounce = int(current_stats.bounce)
	if "additional_cooldown_every_x_shots" in current_stats:
		runtime.additional_cooldown_every_x_shots = int(current_stats.additional_cooldown_every_x_shots)
		runtime.additional_cooldown_multiplier = float(current_stats.additional_cooldown_multiplier)
	return runtime


func _ds5_get_expected_attack_damage() -> float:
	var expected = max(1.0, float(current_stats.damage))
	if current_stats is RangedWeaponStats:
		expected *= max(1, int(current_stats.nb_projectiles))
	if "crit_chance" in current_stats and "crit_damage" in current_stats:
		expected *= 1.0 + clamp(float(current_stats.crit_chance), 0.0, 1.0) * (max(1.0, float(current_stats.crit_damage)) - 1.0)
	return expected


func _ds5_get_attack_cycle_seconds() -> float:
	if current_stats != null and current_stats.has_method("get_cooldown_value"):
		var cycle = max(0.01, float(current_stats.get_cooldown_value(player_index, 1.0)))
		if "additional_cooldown_every_x_shots" in current_stats:
			var every = int(current_stats.additional_cooldown_every_x_shots)
			var extra = float(current_stats.additional_cooldown_multiplier)
			if every > 0 and extra > 1.0:
				cycle += (max(cycle, float(current_stats.get_cooldown_value(player_index, extra))) - cycle) / every
		return cycle
	return 1.0


func _ds5_get_cadence() -> String:
	var cycle = _ds5_get_attack_cycle_seconds()
	if cycle <= 0.16:
		return "continuous"
	if cycle <= 0.34:
		return "rapid"
	return "discrete"


func _ds5_get_current_motion() -> String:
	if current_stats is MeleeWeaponStats:
		# This extension targets Weapon, while next_attack_type is declared only
		# by MeleeWeapon. A direct reference therefore fails when ModLoader
		# parses the base-class extension. Read the optional subclass property
		# dynamically and fall back to the current melee stats.
		var attack_type = get("next_attack_type")
		if attack_type == null and "attack_type" in current_stats:
			attack_type = current_stats.attack_type
		return "thrust" if int(attack_type if attack_type != null else 0) == 0 else "sweep"
	return "projectile"


func _ds5_get_weapon_profiles():
	if _ds5_weapon_profiles != null:
		return _ds5_weapon_profiles
	var mod_root = get_script().resource_path.get_base_dir().get_base_dir()
	var profile_script = load(mod_root.plus_file("scripts/ds5_weapon_profiles.gd"))
	if profile_script == null:
		return null
	_ds5_weapon_profiles = Reference.new()
	_ds5_weapon_profiles.set_script(profile_script)
	return _ds5_weapon_profiles


func _ds5_get_directional_haptics():
	if _ds5_directional_haptics != null:
		return _ds5_directional_haptics
	var mod_root = get_script().resource_path.get_base_dir().get_base_dir()
	var direction_script = load(mod_root.plus_file("scripts/ds5_directional_haptics.gd"))
	if direction_script == null:
		return null
	_ds5_directional_haptics = Reference.new()
	_ds5_directional_haptics.set_script(direction_script)
	return _ds5_directional_haptics


func _ds5_get_vibration_bus():
	if _ds5_vibration_bus != null and is_instance_valid(_ds5_vibration_bus):
		return _ds5_vibration_bus
	var tree = get_tree()
	if tree != null and tree.root != null:
		_ds5_vibration_bus = tree.root.get_node_or_null("ModLoader/wangerry-DualSensePlus/DS5VibrationBus")
	return _ds5_vibration_bus
