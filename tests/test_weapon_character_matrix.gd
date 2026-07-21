extends SceneTree

var _failure_count = 0
var _scenario_count = 0
var _profiles = null
var _mixer = null
var _characters = null


func _init() -> void:
	_profiles = _new_reference("res://scripts/ds5_weapon_profiles.gd")
	_mixer = _new_reference("res://scripts/ds5_combat_mixer.gd")
	_characters = _new_reference("res://tests/character_haptic_scenarios.gd")
	_assert(_profiles != null and _mixer != null and _characters != null, "weapon/character matrix dependencies must load")
	if _failure_count == 0:
		_test_character_fixtures()
		_test_every_weapon_at_character_slot_counts()
		_test_every_six_weapon_pair_ratio()
		_test_every_weapon_as_six_weapon_anchor()
		_test_character_archetype_loadouts()
	if _failure_count > 0:
		push_error("DS5 weapon/character matrix failed: " + str(_failure_count) + " failures")
		quit(1)
	else:
		print("DS5 weapon/character matrix passed: " + str(_scenario_count) + " scenarios")
		quit(0)


func _test_character_fixtures() -> void:
	_assert(int(_characters.NORMAL.slots) == 6, "normal combat baseline must use six weapon slots")
	_assert(int(_characters.ONE_ARM.slots) == 1 and int(_characters.ONE_ARM.attack_speed) == 200, "One-Armed fixture must retain one slot and +200% attack speed")
	_assert(int(_characters.MULTITASKER.slots) == 12, "Multitasker fixture must retain twelve slots")
	_assert(int(_characters.MULTITASKER.damage_per_additional_weapon) == -5, "Multitasker fixture must retain -5% damage per additional weapon")
	_assert(bool(_characters.GLADIATOR.melee_only) and int(_characters.GLADIATOR.attack_speed_per_unique_melee) == 20, "Gladiator unique-melee attack-speed rule missing")
	_assert(int(_characters.GENERALIST.max_melee) == 3 and int(_characters.GENERALIST.max_ranged) == 3, "Generalist 3+3 split missing")
	_assert(bool(_characters.RENEGADE.ranged_only) and int(_characters.RENEGADE.projectiles) == 2, "Renegade ranged projectile rule missing")


func _test_every_weapon_at_character_slot_counts() -> void:
	for weapon_id in _profiles.get_known_weapon_ids():
		var base_profile = _profiles.get_profile(weapon_id)
		_run_homogeneous_loadout(base_profile, _characters.ONE_ARM)
		_run_homogeneous_loadout(base_profile, _characters.NORMAL)
		_run_homogeneous_loadout(base_profile, _characters.MULTITASKER)


func _run_homogeneous_loadout(base_profile: Dictionary, character: Dictionary) -> void:
	_mixer.reset()
	var slots = int(character.slots)
	var cycle = _cycle_for_character(_base_cycle_for(base_profile.cadence), character, slots)
	var runtime_profile = _profiles.get_profile(str(base_profile.weapon_id), {"attack_cycle_seconds":cycle})
	for source_id in range(1, slots + 1):
		_mixer.register_weapon(0, source_id, str(runtime_profile.family), _character_dps(100.0, character, slots), 0)
	var played = 0
	var foreground = 0
	for source_id in range(1, slots + 1):
		var shaped = _mixer.shape_event("combat_contact", 0, _payload(source_id, runtime_profile, false), 100 + source_id * 2)
		_assert(_valid_shape(shaped), "invalid homogeneous shape for " + str(base_profile.weapon_id) + "/" + str(character.id))
		if bool(shaped.play):
			played += 1
			if str(shaped.lane) == "foreground":
				foreground += 1
	if slots == 1:
		_assert(played == 1 and foreground == 1, "One-Armed lost direct foreground feedback for " + str(base_profile.weapon_id))
		var one_arm_shape = _mixer.shape_event("combat_summary", 0, _payload(1, runtime_profile, true), 140)
		_assert(bool(one_arm_shape.play), "One-Armed key confirmation was suppressed for " + str(base_profile.weapon_id))
		_assert(float(one_arm_shape.mult) >= 1.0, "One-Armed single weapon was not slightly emphasized for " + str(base_profile.weapon_id))
	elif slots == 6:
		_assert(played >= 1 and played <= 3, "normal six-copy loadout exceeded its perceptual peaks for " + str(base_profile.weapon_id))
	else:
		_assert(played >= 1 and played <= 3, "Multitasker twelve-copy loadout exceeded its perceptual peaks for " + str(base_profile.weapon_id))
	_scenario_count += 1


