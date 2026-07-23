extends Node2D

signal health_updated(unit, current_health, max_health)
signal took_damage(unit, full_damage, knockback_direction, is_crit, is_dodge, is_protected, armor_did_something, args, hit_type, is_one_shot)

var current_stats = {"health": 30}
var _burning = null


func simulate_overkill() -> void:
	var health_before = int(current_stats.health)
	var full_damage = 80
	current_stats.health = max(0, health_before - full_damage)
	emit_signal("health_updated", self, current_stats.health, health_before)
	var args = {
		"from_player_index": 0,
		"from": self,
		"hitbox": null,
		"is_burning": false,
	}
	emit_signal("took_damage", self, full_damage, Vector2.RIGHT, true, false, false, false, args, 0, false)


func _ds5_get_hit_payload(_attack_id: int, branch: String) -> Dictionary:
	return {
		"family": "hammer",
		"branch": branch,
		"cadence": "slow",
		"motion": "sweep",
		"contact": "heavy",
		"special_confirm": "crit",
		"expected_attack_damage": 80.0,
		"attack_cycle_seconds": 1.0,
		"theoretical_dps": 80.0,
		"detail": "melee",
	}
