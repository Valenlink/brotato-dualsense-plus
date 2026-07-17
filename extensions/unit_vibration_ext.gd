extends "res://entities/units/unit/unit.gd"

var _ds5_vibration_bus = null


func take_damage(value: int, args: TakeDamageArgs) -> Array:
	var result = .take_damage(value, args)
	if args == null or typeof(result) != TYPE_ARRAY or result.size() < 2:
		return result
	var player_index = int(args.from_player_index)
	var actual_damage = int(result[1])
	if player_index < 0 or actual_damage <= 0:
		return result

	var attack_id = -1
	var source_id = 0
	if args.hitbox != null:
		attack_id = int(args.hitbox.player_attack_id)
		if is_instance_valid(args.hitbox.from):
			source_id = int(args.hitbox.from.get_instance_id())
	var detail = _ds5_get_hit_detail(args)
	var damage_profile = _ds5_get_damage_profile(args, player_index)
	var killed = current_stats.health <= 0
	var bus = _ds5_get_vibration_bus()
	if bus != null and bus.has_method("emit_combat_hit"):
		bus.emit_combat_hit(player_index, actual_damage, global_position, source_id, attack_id, detail, killed, damage_profile)
	return result


func _ds5_get_hit_detail(args) -> String:
	if bool(args.is_burning):
		return "fire"
	if args.hitbox == null or not is_instance_valid(args.hitbox.from):
		return "default"
	var hitbox_parent = args.hitbox.get_parent()
	var hitbox_parent_script = str(hitbox_parent.get_script().resource_path).to_lower() if hitbox_parent != null and hitbox_parent.get_script() != null else ""
	if "explosion" in hitbox_parent_script or "landmine" in hitbox_parent_script:
		return "explosion"
	var source = args.hitbox.from
	var source_name = str(source.name).to_lower()
	var source_script = str(source.get_script().resource_path).to_lower() if source.get_script() != null else ""
	if "explosion" in source_name or "explosion" in source_script or "landmine" in source_script:
		return "explosion"
	var source_stats = source.get("current_stats") if "current_stats" in source else null
	if source_stats is MeleeWeaponStats:
		return "melee"
	if source_stats is RangedWeaponStats:
		return "ranged"
	return "default"


func _ds5_get_damage_profile(args, player_index: int) -> Dictionary:
	var fallback_damage = max(1.0, float(args.hitbox.damage)) if args.hitbox != null else 1.0
	var profile = {
		"expected_attack_damage": fallback_damage,
		"attack_cycle_seconds": 1.0,
		"theoretical_dps": fallback_damage,
	}
	if args.hitbox == null or not is_instance_valid(args.hitbox.from):
		return profile
	var source = args.hitbox.from
	var source_stats = source.get("current_stats") if "current_stats" in source else null
	if source_stats == null or not source_stats.has_method("get_cooldown_value") or not ("damage" in source_stats):
		return profile

	var expected_attack_damage = max(1.0, float(source_stats.damage))
	if source_stats is RangedWeaponStats:
		expected_attack_damage *= max(1, int(source_stats.nb_projectiles))
	if "crit_chance" in source_stats and "crit_damage" in source_stats:
		var crit_chance = clamp(float(source_stats.crit_chance), 0.0, 1.0)
		var crit_damage = max(1.0, float(source_stats.crit_damage))
		expected_attack_damage *= 1.0 + crit_chance * (crit_damage - 1.0)

	var attack_cycle = max(0.01, float(source_stats.get_cooldown_value(player_index, 1.0)))
	if "additional_cooldown_every_x_shots" in source_stats and "additional_cooldown_multiplier" in source_stats:
		var every_x_shots = int(source_stats.additional_cooldown_every_x_shots)
		var extra_cooldown_mult = float(source_stats.additional_cooldown_multiplier)
		if every_x_shots > 0 and extra_cooldown_mult > 1.0:
			var long_cycle = max(attack_cycle, float(source_stats.get_cooldown_value(player_index, extra_cooldown_mult)))
			attack_cycle += (long_cycle - attack_cycle) / every_x_shots

	profile.expected_attack_damage = expected_attack_damage
	profile.attack_cycle_seconds = attack_cycle
	profile.theoretical_dps = expected_attack_damage / attack_cycle
	return profile


func _ds5_get_vibration_bus():
	if _ds5_vibration_bus != null and is_instance_valid(_ds5_vibration_bus):
		return _ds5_vibration_bus
	var tree = get_tree()
	if tree != null and tree.root != null:
		_ds5_vibration_bus = tree.root.get_node_or_null("ModLoader/wangerry-DualSensePlus/DS5VibrationBus")
	return _ds5_vibration_bus