func _test_every_six_weapon_pair_ratio() -> void:
	var ids = _profiles.get_known_weapon_ids()
	for left_index in range(ids.size()):
		for right_index in range(left_index + 1, ids.size()):
			for left_count in range(1, 6):
				_run_pair_six(str(ids[left_index]), str(ids[right_index]), left_count, false)
				_run_pair_six(str(ids[left_index]), str(ids[right_index]), left_count, true)


func _run_pair_six(left_id: String, right_id: String, left_count: int, reverse_order: bool) -> void:
	_mixer.reset()
	var left = _profiles.get_profile(left_id)
	var right = _profiles.get_profile(right_id)
	var entries = []
	for index in range(left_count):
		entries.append({"profile":left, "dps":80.0, "family_seen":"left"})
	for index in range(6 - left_count):
		entries.append({"profile":right, "dps":80.0, "family_seen":"right"})
	if reverse_order:
		entries.invert()
	for index in range(entries.size()):
		_mixer.register_weapon(0, index + 1, str(entries[index].profile.family), float(entries[index].dps), 0)
	var seen = {"left":false, "right":false}
	for index in range(entries.size()):
		var entry = entries[index]
		var shaped = _mixer.shape_event("weapon_release", 0, _payload(index + 1, entry.profile, false), 100 + index * 2)
		if bool(shaped.play):
			seen[entry.family_seen] = true
	_assert(bool(seen.left) and bool(seen.right), "six-weapon pair starved one family: " + left_id + "/" + right_id + "/" + str(left_count))
	_scenario_count += 1


func _test_every_weapon_as_six_weapon_anchor() -> void:
	var fixture_ids = ["weapon_stick", "weapon_smg", "weapon_hammer", "weapon_flamethrower", "weapon_rocket_launcher"]
	for weapon_id in _profiles.get_known_weapon_ids():
		for anchor_dps in [5.0, 100.0, 2000.0]:
			for anchor_position in [0, 3, 5]:
				_mixer.reset()
				var profiles = []
				for fixture_id in fixture_ids:
					profiles.append(_profiles.get_profile(fixture_id))
				profiles.insert(anchor_position, _profiles.get_profile(weapon_id))
				for index in range(6):
					var dps = anchor_dps if index == anchor_position else 100.0
					_mixer.register_weapon(0, index + 1, str(profiles[index].family), dps, 0)
				var anchor_played = false
				for index in range(6):
					var shaped = _mixer.shape_event("combat_contact", 0, _payload(index + 1, profiles[index], false), 100 + index * 2)
					if index == anchor_position:
						anchor_played = bool(shaped.play)
				if anchor_dps >= 2000.0:
					_assert(anchor_played, "dominant six-weapon anchor was starved: " + str(weapon_id) + "/" + str(anchor_position))
				elif is_equal_approx(anchor_dps, 100.0) and anchor_position <= 3:
					_assert(anchor_played, "equal-share six-weapon anchor was prematurely starved: " + str(weapon_id) + "/" + str(anchor_position))
				elif is_equal_approx(anchor_dps, 5.0) and anchor_position == 0:
					_assert(anchor_played, "first low-share anchor must establish a background voice: " + str(weapon_id))
				_scenario_count += 1


