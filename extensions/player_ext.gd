# ============================================================
# Player Script Extension — DS5 灯条钩子
# ============================================================
# 扩展 res://entities/units/player/player.gd
# 在玩家 HP 变化、受伤、闪避时通知 DS5VibrationManager
# ============================================================

extends "res://entities/units/player/player.gd"

const LOG_NAME = "wangerry-DualSensePlus"

var _ds5_manager = null
var _ds5_player_vibration_bus = null
var _player_ext_ready = false
var _player_log_count = 0


func _ready() -> void:
	._ready()
	_player_ext_ready = true
	_player_log_count += 1
	if _player_log_count <= 2:
		ModLoaderLog.info("[DS5-PLAYER] extension ready, player_index=" + str(player_index), LOG_NAME)


func land() -> void:
	.land()
	var bus = _get_ds5_vibration_bus()
	if bus != null and bus.has_method("emit_player_landing"):
		bus.emit_player_landing(player_index)


func _get_ds5_manager():
	if _ds5_manager != null and is_instance_valid(_ds5_manager):
		return _ds5_manager

	# 直接路径查找（比树搜索更快更可靠）
	var root = get_tree().root if get_tree() else null
	if root:
		_ds5_manager = root.get_node_or_null("ModLoader/wangerry-DualSensePlus/DS5VibrationManager")
		if _ds5_manager:
			if _player_log_count <= 2:
				ModLoaderLog.info("[DS5-PLAYER] VM found via direct path", LOG_NAME)
			return _ds5_manager

		# 备用：树搜索
		for mod_node in root.get_children():
			if mod_node.has_node("DS5VibrationManager"):
				_ds5_manager = mod_node.get_node("DS5VibrationManager")
				return _ds5_manager

	if _player_log_count <= 2:
		ModLoaderLog.info("[DS5-PLAYER] VM NOT found! root=" + str(root != null), LOG_NAME)
	return null


func update_player_stats(reset_current_health: bool = false) -> void:
	.update_player_stats(reset_current_health)

	var vm = _get_ds5_manager()
	if vm != null and vm.has_method("update_lightbar_hp"):
		vm.update_lightbar_hp(player_index, current_stats.health, max_stats.health)


func take_damage(value: int, args) -> Array:
	var had_protection = _hit_protection > 0
	var result = .take_damage(value, args)

	var vm = _get_ds5_manager()
	if vm == null:
		return result

	var dmg_taken = result[1] if result.size() > 1 else 0
	var is_protected = result.size() > 2 and result[2]

	if is_protected and had_protection:
		vm.lightbar_shield_flash(player_index)

	vm.update_lightbar_protection(player_index, _hit_protection > 0)

	if dmg_taken > 0:
		vm.lightbar_damage_flash(player_index)
		var bus = _get_ds5_vibration_bus()
		if bus != null and bus.has_method("emit_player_damage"):
			bus.emit_player_damage(player_index, dmg_taken)
		if current_stats.health <= 0:
			vm.stop_all_vibration()

	if dmg_taken == 0 and not is_protected:
		vm.lightbar_dodge_flash(player_index)

	return result


func _get_ds5_vibration_bus():
	if _ds5_player_vibration_bus != null and is_instance_valid(_ds5_player_vibration_bus):
		return _ds5_player_vibration_bus
	var root = get_tree().root if get_tree() else null
	if root != null:
		_ds5_player_vibration_bus = root.get_node_or_null("ModLoader/wangerry-DualSensePlus/DS5VibrationBus")
	return _ds5_player_vibration_bus


func _on_InvincibilityTimer_timeout() -> void:
	._on_InvincibilityTimer_timeout()

	var vm = _get_ds5_manager()
	if vm != null and vm.has_method("update_lightbar_hp"):
		vm.update_lightbar_hp(player_index, current_stats.health, max_stats.health)
