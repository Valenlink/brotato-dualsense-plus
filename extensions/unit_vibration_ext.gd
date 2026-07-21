extends "res://entities/units/unit/unit.gd"

var _ds5_vibration_bus = null
var _ds5_damage_context = {}


func _ready() -> void:
	._ready()
	if not is_connected("took_damage", self, "_ds5_on_took_damage"):
		connect("took_damage", self, "_ds5_on_took_damage")


func take_damage(value: int, args: TakeDamageArgs) -> Array:
	_ds5_damage_context = {
		"health_before": int(current_stats.health),
		"args": args,
	}
	var result = .take_damage(value, args)
	_ds5_damage_context = {}
	return result


func _ds5_on_took_damage(_unit, full_damage: int, _knockback_direction: Vector2, is_crit: bool, _is_dodge: bool, _is_protected: bool, armor_did_something: bool, args, hit_type: int, is_one_shot: bool) -> void:
	if args == null:
		return
	var player_index = int(args.from_player_index)
	var health_before = int(_ds5_damage_context.get("health_before", max(0, int(current_stats.health) + full_damage)))
	var actual_damage = clamp(full_damage, 0, health_before)
	if player_index < 0 or actual_damage <= 0:
		return

	var hitbox = args.hitbox
	var attack_id = int(hitbox.player_attack_id) if hitbox != null else -1
	var source = _ds5_resolve_weapon_source(args)
	var source_id = int(source.get_instance_id()) if source != null else 0
	var branch = _ds5_get_hit_branch(args, source)
	var detail = _ds5_get_hit_detail(args, source, branch)
	var damage_profile = _ds5_get_damage_profile(source, attack_id, branch, player_index, actual_damage)
	var killed = current_stats.health <= 0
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
	var bus = _ds5_get_vibration_bus()
	if bus != null and bus.has_method("emit_combat_hit"):
		bus.emit_combat_hit(player_index, actual_damage, global_position, source_id, attack_id, detail, killed, damage_profile, hit_context)


func _ds5_resolve_weapon_source(args):
	var candidates = []
	if args.from != null and is_instance_valid(args.from):
		candidates.append(args.from)
	if args.hitbox != null and is_instance_valid(args.hitbox.from):
		candidates.append(args.hitbox.from)
	if bool(args.is_burning) and _burning != null and is_instance_valid(_burning.from):
		candidates.append(_burning.from)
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


func _ds5_get_hit_branch(args, source) -> String:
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


func _ds5_get_hit_detail(args, source, branch: String) -> String:
	if branch == "burn":
		return "fire"
	if branch == "explosion":
		return "explosion"
	if source != null and "current_stats" in source:
		if source.current_stats is MeleeWeaponStats:
			return "melee"
		if source.current_stats is RangedWeaponStats:
			return "ranged"
	return "default"


func _ds5_get_damage_profile(source, attack_id: int, branch: String, player_index: int, fallback_damage: int) -> Dictionary:
	if source != null and source.has_method("_ds5_get_hit_payload"):
		return source._ds5_get_hit_payload(attack_id, branch)
	var attack_cycle = 1.0
	return {
		"family": "default",
		"branch": branch,
		"cadence": "discrete",
		"motion": "projectile",
		"contact": "impact",
		"special_confirm": "none",
		"expected_attack_damage": max(1.0, float(fallback_damage)),
		"attack_cycle_seconds": attack_cycle,
		"theoretical_dps": max(1.0, float(fallback_damage)) / attack_cycle,
	}


func _ds5_get_vibration_bus():
	if _ds5_vibration_bus != null and is_instance_valid(_ds5_vibration_bus):
		return _ds5_vibration_bus
	var tree = get_tree()
	if tree != null and tree.root != null:
		_ds5_vibration_bus = tree.root.get_node_or_null("ModLoader/wangerry-DualSensePlus/DS5VibrationBus")
	return _ds5_vibration_bus
