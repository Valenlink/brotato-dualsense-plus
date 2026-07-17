extends Node

var event_sink = null


func trigger_bus_event(event_type: String, player_index: int, payload: Dictionary = {}) -> void:
	if event_sink != null:
		event_sink.record_event(event_type, player_index, payload)
