extends Node



const MOD_DIR = "wangerry-DualSensePlus"

const LOG_NAME = "wangerry-DualSensePlus"



enum Pattern { MENU_TICK, SHORT_PULSE, MEDIUM_IMPACT, HEAVY_IMPACT, RAMP_UP, LOW_RUMBLE, EXPLOSION, RHYTHMIC, NOTIFICATION, BURST_FIRE, FLAME, PARACHUTE_LANDING, SWIM_LANDING }



var PATTERN_DEFS = {

	Pattern.MENU_TICK:      {"weak": 0.15, "strong": 0.45, "duration": 0.06},

	Pattern.SHORT_PULSE:    {"weak": 0.1, "strong": 0.35, "duration": 0.02},

	Pattern.MEDIUM_IMPACT:  {"weak": 0.2, "strong": 0.55, "duration": 0.06},

	Pattern.HEAVY_IMPACT:   {"weak": 0.3, "strong": 0.8, "duration": 0.12},

	Pattern.RAMP_UP:        {"weak": 0.2, "strong": 0.65, "duration": 0.2},

	Pattern.LOW_RUMBLE:     {"weak": 0.1, "strong": 0.4, "duration": 0.3},

	Pattern.EXPLOSION:      {"weak": 0.4, "strong": 0.9, "duration": 0.1},

	Pattern.RHYTHMIC:       {"weak": 0.2, "strong": 0.55, "duration": 0.05},

	Pattern.NOTIFICATION:   {"weak": 0.05, "strong": 0.3, "duration": 0.005},

	Pattern.BURST_FIRE:     {"weak": 0.15, "strong": 0.25, "duration": 0.015},

	Pattern.FLAME:          {"weak": 0.05, "strong": 0.1, "duration": 0.08},

}


var SEQUENCE_DEFS = {
	Pattern.PARACHUTE_LANDING: [
		{"delay": 0.0, "weak": 0.3, "strong": 0.5, "duration": 0.15},
		{"delay": 0.15, "weak": 0.2, "strong": 0.9, "duration": 0.2},
		{"delay": 0.35, "weak": 0.15, "strong": 0.5, "duration": 0.2},
		{"delay": 0.55, "weak": 0.1, "strong": 0.25, "duration": 0.25},
	],
	Pattern.SWIM_LANDING: [
		{"delay": 0.0, "weak": 0.4, "strong": 0.7, "duration": 0.15},
		{"delay": 0.15, "weak": 0.2, "strong": 0.4, "duration": 0.2},
	],
}



