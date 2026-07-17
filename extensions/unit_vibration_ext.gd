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
	var killed = current_stats.health <= 0
	var bus = _ds5_get_vibration_bus()
	if bus != null and bus.has_method("emit_combat_hit"):
		bus.emit_combat_hit(player_index, actual_damage, global_position, source_id, attack_id, detail, killed)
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


func _ds5_get_vibration_bus():
	if _ds5_vibration_bus != null and is_instance_valid(_ds5_vibration_bus):
		return _ds5_vibration_bus
	var tree = get_tree()
	if tree != null and tree.root != null:
		_ds5_vibration_bus = tree.root.get_node_or_null("ModLoader/wangerry-DualSensePlus/DS5VibrationBus")
	return _ds5_vibration_bus
