extends SceneTree


func _init() -> void:
	var mixer_script = load("res://scripts/ds5_combat_mixer.gd")
	_assert(mixer_script != null, "combat mixer script must load")
	var mixer = Reference.new()
	mixer.set_script(mixer_script)

	_test_single_weapon_keeps_direct_contact(mixer)
	mixer.reset()
	_test_dps_weight_is_compressed(mixer)
	mixer.reset()
	_test_six_weapon_salvo_is_bounded(mixer)
	mixer.reset()
	_test_twelve_weapon_salvo_is_bounded(mixer)
	mixer.reset()
	_test_mixed_twelve_weapon_loadout_is_bounded(mixer)
	mixer.reset()
	_test_key_event_survives_density(mixer)
	mixer.reset()
	_test_generalist_3_3_keeps_melee_anchor(mixer)
	mixer.reset()
	_test_only_one_charge_leads(mixer)
	print("DS5 combat mixer tests passed")
	quit(0)


func _test_single_weapon_keeps_direct_contact(mixer) -> void:
	mixer.register_weapon(0, 1, "hammer", 50.0, 0)
	var shaped = mixer.shape_event("combat_contact", 0, {"source_id": 1, "family": "hammer", "salience": 1.0}, 100)
	_assert(bool(shaped.play), "a single weapon contact must play")
	_assert(str(shaped.lane) == "foreground", "a single weapon contact must remain foreground")
	_assert(float(shaped.mult) >= 0.95, "a single weapon must not be needlessly attenuated")


func _test_dps_weight_is_compressed(mixer) -> void:
	mixer.register_weapon(0, 1, "automatic", 1000.0, 0)
	mixer.register_weapon(0, 2, "heavy", 10.0, 0)
	var automatic = mixer.shape_event("combat_contact", 0, {"source_id": 1, "family": "automatic", "salience": 1.0}, 100)
	var heavy = mixer.shape_event("combat_contact", 0, {"source_id": 2, "family": "heavy", "salience": 1.0, "special": true}, 200)
	_assert(float(automatic.mult) < 1.35, "high DPS weapon weight must be compressed")
	_assert(bool(heavy.play), "low DPS special weapon must not be starved")
	_assert(float(heavy.mult) >= 0.4, "low DPS weapon needs a usable floor")


func _test_six_weapon_salvo_is_bounded(mixer) -> void:
	var played = 0
	for source_id in range(1, 7):
		mixer.register_weapon(0, source_id, "stick", 20.0, 0)
		var shaped = mixer.shape_event("combat_contact", 0, {"source_id": source_id, "family": "stick", "salience": 0.7}, 100 + source_id * 2)
		if bool(shaped.play):
			played += 1
	_assert(played <= 3, "six identical weapons must render at most three perceptual peaks")


func _test_twelve_weapon_salvo_is_bounded(mixer) -> void:
	var played = 0
	for source_id in range(1, 13):
		mixer.register_weapon(0, source_id, "stick", 20.0, 0)
		var shaped = mixer.shape_event("combat_contact", 0, {"source_id": source_id, "family": "stick", "salience": 0.7}, 100 + source_id * 2)
		if bool(shaped.play):
			played += 1
	_assert(played <= 3, "twelve identical weapons must render at most three perceptual peaks")


func _test_mixed_twelve_weapon_loadout_is_bounded(mixer) -> void:
	var played = 0
	var foreground = 0
	for source_id in range(1, 13):
		mixer.register_weapon(0, source_id, "family_" + str(source_id), 20.0 + source_id, 0)
		var shaped = mixer.shape_event("combat_contact", 0, {"source_id": source_id, "family": "family_" + str(source_id), "salience": 0.65, "energy": 0.65}, 100 + source_id)
		if bool(shaped.play):
			played += 1
			if str(shaped.lane) == "foreground":
				foreground += 1
	_assert(played < 12, "energy budget must suppress a fully overlapping mixed loadout")
	_assert(foreground <= 2, "mixed loadout must not create many simultaneous foreground voices")


func _test_key_event_survives_density(mixer) -> void:
	for index in range(8):
		mixer.shape_event("combat_contact", 0, {"source_id": index + 1, "family": "automatic", "salience": 1.0}, index * 3)
	var key = mixer.shape_event("combat_contact", 0, {"source_id": 99, "family": "nuclear", "salience": 1.4, "kills": 1, "special": true}, 30)
	_assert(bool(key.play), "kill/special event must survive a saturated background")


func _test_generalist_3_3_keeps_melee_anchor(mixer) -> void:
	# A realistic mixed volley can deliver all three ranged phases before the
	# melee hitboxes connect. The tactile melee contact must not disappear just
	# because ranged release/contact events filled the shared energy window.
	for source_id in range(1, 4):
		mixer.register_weapon(0, source_id, "ranged_" + str(source_id), 240.0, 0, "ranged")
	for source_id in range(4, 7):
		mixer.register_weapon(0, source_id, "melee_" + str(source_id), 40.0, 0, "melee")
	for source_id in range(1, 4):
		mixer.shape_event("weapon_release", 0, {"source_id":source_id, "family":"ranged_" + str(source_id), "detail":"ranged", "energy":0.9}, 100 + source_id * 2)
	for source_id in range(1, 4):
		mixer.shape_event("combat_contact", 0, {"source_id":source_id, "family":"ranged_" + str(source_id), "detail":"ranged", "energy":0.8}, 112 + source_id * 2)
	var melee_peaks = 0
	for source_id in range(4, 7):
		var shaped = mixer.shape_event("combat_contact", 0, {"source_id":source_id, "family":"melee_" + str(source_id), "detail":"melee", "energy":0.9}, 124 + source_id * 2)
		if bool(shaped.play) and str(shaped.lane) == "foreground" and float(shaped.mult) >= 0.55:
			melee_peaks += 1
	_assert(melee_peaks == 1, "3+3 mixed loadout must keep one bounded melee foreground contact")


func _test_only_one_charge_leads(mixer) -> void:
	var first = mixer.shape_event("weapon_charge", 0, {"source_id": 1, "family": "nuclear"}, 100)
	var second = mixer.shape_event("weapon_charge", 0, {"source_id": 2, "family": "obliterator"}, 120)
	var later = mixer.shape_event("weapon_charge", 0, {"source_id": 2, "family": "obliterator"}, 400)
	_assert(bool(first.play), "first charge should play")
	_assert(not bool(second.play), "overlapping charge from another weapon should be suppressed")
	_assert(bool(later.play), "charge should become available after arbitration window")


func _assert(condition: bool, message: String) -> void:
	assert(condition, message)