var SOUND_VIBRATION_MAP = {

	"level_up": {"pattern": Pattern.RAMP_UP, "mult": 1.0},

	"item_box_pickup": {"pattern": Pattern.SHORT_PULSE, "mult": 0.5},

	"starship_beam_won": {"pattern": Pattern.RAMP_UP, "mult": 1.2},

	"explosion_small_no_tail": {"pattern": Pattern.EXPLOSION, "mult": 1.0},

	"explosion_small_short": {"pattern": Pattern.EXPLOSION, "mult": 0.95},

	"flesh_explosion": {"pattern": Pattern.EXPLOSION, "mult": 0.9},

	"vorpal_one_shot": {"pattern": Pattern.EXPLOSION, "mult": 1.0},

	"zombie_voice_attack_grunt": {"pattern": Pattern.SHORT_PULSE, "mult": 0.5},

	"zombie_voice_general_emote": {"pattern": Pattern.SHORT_PULSE, "mult": 0.5},

	"birth_end_sound": {"pattern": Pattern.NOTIFICATION, "mult": 0.15},

	"end_wave": {"pattern": Pattern.RHYTHMIC, "mult": 0.8},

	"diceroll": {"pattern": Pattern.MENU_TICK, "mult": 0.6},

	"ban_item": {"pattern": Pattern.MENU_TICK, "mult": 0.7},

	"Shield 4": {"pattern": Pattern.SHORT_PULSE, "mult": 0.4},

	"snd_codex_menu_open": {"pattern": Pattern.MENU_TICK, "mult": 0.5},

	"snd_codex_menu_close": {"pattern": Pattern.MENU_TICK, "mult": 0.4},

	"snd_open_profil_menu": {"pattern": Pattern.MENU_TICK, "mult": 0.5},

	"snd_close_profil_menu": {"pattern": Pattern.MENU_TICK, "mult": 0.4},

	"snd_switch_save": {"pattern": Pattern.MENU_TICK, "mult": 0.4},

	"button_press": {"pattern": Pattern.MENU_TICK, "mult": 0.7},

	"button_focus": {"pattern": Pattern.MENU_TICK, "mult": 0.8},

	"inventory_element_focus": {"pattern": Pattern.MENU_TICK, "mult": 0.75},

	"clock_tick": {"pattern": Pattern.MENU_TICK, "mult": 1.15},

	"goldfish": {"pattern": Pattern.NOTIFICATION, "mult": 0.3},

	"cant_buy": {"pattern": Pattern.NOTIFICATION, "mult": 0.3},

	"CGM3_Bubble_Button": {"pattern": Pattern.NOTIFICATION, "mult": 0.2},

	"blobfish": {"pattern": Pattern.NOTIFICATION, "mult": 0.2},

	"hurt_sounds/bullet_impact_body_flesh": {"pattern": Pattern.HEAVY_IMPACT, "mult": 0.95},

	"hurt_sounds/punch_general_body_impact": {"pattern": Pattern.HEAVY_IMPACT, "mult": 0.9},

	"crit_sounds/bullet_impact_metal_light": {"pattern": Pattern.HEAVY_IMPACT, "mult": 1.0},

	"dodge_sounds/whoosh_swish_small_harsh": {"pattern": Pattern.SHORT_PULSE, "mult": 0.35},

	# === Melee Weapons — sharp impact feel ===
	"whoosh_weapon_knife_swing": {"pattern": Pattern.MEDIUM_IMPACT, "mult": 0.55},
	"whoosh_swish_high_big": {"pattern": Pattern.MEDIUM_IMPACT, "mult": 0.55},
	"whoosh_swish_high_fast": {"pattern": Pattern.MEDIUM_IMPACT, "mult": 0.5},
	"whoosh_swish_small_harsh": {"pattern": Pattern.MEDIUM_IMPACT, "mult": 0.4},
	"glass_smashable_small_break": {"pattern": Pattern.SHORT_PULSE, "mult": 0.5},

	# === Ranged Weapons — light machine-gun feel ===
	"gun_shotgun_sawed_off_shot": {"pattern": Pattern.BURST_FIRE, "mult": 1.0},
	"gun_machinegun_auto_heavy": {"pattern": Pattern.BURST_FIRE, "mult": 0.7},
	"gun_pistol_shot": {"pattern": Pattern.BURST_FIRE, "mult": 0.65},
	"gun_submachine_auto_shot": {"pattern": Pattern.BURST_FIRE, "mult": 0.4},
	"gun_silenced_AR_sniper_shot": {"pattern": Pattern.BURST_FIRE, "mult": 0.4},
	"gun_silenced_sniper1_shot": {"pattern": Pattern.BURST_FIRE, "mult": 0.5},
	"gun_silenced_pistol2_shot": {"pattern": Pattern.BURST_FIRE, "mult": 0.4},
	"bow_crossbow_arrow_shoot": {"pattern": Pattern.BURST_FIRE, "mult": 0.3},
	"weapon_fun_pea_shooter": {"pattern": Pattern.BURST_FIRE, "mult": 0.25},
	"weapon_fun_small_zapper": {"pattern": Pattern.BURST_FIRE, "mult": 0.3},
	"taser": {"pattern": Pattern.BURST_FIRE, "mult": 0.35},

	# === Fire/Burn — gentle flame rumble ===
	"fireball_impact_burn": {"pattern": Pattern.FLAME, "mult": 0.5},
	"gas_med_flame_ignite": {"pattern": Pattern.FLAME, "mult": 0.4},
	"gas_small_flame_ignite": {"pattern": Pattern.FLAME, "mult": 0.3},
	"lighter_gas_flame_ignite": {"pattern": Pattern.FLAME, "mult": 0.25},

	"Fire 5 (DPS)": {"pattern": Pattern.FLAME, "mult": 0.4},

	"Madness": {"pattern": Pattern.LOW_RUMBLE, "mult": 0.45},

	"Fear": {"pattern": Pattern.LOW_RUMBLE, "mult": 0.4},

	"metal_small_movement": {"pattern": Pattern.NOTIFICATION, "mult": 0.05},

	"coin_bag_ring_gemstone": {"pattern": Pattern.SHORT_PULSE, "mult": 0.4},

	"water_drop_drip_single": {"pattern": Pattern.NOTIFICATION, "mult": 0.2},

	"cartoon_boing_jump": {"pattern": Pattern.SHORT_PULSE, "mult": 0.4},

	"comedy_bite_chew": {"pattern": Pattern.SHORT_PULSE, "mult": 0.35},

	"bonk_dog_attack": {"pattern": Pattern.SHORT_PULSE, "mult": 0.4},

	"bonk_dog_bark": {"pattern": Pattern.SHORT_PULSE, "mult": 0.4},

	"scapegoat_rising": {"pattern": Pattern.SHORT_PULSE, "mult": 0.4},

	"scapegoat_dying": {"pattern": Pattern.SHORT_PULSE, "mult": 0.4},

	"scapegoat_heal": {"pattern": Pattern.NOTIFICATION, "mult": 0.3},

	"scapegoat_pet": {"pattern": Pattern.SHORT_PULSE, "mult": 0.3},

	"catling_purring": {"pattern": Pattern.LOW_RUMBLE, "mult": 0.3},

	"jellyshield_hit": {"pattern": Pattern.MEDIUM_IMPACT, "mult": 0.6},

	"lootworm_pet": {"pattern": Pattern.SHORT_PULSE, "mult": 0.3},

	"bot_o_mine_pet": {"pattern": Pattern.SHORT_PULSE, "mult": 0.3},

	"doc_moth": {"pattern": Pattern.NOTIFICATION, "mult": 0.25},

	"parachute": {"pattern": Pattern.PARACHUTE_LANDING, "mult": 1.0},

	"swim_landing": {"pattern": Pattern.SWIM_LANDING, "mult": 1.0},

	"sci-fi_code_fail": {"pattern": Pattern.NOTIFICATION, "mult": 0.3},

	"landmine": {"pattern": Pattern.HEAVY_IMPACT, "mult": 0.9},

	"Potion_Grab": {"pattern": Pattern.SHORT_PULSE, "mult": 0.5},

	"step_sounds/Step": {"pattern": Pattern.NOTIFICATION, "mult": 0.8},

	"step_sounds/Swim": {"pattern": Pattern.NOTIFICATION, "mult": 0.6},

	"alien_eyes": {"pattern": Pattern.SHORT_PULSE, "mult": 0.35},

	"bullet_impact_water": {"pattern": Pattern.SHORT_PULSE, "mult": 0.35},

	"punch_grit_wet_impact": {"pattern": Pattern.HEAVY_IMPACT, "mult": 0.9},

	"birth_begin_sound": {"pattern": Pattern.NOTIFICATION, "mult": 0.2},

	"buy": {"pattern": Pattern.MENU_TICK, "mult": 0.7},

	"ui_button_simple_click": {"pattern": Pattern.MENU_TICK, "mult": 0.4},

	"snd_switch_save_display": {"pattern": Pattern.MENU_TICK, "mult": 0.4},

	"blobfish_blink": {"pattern": Pattern.NOTIFICATION, "mult": 0.15},

	"blobfish_move": {"pattern": Pattern.NOTIFICATION, "mult": 0.15},

	"doc_moth_inside_enter_zone": {"pattern": Pattern.NOTIFICATION, "mult": 0.2},

	"doc_moth_outside_exit_zone": {"pattern": Pattern.NOTIFICATION, "mult": 0.2},

	"scapegoat_heal_loop": {"pattern": Pattern.LOW_RUMBLE, "mult": 0.4},

	"gun_silenced_sniper1_shot_04v2": {"pattern": Pattern.BURST_FIRE, "mult": 0.5},

}

