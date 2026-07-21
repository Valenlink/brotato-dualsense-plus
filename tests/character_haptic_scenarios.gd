extends Reference

# Audited from res://items/characters/* effect resources. These fixtures model
# only combat properties that can change the haptic event stream.
const NORMAL = {"id":"normal", "slots":6, "attack_speed":0, "damage":0}
const ONE_ARM = {"id":"one_arm", "slots":1, "attack_speed":200, "damage":0}
const MULTITASKER = {"id":"multitasker", "slots":12, "attack_speed":0, "damage":20, "damage_per_additional_weapon":-5}
const SOLDIER = {"id":"soldier", "slots":6, "attack_speed":50, "damage":50}
const GLADIATOR = {"id":"gladiator", "slots":6, "attack_speed":-40, "attack_speed_per_unique_melee":20, "melee_only":true}
const GENERALIST = {"id":"generalist", "slots":6, "max_melee":3, "max_ranged":3}
const RENEGADE = {"id":"renegade", "slots":6, "ranged_only":true, "projectiles":2, "piercing":1, "damage":-400}
const ARTIFICER = {"id":"artificer", "slots":6, "explosion_damage":175, "damage":-100}
const MAGE = {"id":"mage", "slots":6, "elemental_damage":5, "melee_damage":-100, "ranged_damage":-100}


func get_scenarios() -> Array:
	return [NORMAL, ONE_ARM, MULTITASKER, SOLDIER, GLADIATOR, GENERALIST, RENEGADE, ARTIFICER, MAGE]
