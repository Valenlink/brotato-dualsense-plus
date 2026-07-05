extends "res://singletons/sound_manager_2d.gd"

var _vm = null

func set_additional_properties_if_needed(sound_to_play: Array) -> void:
	.set_additional_properties_if_needed(sound_to_play)
	var sound = sound_to_play[SoundManagerParent.SOUND]
	if sound == null:
		return
	var path = sound.resource_path
	if path == "":
		return
	if _vm == null or not is_instance_valid(_vm):
		var root = get_tree().root if get_tree() else null
		if root:
			_vm = root.get_node_or_null("ModLoader/wangerry-DualSensePlus/DS5VibrationManager")
	if _vm and _vm.has_method("trigger_vibration_by_sound"):
		var pos = sound_to_play[SoundManagerParent.POSITION]
		var vol = sound_to_play[SoundManagerParent.VOLUME]
		var pitch = sound_to_play[SoundManagerParent.PITCH_RAND]
		_vm.trigger_vibration_by_sound(path, true, pos, sound, vol, pitch)