var _vibration_enabled = true

var _intensity_mult = 1.0

var _speaker_enabled = true

var _speaker_volume = 0.15

var _lightbar_enabled = true

var _last_vibration_time = {}

var _last_vibration_strength = {}

var _vibration_cooldown_ms = 5

var _lightbar_current = {}
var _lightbar_target = {}
var _lightbar_hp_pct = {}
var _lightbar_overlays = {}
var _lightbar_time = {}
var _lightbar_protected = {}
const TARDIGRADE_COLOR = Color(0.7, 0.2, 0.85)

var _ds5_native = null

var _native_ok = false

var _native_tried = false

var _spkr_ready = false
var _spkr_retry_count = 0
var _spkr_retry_max = 60
var _capture = null


func _ready():
	pause_mode = Node.PAUSE_MODE_PROCESS

	var mod_data = ModLoaderMod.get_mod_data("wangerry-DualSensePlus")
	if mod_data != null and mod_data.manifest != null:
		var config = mod_data.manifest.get_config()
		if config != null:
			_vibration_enabled = config.get("vibration_enabled") if config.get("vibration_enabled") != null else true
			_intensity_mult = config.get("vibration_intensity") if config.get("vibration_intensity") != null else 1.0

	# Start-up vibration
	var joypads = Input.get_connected_joypads()
	if not joypads.empty():
		for device_id in joypads:
			Input.start_joy_vibration(device_id, 0.4, 0.6, 0.15)
			_record_vibration_time(device_id, 0.6)

	# Setup AudioEffectCapture on "Sound" bus
	_setup_capture()

	# Early diagnostic: try loading native DLL now (not just in _process)
	# so any loading errors show up immediately in the log
	call_deferred("_diag_check_native")


