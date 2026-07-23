extends SceneTree

const EXPECTED_WEAPON_IDS = [
	"weapon_bloody_vorpal", "weapon_cacti_club", "weapon_chain_gun", "weapon_chopper",
	"weapon_circular_saw", "weapon_claw", "weapon_crossbow", "weapon_dagger",
	"weapon_dextroyer", "weapon_double_barrel_shotgun", "weapon_drill", "weapon_excalibur",
	"weapon_fighting_stick", "weapon_fireball", "weapon_fist", "weapon_flamethrower",
	"weapon_flaming_brass_knuckles", "weapon_gatling_laser", "weapon_ghost_axe",
	"weapon_ghost_flint", "weapon_ghost_scepter", "weapon_hammer", "weapon_hand",
	"weapon_hatchet", "weapon_icicle", "weapon_jousting_lance", "weapon_knife",
	"weapon_laser_gun", "weapon_lightning_shiv", "weapon_medical_gun", "weapon_minigun",
	"weapon_nuclear_launcher", "weapon_obliterator", "weapon_particle_accelerator",
	"weapon_pistol", "weapon_plank", "weapon_plasma_sledgehammer", "weapon_potato_thrower",
	"weapon_power_fist", "weapon_pruner", "weapon_rail_gun", "weapon_revolver",
	"weapon_rock", "weapon_rocket_launcher", "weapon_scissors", "weapon_screwdriver",
	"weapon_scythe", "weapon_sharp_tooth", "weapon_shredder", "weapon_shuriken",
	"weapon_slingshot", "weapon_smg", "weapon_sniper_gun", "weapon_spear",
	"weapon_spiky_shield", "weapon_stick", "weapon_sword", "weapon_taser",
	"weapon_thunder_sword", "weapon_torch", "weapon_wand", "weapon_wrench",
]

const EXPECTED_ADVANCED_IDS = [
	"weapon_bloody_vorpal", "weapon_chain_gun", "weapon_circular_saw", "weapon_dextroyer",
	"weapon_drill", "weapon_excalibur", "weapon_fireball", "weapon_flamethrower",
	"weapon_flaming_brass_knuckles", "weapon_gatling_laser", "weapon_hammer",
	"weapon_minigun", "weapon_nuclear_launcher", "weapon_obliterator",
	"weapon_particle_accelerator", "weapon_plasma_sledgehammer", "weapon_potato_thrower",
	"weapon_power_fist", "weapon_rocket_launcher", "weapon_scythe", "weapon_sniper_gun",
	"weapon_sword", "weapon_thunder_sword",
]


