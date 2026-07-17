extends "res://ui/menus/global/my_menu_button_parent.gd"

var _ds5_vibration_bus = null


func on_focus_entered() -> void:
	.on_focus_entered()
	if active:
		_ds5_emit_menu_action(false)


func on_pressed() -> void:
	var was_active = active
	.on_pressed()
	if was_active:
		_ds5_emit_menu_action(true)


func _ds5_emit_menu_action(pressed: bool) -> void:
	var bus = _ds5_get_vibration_bus()
	if bus != null and bus.has_method("emit_menu_action"):
		bus.emit_menu_action(pressed)


func _ds5_get_vibration_bus():
	if _ds5_vibration_bus != null and is_instance_valid(_ds5_vibration_bus):
		return _ds5_vibration_bus
	var tree = get_tree()
	if tree != null and tree.root != null:
		_ds5_vibration_bus = tree.root.get_node_or_null("ModLoader/wangerry-DualSensePlus/DS5VibrationBus")
	return _ds5_vibration_bus