func _diag_check_native():
	var nat = _get_native()
	if nat == null:
		ModLoaderLog.error("[DS5] NATIVE DLL NOT AVAILABLE — lightbar and speaker will NOT work. Vibration only.", LOG_NAME)
	else:
		ModLoaderLog.info("[DS5] Native DLL ready — lightbar and speaker available.", LOG_NAME)
		# Pre-open speaker early so it's ready when game audio starts
		if _speaker_enabled:
			var mix_rate = AudioServer.get_mix_rate()
			if nat.ds5_mixer_open(0, mix_rate):
				_spkr_ready = true
				ModLoaderLog.info("[DS5] Speaker pre-opened at " + str(mix_rate) + " Hz", LOG_NAME)


func _setup_capture():
	var bus_idx = AudioServer.get_bus_index("Sound")
	if bus_idx < 0:
		ModLoaderLog.error("[DS5] Sound bus not found", LOG_NAME)
		return

	_capture = AudioEffectCapture.new()
	_capture.buffer_length = 0.05
	AudioServer.add_bus_effect(bus_idx, _capture)

	var mix_rate = AudioServer.get_mix_rate()
	ModLoaderLog.info("[DS5] AudioEffectCapture added to Sound bus, mix_rate=" + str(mix_rate), LOG_NAME)


