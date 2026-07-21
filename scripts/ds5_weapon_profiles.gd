extends Reference

# Static profiles describe weapon identity only. Runtime damage, attack speed and
# cooldown deliberately stay outside this table and are sampled for every event.

const REQUIRED_FIELDS = [
	"family", "motion", "material", "cadence", "release", "contact",
	"branches", "sustain", "special_confirm", "charge",
]

const ADVANCED_WEAPON_IDS = [
	"weapon_bloody_vorpal", "weapon_chain_gun", "weapon_circular_saw",
	"weapon_dextroyer", "weapon_drill", "weapon_excalibur", "weapon_fireball",
	"weapon_flamethrower", "weapon_flaming_brass_knuckles",
	"weapon_gatling_laser", "weapon_hammer", "weapon_minigun",
	"weapon_nuclear_launcher", "weapon_obliterator", "weapon_particle_accelerator",
	"weapon_plasma_sledgehammer", "weapon_potato_thrower", "weapon_power_fist",
	"weapon_rocket_launcher", "weapon_scythe", "weapon_sniper_gun",
	"weapon_sword", "weapon_thunder_sword",
]

# Every weapon id present in Brotato's resource tree is listed. The compact
# profiles below are expanded over FALLBACK_PROFILE by get_profile().
const WEAPON_PROFILES = {
	# Melee: tier-I families and utility weapons.
	"weapon_cacti_club": {"family":"spiked_club", "motion":"sweep", "material":"wood_blunt", "cadence":"steady", "release":"wide_swing", "contact":"heavy_wood", "branches":["projectiles_on_hit"], "sustain":"none", "special_confirm":"none", "charge":"none"},
	"weapon_chopper": {"family":"cleaver", "motion":"sweep", "material":"blade", "cadence":"steady", "release":"short_swing", "contact":"chop", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"none"},
	"weapon_claw": {"family":"claw", "motion":"alternating", "material":"blade", "cadence":"fast", "release":"slash", "contact":"scratch", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"none"},
	"weapon_dagger": {"family":"dagger", "motion":"thrust", "material":"blade", "cadence":"fast", "release":"jab", "contact":"pierce", "branches":[], "sustain":"none", "special_confirm":"crit", "charge":"none"},
	"weapon_fighting_stick": {"family":"staff", "motion":"sweep", "material":"wood_blunt", "cadence":"steady", "release":"staff_swing", "contact":"wood_snap", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"none"},
	"weapon_fist": {"family":"unarmed", "motion":"thrust", "material":"unarmed", "cadence":"fast", "release":"punch", "contact":"punch", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"none"},
	"weapon_ghost_axe": {"family":"ethereal_axe", "motion":"sweep", "material":"ethereal_blade", "cadence":"steady", "release":"wide_swing", "contact":"ethereal_chop", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"none"},
	"weapon_ghost_flint": {"family":"ethereal_blade", "motion":"thrust", "material":"ethereal_blade", "cadence":"fast", "release":"jab", "contact":"ethereal_pierce", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"none"},
	"weapon_hand": {"family":"support_hand", "motion":"thrust", "material":"unarmed", "cadence":"steady", "release":"push", "contact":"soft_push", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"none"},
	"weapon_hatchet": {"family":"axe", "motion":"sweep", "material":"blade", "cadence":"fast", "release":"short_swing", "contact":"chop", "branches":[], "sustain":"none", "special_confirm":"crit", "charge":"none"},
	"weapon_jousting_lance": {"family":"lance", "motion":"thrust", "material":"metal", "cadence":"steady", "release":"long_thrust", "contact":"lance_impact", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"short"},
	"weapon_knife": {"family":"knife", "motion":"thrust", "material":"blade", "cadence":"fast", "release":"stab", "contact":"sharp_pierce", "branches":[], "sustain":"none", "special_confirm":"crit", "charge":"none"},
	"weapon_lightning_shiv": {"family":"lightning_shiv", "motion":"thrust", "material":"energy_blade", "cadence":"fast", "release":"stab", "contact":"electric_pierce", "branches":["projectiles_on_hit"], "sustain":"none", "special_confirm":"none", "charge":"none"},
	"weapon_plank": {"family":"plank", "motion":"sweep", "material":"wood_blunt", "cadence":"slow", "release":"heavy_swing", "contact":"wood_crush", "branches":["explosion"], "sustain":"none", "special_confirm":"none", "charge":"short"},
	"weapon_pruner": {"family":"pruner", "motion":"thrust", "material":"tool_blade", "cadence":"steady", "release":"snip", "contact":"sharp_snip", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"none"},
	"weapon_rock": {"family":"rock", "motion":"sweep", "material":"stone_blunt", "cadence":"slow", "release":"heavy_swing", "contact":"stone_impact", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"short"},
	"weapon_scissors": {"family":"scissors", "motion":"thrust", "material":"tool_blade", "cadence":"fast", "release":"snip", "contact":"sharp_snip", "branches":[], "sustain":"none", "special_confirm":"crit", "charge":"none"},
	"weapon_screwdriver": {"family":"screwdriver", "motion":"thrust", "material":"tool_metal", "cadence":"steady", "release":"jab", "contact":"metal_poke", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"none"},
	"weapon_sharp_tooth": {"family":"tooth", "motion":"thrust", "material":"organic_blade", "cadence":"fast", "release":"bite", "contact":"bite", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"none"},
	"weapon_spear": {"family":"spear", "motion":"thrust", "material":"wood_blade", "cadence":"steady", "release":"long_thrust", "contact":"spear_pierce", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"short"},
	"weapon_spiky_shield": {"family":"shield", "motion":"thrust", "material":"metal_blunt", "cadence":"steady", "release":"shield_bash", "contact":"shield_crush", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"none"},
	"weapon_stick": {"family":"stick", "motion":"thrust", "material":"wood_blunt", "cadence":"fast", "release":"wood_jab", "contact":"wood_tap", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"none"},
	"weapon_torch": {"family":"torch", "motion":"sweep", "material":"fire_wood", "cadence":"steady", "release":"short_swing", "contact":"burning_impact", "branches":["burn"], "sustain":"flame_tail", "special_confirm":"none", "charge":"none"},
	"weapon_wrench": {"family":"wrench", "motion":"sweep", "material":"tool_metal", "cadence":"steady", "release":"tool_swing", "contact":"metal_clank", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"none"},

	# Ranged: tier-I families and utility weapons.
	"weapon_crossbow": {"family":"crossbow", "motion":"projectile", "material":"bow", "cadence":"slow", "release":"string_release", "contact":"bolt_pierce", "branches":["pierce"], "sustain":"none", "special_confirm":"crit", "charge":"draw"},
	"weapon_double_barrel_shotgun": {"family":"shotgun", "motion":"projectile", "material":"ballistic", "cadence":"slow", "release":"wide_blast", "contact":"pellet_cluster", "branches":["multi_projectile"], "sustain":"salvo", "special_confirm":"none", "charge":"none"},
	"weapon_ghost_scepter": {"family":"ethereal_projectile", "motion":"projectile", "material":"ethereal", "cadence":"steady", "release":"ethereal_cast", "contact":"ethereal_hit", "branches":["pierce"], "sustain":"pierce_chain", "special_confirm":"none", "charge":"none"},
	"weapon_icicle": {"family":"icicle", "motion":"projectile", "material":"ice", "cadence":"steady", "release":"ice_cast", "contact":"ice_pierce", "branches":["pierce"], "sustain":"pierce_chain", "special_confirm":"none", "charge":"none"},
	"weapon_laser_gun": {"family":"laser_rifle", "motion":"projectile", "material":"energy", "cadence":"slow", "release":"energy_snap", "contact":"energy_pierce", "branches":["pierce"], "sustain":"pierce_chain", "special_confirm":"none", "charge":"energy"},
	"weapon_medical_gun": {"family":"medical_gun", "motion":"projectile", "material":"ballistic_soft", "cadence":"steady", "release":"soft_shot", "contact":"soft_puncture", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"none"},
	"weapon_pistol": {"family":"pistol", "motion":"projectile", "material":"ballistic", "cadence":"steady", "release":"gun_kick", "contact":"bullet_hit", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"none"},
	"weapon_rail_gun": {"family":"rail_gun", "motion":"projectile", "material":"energy_metal", "cadence":"slow", "release":"rail_release", "contact":"rail_pierce", "branches":["pierce"], "sustain":"pierce_chain", "special_confirm":"none", "charge":"energy"},
	"weapon_revolver": {"family":"revolver", "motion":"projectile", "material":"ballistic", "cadence":"steady", "release":"revolver_kick", "contact":"bullet_hit", "branches":["special_reload"], "sustain":"none", "special_confirm":"reload_6", "charge":"none"},
	"weapon_shredder": {"family":"shredder", "motion":"projectile", "material":"ballistic_explosive", "cadence":"steady", "release":"gun_kick", "contact":"bullet_hit", "branches":["conditional_explosion"], "sustain":"none", "special_confirm":"none", "charge":"none"},
	"weapon_shuriken": {"family":"shuriken", "motion":"projectile", "material":"blade", "cadence":"fast", "release":"throw", "contact":"sharp_pierce", "branches":["bounce"], "sustain":"bounce_chain", "special_confirm":"crit", "charge":"none"},
	"weapon_slingshot": {"family":"slingshot", "motion":"projectile", "material":"wood_elastic", "cadence":"steady", "release":"elastic_release", "contact":"stone_snap", "branches":["bounce"], "sustain":"bounce_chain", "special_confirm":"none", "charge":"draw"},
	"weapon_smg": {"family":"smg", "motion":"projectile", "material":"ballistic", "cadence":"automatic", "release":"auto_kick", "contact":"bullet_tick", "branches":[], "sustain":"automatic_texture", "special_confirm":"none", "charge":"none"},
	"weapon_taser": {"family":"taser", "motion":"projectile", "material":"electric", "cadence":"steady", "release":"electric_cast", "contact":"electric_hit", "branches":["multi_projectile"], "sustain":"electric_chain", "special_confirm":"none", "charge":"none"},
	"weapon_wand": {"family":"wand", "motion":"projectile", "material":"fire_magic", "cadence":"steady", "release":"magic_cast", "contact":"fire_hit", "branches":["burn"], "sustain":"flame_tail", "special_confirm":"none", "charge":"none"},

	# Advanced melee: each has an explicit, weapon-specific capability chain.
	"weapon_bloody_vorpal": {"family":"bloody_vorpal", "motion":"alternating", "material":"blood_blade", "cadence":"steady", "release":"thrust_sweep_alternation", "contact":"execution_cut", "branches":["one_shot"], "sustain":"none", "special_confirm":"one_shot", "charge":"short"},
	"weapon_circular_saw": {"family":"circular_saw", "motion":"sweep", "material":"tool_blade", "cadence":"automatic", "release":"saw_sweep", "contact":"saw_teeth", "branches":[], "sustain":"saw_texture", "special_confirm":"none", "charge":"none"},
	"weapon_dextroyer": {"family":"dextroyer", "motion":"thrust", "material":"energy_blade", "cadence":"slow", "release":"long_heavy_thrust", "contact":"energy_crush", "branches":["conditional_explosion", "projectiles_on_hit", "bounce", "homing"], "sustain":"bounce_chain", "special_confirm":"none", "charge":"energy"},
	"weapon_drill": {"family":"drill", "motion":"thrust", "material":"tool_metal", "cadence":"automatic", "release":"drill_thrust", "contact":"drill_teeth", "branches":["crit_kill_reward", "interval_attack_speed_growth"], "sustain":"drill_texture", "special_confirm":"crit_kill", "charge":"none"},
	"weapon_excalibur": {"family":"excalibur", "motion":"alternating", "material":"holy_blade", "cadence":"fast", "release":"thrust_sweep_alternation", "contact":"heavy_clean_cut", "branches":["health_scaling", "armor_penalty"], "sustain":"none", "special_confirm":"none", "charge":"short"},
	"weapon_flaming_brass_knuckles": {"family":"flaming_knuckles", "motion":"thrust", "material":"fire_unarmed", "cadence":"fast", "release":"flame_punch", "contact":"burning_punch", "branches":["burn"], "sustain":"flame_tail", "special_confirm":"none", "charge":"none"},
	"weapon_hammer": {"family":"hammer", "motion":"sweep", "material":"metal_blunt", "cadence":"slow", "release":"heavy_swing", "contact":"high_knockback_crush", "branches":[], "sustain":"heavy_tail", "special_confirm":"none", "charge":"heavy"},
	"weapon_plasma_sledgehammer": {"family":"plasma_sledgehammer", "motion":"sweep", "material":"energy_blunt", "cadence":"slow", "release":"charged_heavy_swing", "contact":"plasma_crush", "branches":["conditional_explosion"], "sustain":"explosion_tail", "special_confirm":"none", "charge":"energy"},
	"weapon_power_fist": {"family":"power_fist", "motion":"thrust", "material":"energy_unarmed", "cadence":"fast", "release":"powered_punch", "contact":"powered_crush", "branches":["conditional_explosion"], "sustain":"explosion_tail", "special_confirm":"none", "charge":"none"},
	"weapon_scythe": {"family":"scythe", "motion":"sweep", "material":"blade", "cadence":"fast", "release":"very_wide_sweep", "contact":"wide_reaping_cut", "branches":["on_hit_damage_growth", "self_health_drain"], "sustain":"wide_cut_tail", "special_confirm":"none", "charge":"short"},
	"weapon_sword": {"family":"sword", "motion":"alternating", "material":"blade", "cadence":"steady", "release":"thrust_sweep_alternation", "contact":"sword_cut", "branches":[], "sustain":"none", "special_confirm":"none", "charge":"none"},
	"weapon_thunder_sword": {"family":"thunder_sword", "motion":"sweep", "material":"electric_blade", "cadence":"steady", "release":"heavy_electric_sweep", "contact":"electric_cut", "branches":["projectiles_on_hit"], "sustain":"electric_projectile_tail", "special_confirm":"none", "charge":"short"},

	# Advanced ranged.
	"weapon_chain_gun": {"family":"chain_gun", "motion":"projectile", "material":"ballistic", "cadence":"automatic", "release":"triple_auto_burst", "contact":"bullet_stream", "branches":["multi_projectile", "pierce", "special_reload"], "sustain":"automatic_texture", "special_confirm":"reload_100", "charge":"none"},
	"weapon_fireball": {"family":"fireball", "motion":"projectile", "material":"fire_magic", "cadence":"slow", "release":"fire_cast", "contact":"fire_explosion", "branches":["explosion", "burn"], "sustain":"flame_tail", "special_confirm":"none", "charge":"fire"},
	"weapon_flamethrower": {"family":"flamethrower", "motion":"projectile", "material":"fire", "cadence":"continuous", "release":"flame_jet", "contact":"flame_grain", "branches":["burn", "pierce"], "sustain":"continuous_flame", "special_confirm":"none", "charge":"none"},
	"weapon_gatling_laser": {"family":"gatling_laser", "motion":"projectile", "material":"energy", "cadence":"automatic", "release":"energy_pulse", "contact":"laser_tick", "branches":["pierce"], "sustain":"automatic_energy_texture", "special_confirm":"none", "charge":"none"},
	"weapon_minigun": {"family":"minigun", "motion":"projectile", "material":"ballistic", "cadence":"automatic", "release":"micro_kick", "contact":"bullet_stream", "branches":[], "sustain":"automatic_texture", "special_confirm":"none", "charge":"none"},
	"weapon_nuclear_launcher": {"family":"nuclear_launcher", "motion":"projectile", "material":"ballistic_explosive", "cadence":"very_slow", "release":"heavy_launch", "contact":"nuclear_explosion", "branches":["explosion"], "sustain":"huge_explosion_tail", "special_confirm":"none", "charge":"arming"},
	"weapon_obliterator": {"family":"obliterator", "motion":"projectile", "material":"energy", "cadence":"very_slow", "release":"charged_energy_release", "contact":"obliteration_pierce", "branches":["pierce"], "sustain":"long_pierce_chain", "special_confirm":"none", "charge":"heavy_energy"},
	"weapon_particle_accelerator": {"family":"particle_accelerator", "motion":"projectile", "material":"energy_fire", "cadence":"very_slow", "release":"particle_release", "contact":"slow_energy_contact", "branches":["pierce", "burn", "slow"], "sustain":"moving_energy_texture", "special_confirm":"none", "charge":"energy"},
	"weapon_potato_thrower": {"family":"potato_thrower", "motion":"projectile", "material":"organic_blunt", "cadence":"slow", "release":"heavy_throw", "contact":"high_knockback_thud", "branches":["health_scaling"], "sustain":"none", "special_confirm":"none", "charge":"short"},
	"weapon_rocket_launcher": {"family":"rocket_launcher", "motion":"projectile", "material":"ballistic_explosive", "cadence":"slow", "release":"rocket_ignition", "contact":"rocket_explosion", "branches":["explosion"], "sustain":"explosion_tail", "special_confirm":"none", "charge":"arming"},
	"weapon_sniper_gun": {"family":"sniper_gun", "motion":"projectile", "material":"ballistic_precision", "cadence":"slow", "release":"precision_kick", "contact":"critical_pierce", "branches":["projectiles_on_hit"], "sustain":"radial_projectile_tail", "special_confirm":"crit", "charge":"focus"},
}