func _test_character_archetype_loadouts() -> void:
	var ids = _profiles.get_known_weapon_ids()
	var melee = []
	var ranged = []
	var explosive = []
	var burning = []
	for weapon_id in ids:
		var profile = _profiles.get_profile(weapon_id)
		if str(profile.motion) == "projectile":
			ranged.append(weapon_id)
		else:
			melee.append(weapon_id)
		if profile.branches.has("explosion") or profile.branches.has("conditional_explosion"):
			explosive.append(weapon_id)
		if profile.branches.has("burn"):
			burning.append(weapon_id)
	_assert(melee.size() >= 6 and ranged.size() >= 6, "character restriction pools are incomplete")
	_assert(explosive.size() >= 6 and burning.size() >= 6, "explosion/burn character pools are incomplete")
	_run_distinct_character_loadout("gladiator", melee.slice(0, 5), _characters.GLADIATOR)
	var generalist = melee.slice(0, 2) + ranged.slice(0, 2)
	_run_distinct_character_loadout("generalist", generalist, _characters.GENERALIST)
	_run_distinct_character_loadout("renegade", ranged.slice(0, 5), _characters.RENEGADE)
	_run_distinct_character_loadout("artificer", explosive.slice(0, 5), _characters.ARTIFICER)
	_run_distinct_character_loadout("mage", burning.slice(0, 5), _characters.MAGE)
	_run_distinct_character_loadout("soldier", ids.slice(0, 5), _characters.SOLDIER)


func _run_distinct_character_loadout(label: String, weapon_ids: Array, character: Dictionary) -> void:
	_assert(weapon_ids.size() == 6, label + " fixture must contain six weapons")
	if weapon_ids.size() != 6:
		return
	_mixer.reset()
	var profiles = []
	for index in range(6):
		var runtime = {}
		if label == "renegade":
			runtime = {"projectile_count":3, "piercing":1}
		var profile = _profiles.get_profile(str(weapon_ids[index]), runtime)
		profiles.append(profile)
		_mixer.register_weapon(0, index + 1, str(profile.family), _character_dps(100.0, character, 6), 0)
	var played = 0
	for index in range(6):
		var shaped = _mixer.shape_event("combat_contact", 0, _payload(index + 1, profiles[index], false), 100 + index * 2)
		if bool(shaped.play):
			played += 1
	_assert(played >= 2 and played <= 6, label + " produced an invalid six-weapon density")
	if label == "renegade":
		for profile in profiles:
			_assert(profile.branches.has("multi_projectile") and profile.branches.has("pierce"), "Renegade runtime projectile branches missing")
	_scenario_count += 1


func _payload(source_id: int, profile: Dictionary, key_event: bool) -> Dictionary:
	return {
		"source_id":source_id,
		"family":str(profile.family),
		"cadence":str(profile.cadence),
		"branch":"main",
		"salience":1.0,
		"energy":1.0,
		"critical":key_event,
		"kills":1 if key_event else 0,
	}


func _base_cycle_for(cadence: String) -> float:
	return {"very_slow":3.0, "slow":1.6, "steady":0.7, "fast":0.3, "automatic":0.15, "continuous":0.08}.get(cadence, 0.7)


func _cycle_for_character(base_cycle: float, character: Dictionary, unique_weapons: int) -> float:
	var attack_speed = float(character.get("attack_speed", 0))
	attack_speed += float(character.get("attack_speed_per_unique_melee", 0)) * unique_weapons
	return max(0.04, base_cycle / max(0.25, 1.0 + attack_speed / 100.0))


func _character_dps(base_dps: float, character: Dictionary, weapon_count: int) -> float:
	var damage = float(character.get("damage", 0))
	if character.has("damage_per_additional_weapon"):
		damage += float(character.damage_per_additional_weapon) * max(0, weapon_count - 1)
	return max(1.0, base_dps * max(0.05, 1.0 + damage / 100.0))


func _valid_shape(shaped: Dictionary) -> bool:
	var mult = float(shaped.get("mult", -1.0))
	return shaped.has("play") and not is_nan(mult) and not is_inf(mult) and mult >= 0.0 and mult <= 1.6


func _new_reference(path: String):
	var script = load(path)
	if script == null:
		return null
	var instance = Reference.new()
	instance.set_script(script)
	return instance


func _assert(condition: bool, message: String) -> void:
	if not condition:
		_failure_count += 1
		push_error(message)