func _process(_delta):
	_process_lightbar(_delta)

	if not _speaker_enabled:
		return
	var nat = _get_native()
	if nat == null:
		return

	if not _spkr_ready:
		_spkr_retry_count += 1
		var mix_rate = AudioServer.get_mix_rate()
		if nat.ds5_mixer_open(0, mix_rate):
			_spkr_ready = true
			_spkr_retry_count = 0
			ModLoaderLog.info("[DS5] Speaker opened at " + str(mix_rate) + " Hz", LOG_NAME)
			# Fall through to process audio immediately
		else:
			if _spkr_retry_count == 1 or _spkr_retry_count % 60 == 0:
				ModLoaderLog.error("[DS5] Speaker open failed (retry " + str(_spkr_retry_count) + "/" + str(_spkr_retry_max) + ") — is DualSense speaker device available in Windows Sound settings?", LOG_NAME)
			if _spkr_retry_count >= _spkr_retry_max:
				ModLoaderLog.error("[DS5] Speaker failed after " + str(_spkr_retry_max) + " retries, giving up. Check Windows Sound control panel for 'DualSense Wireless Controller' output device.", LOG_NAME)
				_speaker_enabled = false
			return

	if _capture != null:
		var frames = _capture.get_frames_available()
		if frames > 0:
			var buffer = _capture.get_buffer(frames)
			if buffer.size() > 0:
				nat.ds5_mixer_write(0, buffer, _speaker_volume)

	nat.ds5_mixer_flush(0, _delta)


func _match_sound_path(path: String):

	var lower = path.to_lower()

	if "resources/music/" in lower:

		return null

	for keyword in SOUND_VIBRATION_MAP:

		if keyword.to_lower() in lower:

			return SOUND_VIBRATION_MAP[keyword]

	return null



func trigger_vibration_by_sound(sound_path: String, is_2d: bool, position = null, sound_resource = null, vol_db = 0.0, pitch_rand = 0.0):
	# Speaker handled by AudioEffectCapture in _process()
	# Vibration
	if not _vibration_enabled:
		return
	var cfg = _match_sound_path(sound_path)
	if cfg == null:
		return
	var joypads = Input.get_connected_joypads()
	if joypads.empty():
		return
	
	# Check if this is a sequence pattern
	if SEQUENCE_DEFS.has(cfg.pattern):
		_trigger_sequence(cfg.pattern, cfg.mult, joypads)
		return
	
	for device_id in joypads:
		var w = clamp(PATTERN_DEFS[cfg.pattern].weak * cfg.mult * _intensity_mult, 0.0, 1.0)
		var s = clamp(PATTERN_DEFS[cfg.pattern].strong * cfg.mult * _intensity_mult, 0.0, 1.0)
		var d = PATTERN_DEFS[cfg.pattern].duration
		if _is_on_cooldown(device_id, s):
			continue
		if is_2d and position != null and typeof(position) == TYPE_VECTOR2:
			var st = _compute_stereo(position, w, s); w = st.w; s = st.s
		if w < 0.02 and s < 0.02:
			continue
		Input.start_joy_vibration(device_id, w, s, d)
		_record_vibration_time(device_id, s)
		if cfg.pattern == Pattern.RHYTHMIC:
			_trigger_rhythmic(device_id, w, s)
		if "end_wave" in sound_path.to_lower():
			lightbar_reset(0)
func _compute_stereo(pos: Vector2, bw: float, bs: float):

	var pp = _get_player_pos()

	if pp == null:

		return {"w": bw, "s": bs}

	var offset = pos - pp

	var dist = offset.length()

	if dist > 500.0:

		return {"w": 0.0, "s": 0.0}

	var df = 1.0 - (dist / 500.0)

	var pan = clamp(offset.x / 500.0, -1.0, 1.0)

	return {"w": bw * df * clamp(1.0 - pan, 0.0, 1.0), "s": bs * df * clamp(1.0 + pan, 0.0, 1.0)}



func _get_player_pos():

	var tree = get_tree()

	if tree == null: return null

	var players = tree.get_nodes_in_group("player")

	if players.size() > 0: return players[0].global_position

	return null