const FALLBACK_PROFILE = {
	"family":"generic", "motion":"projectile", "material":"generic",
	"cadence":"steady", "release":"generic_release", "contact":"generic_contact",
	"branches":[], "sustain":"none", "special_confirm":"none", "charge":"none",
}


func get_profile(weapon_id: String, runtime: Dictionary = {}) -> Dictionary:
	var known = WEAPON_PROFILES.has(weapon_id)
	var profile = FALLBACK_PROFILE.duplicate(true)
	if known:
		profile = _merge(profile, WEAPON_PROFILES[weapon_id])
	var inferred = infer_capabilities(runtime)
	# Broad weapon-set tags (for example "blade") are useful for an unknown
	# weapon, but must not erase a curated identity such as energy_blade.
	if known:
		inferred.erase("material")
	profile = _merge(profile, inferred)
	profile.weapon_id = weapon_id
	profile.known = known
	profile.explicit = ADVANCED_WEAPON_IDS.has(weapon_id)
	profile.branches = _unique_strings(profile.branches)
	return profile


func has_profile(weapon_id: String) -> bool:
	return WEAPON_PROFILES.has(weapon_id)


func has_explicit_profile(weapon_id: String) -> bool:
	return ADVANCED_WEAPON_IDS.has(weapon_id) and WEAPON_PROFILES.has(weapon_id)


