extends Node

var event_sink = null
var mixer = null
var now_msec = 100


func _ready() -> void:
	var mixer_script = load("res://scripts/ds5_combat_mixer.gd")
	mixer = Reference.new()
	mixer.set_script(mixer_script)


func trigger_bus_event(event_type: String, player_index: int, payload: Dictionary = {}) -> void:
	if event_type != "combat_contact":
		return
	var source_id = int(payload.get("source_id", 0))
	mixer.register_weapon(player_index, source_id, str(payload.get("family", "default")), float(payload.get("theoretical_dps", 1.0)), now_msec)
	var shaped = mixer.shape_event(event_type, player_index, payload, now_msec)
	now_msec += 2
	if event_sink != null:
		event_sink.record_shaped(payload, shaped)