func _is_on_cooldown(device_id: int, new_strong: float):

	if not _last_vibration_time.has(device_id): return false

	if OS.get_ticks_msec() - _last_vibration_time[device_id] >= _vibration_cooldown_ms: return false

	var last = _last_vibration_strength.get(device_id, 0.0)

	if new_strong > last * 1.5 and new_strong > 0.2: return false

	return true



func _record_vibration_time(device_id: int, strong_val: float):

	_last_vibration_time[device_id] = OS.get_ticks_msec()

	if strong_val > 0: _last_vibration_strength[device_id] = strong_val



func _trigger_rhythmic(device_id: int, w: float, s: float):

	var t = Timer.new(); t.one_shot = false; t.wait_time = 0.12; add_child(t)

	t.connect("timeout", self, "_on_rhythmic_tick", [t, device_id, w, s, 2]); t.start()



func _on_rhythmic_tick(timer: Timer, device_id: int, w: float, s: float, remaining: int):

	Input.stop_joy_vibration(device_id)

	Input.start_joy_vibration(device_id, w, s, PATTERN_DEFS[Pattern.RHYTHMIC].duration)

	var n = remaining - 1

	if n <= 0: timer.queue_free()

	else: timer.disconnect("timeout", self, "_on_rhythmic_tick"); timer.connect("timeout", self, "_on_rhythmic_tick", [timer, device_id, w, s, n])


func _trigger_sequence(pattern: int, mult: float, joypads: Array):
	if not SEQUENCE_DEFS.has(pattern):
		return
	var stages = SEQUENCE_DEFS[pattern]
	for stage in stages:
		var t = Timer.new()
		t.one_shot = true
		t.wait_time = stage.delay
		add_child(t)
		t.connect("timeout", self, "_on_sequence_stage", [t, stage, mult, joypads])
		t.start()


func _on_sequence_stage(timer: Timer, stage: Dictionary, mult: float, joypads: Array):
	timer.queue_free()
	if not _vibration_enabled:
		return
	for device_id in joypads:
		var w = clamp(stage.weak * mult * _intensity_mult, 0.0, 1.0)
		var s = clamp(stage.strong * mult * _intensity_mult, 0.0, 1.0)
		if w < 0.02 and s < 0.02:
			continue
		Input.start_joy_vibration(device_id, w, s, stage.duration)
		_record_vibration_time(device_id, s)


func _process_lightbar(_delta):
	if not _lightbar_enabled:
		return
	var nat = _get_native()
	if nat == null:
		return

	for pi in _lightbar_target.keys():
		if not _lightbar_time.has(pi):
			_lightbar_time[pi] = 0.0
		_lightbar_time[pi] += _delta

		var base_color = _lightbar_target.get(pi, Color(0.0, 1.0, 0.0))
		var hp_pct = _lightbar_hp_pct.get(pi, 1.0)

		if _lightbar_protected.get(pi, false):
			base_color = TARDIGRADE_COLOR

		var breathe = 0.85 + sin(_lightbar_time[pi] * 0.5 * PI * 2.0) * 0.15
		var color = Color(base_color.r * breathe, base_color.g * breathe, base_color.b * breathe)

		if hp_pct <= 0.25 and hp_pct > 0.0 and not _lightbar_protected.get(pi, false):
			var freq = lerp(1.0, 4.0, 1.0 - (hp_pct / 0.25))
			var pulse = (sin(_lightbar_time[pi] * freq * PI * 2.0) + 1.0) * 0.5
			var intensity = lerp(0.3, 1.0, pulse)
			color = Color(color.r * intensity, color.g * intensity, color.b * intensity)

		if _lightbar_overlays.has(pi):
			var overlays = _lightbar_overlays[pi]
			var i = overlays.size() - 1
			while i >= 0:
				var ov = overlays[i]
				ov.alpha -= _delta / ov.duration
				if ov.alpha <= 0.0:
					overlays.remove(i)
				else:
					color = color.linear_interpolate(ov.color, ov.alpha)
				i -= 1
			if overlays.empty():
				_lightbar_overlays.erase(pi)

		var current = _lightbar_current.get(pi, Color(-1.0, -1.0, -1.0))
		var lerp_speed = 5.0
		color = current.linear_interpolate(color, clamp(_delta * lerp_speed, 0.0, 1.0))

		if abs(color.r - current.r) > 0.005 or abs(color.g - current.g) > 0.005 or abs(color.b - current.b) > 0.005:
			_lightbar_current[pi] = color
			nat.ds5_set_lightbar(pi, color.r, color.g, color.b)


