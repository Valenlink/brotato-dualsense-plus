extends Reference

const SQRT_TWO = 1.41421356


func stereo_gains(player_position: Vector2, event_position: Vector2, pan_distance: float = 500.0) -> Dictionary:
	var pan = clamp((event_position.x - player_position.x) / max(1.0, pan_distance), -1.0, 1.0)
	return {
		"left": sqrt((1.0 - pan) * 0.5) * SQRT_TWO,
		"right": sqrt((1.0 + pan) * 0.5) * SQRT_TWO,
	}


func sweep_positions(origin: Vector2, direction: float, sweep_sign: float, radius: float = 150.0) -> Dictionary:
	var perpendicular = Vector2(-sin(direction), cos(direction))
	return {
		"from": origin + perpendicular * radius * sweep_sign,
		"to": origin - perpendicular * radius * sweep_sign,
	}