func _init() -> void:
	_test_weapon_extension_uses_optional_melee_property_safely()
	var profile_script = load("res://scripts/ds5_weapon_profiles.gd")
	_assert(profile_script != null, "weapon profile script must load")
	var profiles = Reference.new()
	profiles.set_script(profile_script)

	var known_ids = profiles.get_known_weapon_ids()
	var expected_ids = EXPECTED_WEAPON_IDS.duplicate()
	expected_ids.sort()
	_assert(known_ids.size() == 62, "exactly 62 game weapon ids must be covered")
	_assert(known_ids == expected_ids, "profile ids must match the audited game resource ids")
	for weapon_id in expected_ids:
		_assert(profiles.has_profile(weapon_id), weapon_id + " is missing")
		var profile = profiles.get_profile(weapon_id)
		_assert(bool(profile.known), weapon_id + " must resolve as known")
		for field in profiles.REQUIRED_FIELDS:
			_assert(profile.has(field), weapon_id + " is missing field " + field)
		_assert(profile.branches is Array, weapon_id + " branches must be an Array")
		_assert(not profile.has("damage"), weapon_id + " must not freeze runtime damage")
		_assert(not profile.has("cooldown"), weapon_id + " must not freeze runtime cooldown")

	var advanced_ids = profiles.get_advanced_weapon_ids()
	advanced_ids.sort()
	var expected_advanced = EXPECTED_ADVANCED_IDS.duplicate()
	expected_advanced.sort()
	_assert(advanced_ids == expected_advanced, "all 23 audited advanced weapons must be listed")
	for weapon_id in expected_advanced:
		_assert(profiles.has_explicit_profile(weapon_id), weapon_id + " needs an explicit advanced profile")
		_assert(bool(profiles.get_profile(weapon_id).explicit), weapon_id + " must report explicit=true")

	_assert_profile(profiles.get_profile("weapon_stick"), "thrust", "wood_blunt", "stick")
	var cacti = profiles.get_profile("weapon_cacti_club")
	_assert_profile(cacti, "sweep", "wood_blunt", "spiked_club")
	_assert(cacti.branches.has("projectiles_on_hit"), "cacti club must expose its spike branch")

	var dextroyer = profiles.get_profile("weapon_dextroyer")
	for branch in ["conditional_explosion", "projectiles_on_hit", "bounce", "homing"]:
		_assert(dextroyer.branches.has(branch), "dextroyer missing " + branch)
	_assert(dextroyer.charge == "energy", "dextroyer must retain an energy wind-up")

	var sniper = profiles.get_profile("weapon_sniper_gun")
	_assert(sniper.branches.has("projectiles_on_hit"), "sniper must expose radial follow-up shots")
	_assert(sniper.special_confirm == "crit", "sniper needs critical-hit confirmation")

	var nuclear = profiles.get_profile("weapon_nuclear_launcher")
	_assert(nuclear.branches.has("explosion"), "nuclear launcher must expose explosion")
	_assert(nuclear.charge == "arming", "nuclear launcher must expose arming charge")
	_assert(nuclear.contact == "nuclear_explosion", "nuclear contact must remain distinctive")

	var chain_gun = profiles.get_profile("weapon_chain_gun")
	_assert(chain_gun.release == "triple_auto_burst", "chain gun must retain three-shot release")
	_assert(chain_gun.special_confirm == "reload_100", "chain gun must retain its 100-shot reload")
	_assert(chain_gun.branches.has("special_reload"), "chain gun reload branch missing")

	var inferred = profiles.get_profile("weapon_pistol", {
		"attack_cycle_seconds": 0.1,
		"piercing": 2,
		"bounce": 1,
		"nb_projectiles": 4,
		"effects": [
			{"script":"projectiles_on_hit_effect.gd"},
			{"key":"effect_burning"},
			"exploding_effect.gd",
		],
	})
	_assert(inferred.cadence == "continuous", "runtime attack speed must update cadence")
	for branch in ["pierce", "bounce", "multi_projectile", "projectiles_on_hit", "burn", "explosion"]:
		_assert(inferred.branches.has(branch), "runtime inference missing " + branch)

	var unknown = profiles.get_profile("weapon_future_unknown", {
		"is_melee": true,
		"attack_type": 1,
		"weapon_sets": ["blunt"],
		"explosive": true,
	})
	_assert(not bool(unknown.known), "unknown weapon must not masquerade as known")
	_assert(not bool(unknown.explicit), "unknown weapon must not be explicit")
	_assert_profile(unknown, "sweep", "blunt", "generic")
	_assert(unknown.branches.has("explosion"), "unknown runtime effects need safe inference")

	print("DS5 weapon profile tests passed")
	quit(0)


func _test_weapon_extension_uses_optional_melee_property_safely() -> void:
	var file = File.new()
	_assert(file.open("res://extensions/weapon_vibration_ext.gd", File.READ) == OK, "weapon extension source must be readable")
	var source = file.get_as_text()
	file.close()
	_assert('const DS5_MOD_ROOT = "res://mods-unpacked/wangerry-DualSensePlus"' in source, "weapon helpers must resolve from the mounted mod root")
	_assert(not "get_script().resource_path.get_base_dir()" in source, "the installed extension script path must not be mistaken for the mod root")
	_assert("var attack_type = get(\"next_attack_type\")" in source, "base Weapon extension must dynamically read the MeleeWeapon-only property")
	_assert(not "int(next_attack_type)" in source, "base Weapon extension must not directly reference a MeleeWeapon-only property")


func _assert_profile(profile: Dictionary, motion: String, material: String, family: String) -> void:
	_assert(profile.motion == motion, str(profile.weapon_id) + " motion mismatch")
	_assert(profile.material == material, str(profile.weapon_id) + " material mismatch")
	_assert(profile.family == family, str(profile.weapon_id) + " family mismatch")


func _assert(condition: bool, message: String) -> void:
	assert(condition, message)