func lightbar_reset(player_index: int = 0):
	_lightbar_target[player_index] = Color(0.0, 1.0, 0.0)
	_lightbar_hp_pct[player_index] = 1.0
	_lightbar_overlays.erase(player_index)


func _hp_to_color(pct: float):
	if pct >= 0.5: return Color(1.0, 0.85, 0.0).linear_interpolate(Color(0.0, 1.0, 0.0), (pct - 0.5) / 0.5)
	elif pct >= 0.25: return Color(1.0, 0.1, 0.0).linear_interpolate(Color(1.0, 0.85, 0.0), (pct - 0.25) / 0.25)
	else: return Color(1.0, 0.0, 0.1).linear_interpolate(Color(1.0, 0.1, 0.0), pct / 0.25)


func update_lightbar_hp(player_index: int, current_hp: int, max_hp: int):
	if not _lightbar_enabled: return
	var pct = float(current_hp) / float(max(max_hp, 1))
	_lightbar_hp_pct[player_index] = pct
	_lightbar_target[player_index] = _hp_to_color(pct)


func update_lightbar_protection(player_index: int, has_prot: bool):
	_lightbar_protected[player_index] = has_prot


func _add_overlay(player_index: int, color: Color, duration: float):
	if not _lightbar_overlays.has(player_index):
		_lightbar_overlays[player_index] = []
	_lightbar_overlays[player_index].append({"color": color, "duration": duration, "alpha": 1.0})


func lightbar_shield_flash(player_index: int):
	_add_overlay(player_index, Color(1.0, 0.85, 0.2), 0.4)


func lightbar_damage_flash(player_index: int):
	_add_overlay(player_index, Color(1.0, 1.0, 1.0), 0.15)


func lightbar_dodge_flash(player_index: int):
	_add_overlay(player_index, Color(0.3, 0.5, 1.0), 0.2)



