extends "res://items/global/inventory_element.gd"

var _ds5_inventory_vibration_bus = null


func _on_InventoryElement_focus_entered() -> void:
	._on_InventoryElement_focus_entered()
	_ds5_emit_inventory_action(false)


func _on_InventoryElement_pressed() -> void:
	# Emit before the base signal can complete a selection and change scenes.
	_ds5_emit_inventory_action(true)
	._on_InventoryElement_pressed()


func _ds5_emit_inventory_action(pressed: bool) -> void:
	var bus = _ds5_get_inventory_vibration_bus()
	if bus == null or not bus.has_method("emit_menu_action"):
		return
	var player_index = -1
	var focus_signal = get_node_or_null("/root/FocusEmulatorSignal")
	if focus_signal != null and focus_signal.has_method("get_player_index"):
		player_index = int(focus_signal.get_player_index(self))
	bus.emit_menu_action(pressed, player_index)


func _ds5_get_inventory_vibration_bus():
	if _ds5_inventory_vibration_bus != null and is_instance_valid(_ds5_inventory_vibration_bus):
		return _ds5_inventory_vibration_bus
	var tree = get_tree()
	if tree != null and tree.root != null:
		_ds5_inventory_vibration_bus = tree.root.get_node_or_null("ModLoader/wangerry-DualSensePlus/DS5VibrationBus")
	return _ds5_inventory_vibration_bus
