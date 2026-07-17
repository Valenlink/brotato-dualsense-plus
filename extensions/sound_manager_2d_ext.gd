extends "res://singletons/sound_manager_2d.gd"

var _ds5_vibration_manager = null


func set_additional_properties_if_needed(sound_to_play: Array) -> void:
	.set_additional_properties_if_needed(sound_to_play)
	var sound = sound_to_play[SoundManagerParent.SOUND]
	if sound == null or sound.resource_path == "":
		return
	var manager = _get_ds5_vibration_manager()
	if manager != null and manager.has_method("trigger_supplemental_vibration_by_sound"):
		var position = sound_to_play[SoundManagerParent.POSITION]
		manager.trigger_supplemental_vibration_by_sound(sound.resource_path, true, position)


func _get_ds5_vibration_manager():
	if _ds5_vibration_manager != null and is_instance_valid(_ds5_vibration_manager):
		return _ds5_vibration_manager
	var tree = get_tree()
	if tree != null and tree.root != null:
		_ds5_vibration_manager = tree.root.get_node_or_null("ModLoader/wangerry-DualSensePlus/DS5VibrationManager")
	return _ds5_vibration_manager