func _get_native():

	if _native_tried:

		return _ds5_native if _native_ok else null

	_native_tried = true

	var tmp_dir = OS.get_user_data_dir().plus_file("ds5_tmp")
	var dll_path = tmp_dir.plus_file("libds5_native.dll")
	var gdnlib_path = tmp_dir.plus_file("ds5_native.gdnlib")
	var gdns_path = tmp_dir.plus_file("ds5_native.gdns")

	dll_path = dll_path.replace("\\", "/")
	gdnlib_path = gdnlib_path.replace("\\", "/")
	gdns_path = gdns_path.replace("\\", "/")

	var f = File.new()
	var need_copy = not f.file_exists(dll_path)
	var need_gdnlib = not f.file_exists(gdnlib_path)
	var need_gdns = not f.file_exists(gdns_path)

	if need_copy or need_gdnlib or need_gdns:
		var vfs_dll = "res://mods-unpacked/" + MOD_DIR + "/gdnative/build/libds5_native.dll"
		if not f.file_exists(vfs_dll):
			ModLoaderLog.error("[DS5] DLL not found in mod: " + vfs_dll, LOG_NAME)
			return null

		var dir = Directory.new()
		if not dir.dir_exists(tmp_dir):
			dir.make_dir_recursive(tmp_dir)

		if need_copy:
			var src = File.new()
			src.open(vfs_dll, File.READ)
			var dst = File.new()
			dst.open(dll_path, File.WRITE)
			dst.store_buffer(src.get_buffer(src.get_len()))
			src.close()
			dst.close()
			ModLoaderLog.info("[DS5] DLL copied to: " + dll_path, LOG_NAME)

		# Always regenerate .gdnlib to ensure path is correct
		var gdnlib = File.new()
		gdnlib.open(gdnlib_path, File.WRITE)
		gdnlib.store_line("[gd_resource type=\"GDNativeLibrary\" load_steps=2 format=2]")
		gdnlib.store_line("")
		gdnlib.store_line("[entry]")
		gdnlib.store_line("Windows.64=\"" + dll_path + "\"")
		gdnlib.store_line("")
		gdnlib.store_line("[dependencies]")
		gdnlib.store_line("Windows.64=[  ]")
		gdnlib.close()

		# Always regenerate .gdns to ensure gdnlib path is correct
		var gdns = File.new()
		gdns.open(gdns_path, File.WRITE)
		gdns.store_line("[gd_resource type=\"NativeScript\" load_steps=2 format=2]")
		gdns.store_line("")
		gdns.store_line("[ext_resource path=\"" + gdnlib_path + "\" type=\"GDNativeLibrary\" id=1]")
		gdns.store_line("")
		gdns.store_line("[resource]")
		gdns.store_line("resource_name=\"DS5Native\"")
		gdns.store_line("class_name=\"DS5Native\"")
		gdns.store_line("library=ExtResource( 1 )")
		gdns.close()
		ModLoaderLog.info("[DS5] GDNative config regenerated in: " + tmp_dir, LOG_NAME)

	if not f.file_exists(dll_path):
		ModLoaderLog.error("[DS5] DLL not found at: " + dll_path, LOG_NAME)
		return null

	var s = load(gdns_path)
	if s == null:
		ModLoaderLog.error("[DS5] Failed to load GDNative script: " + gdns_path + " — DLL may be missing dependencies (hidapi.dll?) or corrupt", LOG_NAME)
		return null

	_ds5_native = Reference.new()
	_ds5_native.set_script(s)

	if _ds5_native.has_method("ds5_set_lightbar"):
		_native_ok = true
		ModLoaderLog.info("[DS5] Native DLL loaded successfully, methods verified", LOG_NAME)
	else:
		ModLoaderLog.error("[DS5] Native DLL loaded but GDNative methods NOT registered! Library init may have crashed (hid_init?). Lightbar and speaker will not work.", LOG_NAME)

	return _ds5_native



func _set_lightbar(device_id: int, r: float, g: float, b: float):

	var nat = _get_native()

	if nat == null: return

	nat.ds5_set_lightbar(device_id, r, g, b)



func trigger_vibration(pattern: int, device_id: int = 0, mult: float = 1.0):

	if not _vibration_enabled: return

	var d = PATTERN_DEFS.get(pattern)

	if d == null: return

	if _is_on_cooldown(device_id, d.strong * mult): return

	var w = clamp(d.weak * mult * _intensity_mult, 0.0, 1.0)

	var s = clamp(d.strong * mult * _intensity_mult, 0.0, 1.0)

	Input.start_joy_vibration(device_id, w, s, d.duration)

	_record_vibration_time(device_id, s)



func stop_all_vibration():

	for device_id in Input.get_connected_joypads():

		Input.stop_joy_vibration(device_id)


func trigger_parachute_landing(player_index: int = 0):
	if not _vibration_enabled:
		return
	var joypads = Input.get_connected_joypads()
	if joypads.empty():
		return
	ModLoaderLog.info("[DS5-VIB] Parachute landing sequence", LOG_NAME)
	_trigger_sequence(Pattern.PARACHUTE_LANDING, 1.0, joypads)


