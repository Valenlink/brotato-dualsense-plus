extends Reference

# Steam Input exposes the Deck's two LRAs as left/right haptic pads. These
# profiles describe pulse texture, not motor amplitude: perceived strength is
# shaped by on-time, off-time and repetition count.
const PAD_LEFT = 0
const PAD_RIGHT = 1
const MAX_PULSE_US = 60000

const PROFILES = {
	"menu_tick": {"on": 7500, "off": 0, "repeat": 1, "gate": 24},
	"short_pulse": {"on": 12000, "off": 0, "repeat": 1, "gate": 18},
	"medium_impact": {"on": 22000, "off": 7000, "repeat": 2, "gate": 28},
	"heavy_impact": {"on": 42000, "off": 8000, "repeat": 2, "gate": 48},
	"ramp_up": {"on": 12000, "off": 9000, "repeat": 3, "gate": 42},
	"low_rumble": {"on": 18000, "off": 9000, "repeat": 4, "gate": 70},
	"explosion": {"on": 50000, "off": 9000, "repeat": 3, "gate": 65},
	"rhythmic": {"on": 15000, "off": 16000, "repeat": 2, "gate": 45},
	"notification": {"on": 9000, "off": 26000, "repeat": 2, "gate": 50},
	"burst_fire": {"on": 10500, "off": 9000, "repeat": 2, "gate": 18},
	"flame": {"on": 6500, "off": 15000, "repeat": 3, "gate": 55},
	"landing": {"on": 32000, "off": 8000, "repeat": 3, "gate": 60},
	"crowd_impact": {"on": 34000, "off": 7000, "repeat": 3, "gate": 42},
	"kill_impact": {"on": 44000, "off": 9000, "repeat": 3, "gate": 58},
	"charge_tension": {"on": 9000, "off": 12000, "repeat": 3, "gate": 45},
	"thrust_release": {"on": 18000, "off": 0, "repeat": 1, "gate": 22},
	"sweep_release": {"on": 13000, "off": 6500, "repeat": 2, "gate": 20},
}

var _steam = null
var _initialized = false
var _available = false
var _handles = {}
var _last_input_type = -1
var _last_sent_msec = {}
var _last_energy = {}


func initialize(steam_singleton) -> bool:
	if _initialized:
		return _available
	_initialized = true
	_steam = steam_singleton
	if _steam == null:
		return false
	var required = [
		"getControllerForGamepadIndex",
		"triggerRepeatedHapticPulse",
	]
	for method_name in required:
		if not _steam.has_method(method_name):
			return false
	if _steam.has_method("inputInit") and not bool(_steam.inputInit(false)):
		return false
	if _steam.has_method("runFrame"):
		_steam.runFrame()
	_available = true
	return true


func play(device_id: int, pattern_name: String, intensity: float, left_gain: float, right_gain: float) -> bool:
	if not _available:
		return false
	var handle = _get_handle(device_id)
	if handle == 0:
		return false
	var profile = PROFILES.get(pattern_name, PROFILES.medium_impact)
	var energy = clamp(intensity, 0.05, 3.0)
	var played = false
	played = _send_pad(handle, PAD_LEFT, profile, energy * clamp(left_gain, 0.0, 1.25)) or played
	played = _send_pad(handle, PAD_RIGHT, profile, energy * clamp(right_gain, 0.0, 1.25)) or played
	return played


func stop(device_id: int) -> void:
	if not _available or not _steam.has_method("triggerVibration"):
		return
	var handle = _get_handle(device_id)
	if handle != 0:
		_steam.triggerVibration(handle, 0, 0)


func get_last_input_type() -> int:
	return _last_input_type


func get_handle(device_id: int) -> int:
	return _get_handle(device_id)


func _get_handle(device_id: int) -> int:
	if _handles.has(device_id) and int(_handles[device_id]) != 0:
		return int(_handles[device_id])
	var handle = int(_steam.getControllerForGamepadIndex(device_id))
	if handle == 0 and _steam.has_method("getConnectedControllers"):
		var handles = _steam.getConnectedControllers()
		if handles.size() == 1:
			handle = int(handles[0])
	if handle == 0:
		return 0
	_handles[device_id] = handle
	if _steam.has_method("getInputTypeForHandle"):
		_last_input_type = int(_steam.getInputTypeForHandle(handle))
	return handle


func _send_pad(handle: int, pad: int, profile: Dictionary, energy: float) -> bool:
	if energy < 0.06:
		return false
	var now = OS.get_ticks_msec()
	var key = str(handle) + ":" + str(pad)
	var previous_msec = int(_last_sent_msec.get(key, -100000))
	var previous_energy = float(_last_energy.get(key, 0.0))
	if now - previous_msec < int(profile.gate) and energy <= previous_energy * 1.3:
		# Consumed by the Deck path: do not fall back to a second rumble API.
		return true
	# Pulse APIs have no amplitude argument. Shorter duty cycles feel lighter;
	# long on-times and an extra repeat make strong impacts distinct without
	# allowing a continuous fatigue-inducing buzz.
	var strength_curve = clamp(sqrt(energy), 0.32, 1.55)
	var on_usec = int(clamp(float(profile.on) * strength_curve, 2500.0, float(MAX_PULSE_US)))
	var off_usec = int(clamp(float(profile.off) / max(0.65, strength_curve), 0.0, float(MAX_PULSE_US)))
	var repeat_count = int(profile.repeat)
	if energy >= 1.8 and repeat_count >= 2:
		repeat_count = min(repeat_count + 1, 4)
	_steam.triggerRepeatedHapticPulse(handle, pad, on_usec, off_usec, repeat_count, 0)
	_last_sent_msec[key] = now
	_last_energy[key] = energy
	return true