func get_known_weapon_ids() -> Array:
	var ids = WEAPON_PROFILES.keys()
	ids.sort()
	return ids


func get_advanced_weapon_ids() -> Array:
	return ADVANCED_WEAPON_IDS.duplicate()


func infer_capabilities(runtime: Dictionary) -> Dictionary:
	var inferred = {"branches": []}
	if runtime.has("motion"):
		inferred.motion = str(runtime.motion)
	elif runtime.has("attack_type"):
		inferred.motion = "thrust" if int(runtime.attack_type) == 0 else "sweep"
	elif bool(runtime.get("is_melee", false)):
		inferred.motion = "thrust"

	var sets = _string_values(runtime.get("weapon_sets", []))
	if "blade" in sets:
		inferred.material = "blade"
	elif "blunt" in sets:
		inferred.material = "blunt"
	elif "fire" in sets:
		inferred.material = "fire"
	elif "unarmed" in sets:
		inferred.material = "unarmed"

	var branches = _string_values(runtime.get("branches", []))
	var effects = _effect_names(runtime.get("effects", []))
	for effect_name in effects:
		if "projectile" in effect_name and "hit" in effect_name:
			branches.append("projectiles_on_hit")
		if "explod" in effect_name:
			branches.append("explosion")
		if "burn" in effect_name:
			branches.append("burn")
		if "one_shot" in effect_name or "instant_kill" in effect_name:
			branches.append("one_shot")
	for capability in ["burning", "explosive", "projectiles_on_hit", "one_shot"]:
		if bool(runtime.get(capability, false)):
			branches.append({"burning":"burn", "explosive":"explosion"}.get(capability, capability))
	if int(runtime.get("piercing", 0)) > 0:
		branches.append("pierce")
	if int(runtime.get("bounce", 0)) > 0:
		branches.append("bounce")
	if int(runtime.get("projectile_count", runtime.get("nb_projectiles", 1))) > 1:
		branches.append("multi_projectile")
	if int(runtime.get("additional_cooldown_every_x_shots", -1)) > 0:
		branches.append("special_reload")
		inferred.special_confirm = "reload"
	inferred.branches = _unique_strings(branches)

	if runtime.has("attack_cycle_seconds"):
		var cycle = float(runtime.attack_cycle_seconds)
		if cycle >= 2.5:
			inferred.cadence = "very_slow"
		elif cycle >= 1.25:
			inferred.cadence = "slow"
		elif cycle <= 0.12:
			inferred.cadence = "continuous"
		elif cycle <= 0.32:
			inferred.cadence = "automatic"
		else:
			inferred.cadence = "steady"
	return inferred


