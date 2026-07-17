extends "res://weapons/weapon.gd"

var _ds5_vibration_bus = null


func shoot() -> void:
	.shoot()
	var detail = "melee" if current_stats is MeleeWeaponStats else "ranged"
	var bus = _ds5_get_vibration_bus()
	if bus != null and bus.has_method("emit_weapon_attack"):
		bus.emit_weapon_attack(player_index, detail, int(current_stats.damage))


func _ds5_get_vibration_bus():
	if _ds5_vibration_bus != null and is_instance_valid(_ds5_vibration_bus):
		return _ds5_vibration_bus
	var tree = get_tree()
	if tree != null and tree.root != null:
		_ds5_vibration_bus = tree.root.get_node_or_null("ModLoader/wangerry-DualSensePlus/DS5VibrationBus")
	return _ds5_vibration_bus