func _merge(base: Dictionary, overlay: Dictionary) -> Dictionary:
	var result = base.duplicate(true)
	var combined_branches = _string_values(result.get("branches", []))
	for key in overlay:
		if key == "branches":
			combined_branches += _string_values(overlay[key])
		else:
			result[key] = overlay[key]
	result.branches = _unique_strings(combined_branches)
	return result


func _effect_names(value) -> Array:
	var names = []
	for effect in _array_value(value):
		if effect is Dictionary:
			for key in ["type", "script", "key", "name"]:
				if effect.has(key):
					names.append(str(effect[key]).to_lower())
		elif effect is Object:
			var effect_script = effect.get_script()
			if effect_script != null:
				names.append(str(effect_script.resource_path).to_lower())
			for property in effect.get_property_list():
				if str(property.name) in ["type", "key", "name"]:
					names.append(str(effect.get(property.name)).to_lower())
		else:
			names.append(str(effect).to_lower())
	return names


func _string_values(value) -> Array:
	var result = []
	for item in _array_value(value):
		result.append(str(item).to_lower())
	return result


func _array_value(value) -> Array:
	if value is Array:
		return value
	if value == null:
		return []
	return [value]


func _unique_strings(values: Array) -> Array:
	var result = []
	for value in values:
		var normalized = str(value)
		if normalized != "" and not result.has(normalized):
			result.append(normalized)
	return result
