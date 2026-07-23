extends Node

const MOD_DIR = "wangerry-DualSensePlus"
const LOG_NAME = "wangerry-DualSensePlus"
const VIBRATION_DEFAULTS_MIGRATION_KEY = "vibration_defaults_restored_to_v1"
const REDUCED_VIBRATION_DEFAULTS = {
	"menu_strength": 0.8,
	"shop_strength": 0.9,
	"battle_melee_strength": 0.9,
	"battle_ranged_strength": 0.8,
	"battle_fire_strength": 0.7,
	"battle_notification_strength": 0.6,
}
const VIBRATION_LEGACY_KEYS = {
	"menu_strength": "vibration_menu_intensity",
	"shop_strength": "vibration_shop_intensity",
	"battle_melee_strength": "vibration_battle_melee_intensity",
	"battle_ranged_strength": "vibration_battle_ranged_intensity",
	"battle_fire_strength": "vibration_battle_fire_intensity",
	"battle_notification_strength": "vibration_battle_notification_intensity",
}

var mod_dir_path = ""


func _init() -> void:
	mod_dir_path = ModLoaderMod.get_unpacked_dir().plus_file(MOD_DIR)

	# Script extensions must be registered during ModLoader initialization so
	# derived game classes are reloaded against the event-driven hooks.
	# Brotato's macOS package keeps several Unit descendants as bytecode without
	# their source .gd files. Extending the shared Unit base makes Mod Loader
	# reload that incomplete tree; failed Player extensions then leave a null
	# base script and Godot crashes in the loader. Keep the event-driven Unit hit
	# hook on platforms where the packaged inheritance tree is reloadable.
	if OS.get_name() == "OSX":
		ModLoaderLog.warning("macOS compatibility mode: Unit hit extension disabled; using weapon and sound event bridges.", LOG_NAME)
	else:
		_install_extension("extensions/unit_vibration_ext.gd", "Unit vibration bus")
	_install_extension("extensions/weapon_vibration_ext.gd", "Weapon vibration bus")
	_install_extension("extensions/sound_manager_ext.gd", "Supplemental SoundManager vibration")
	_install_extension("extensions/sound_manager_2d_ext.gd", "Supplemental SoundManager2D vibration")
	_install_extension("extensions/player_ext.gd", "Player")


func _ready() -> void:
	ModLoaderLog.info("DualSensePlus loaded.", LOG_NAME)
	_add_ds5_vibration_manager()
	_add_ds5_vibration_bus()
	_add_ds5_settings_tab_manager()
	# A newly enabled Workshop mod is added to the active user profile after mod
	# initialization. Setting its current config synchronously races that update
	# and produces "mod not found in mod_list"; defer until the profile is ready.
	call_deferred("_ensure_default_config")


func _install_extension(rel_path: String, name: String) -> void:
	var full = mod_dir_path.plus_file(rel_path)
	var file = File.new()
	if file.file_exists(full):
		ModLoaderMod.install_script_extension(full)
		ModLoaderLog.info(name + " extension installed.", LOG_NAME)
	else:
		ModLoaderLog.error("Missing " + name + " extension: " + full, LOG_NAME)


func _add_ds5_vibration_manager() -> void:
	var script_path = mod_dir_path.plus_file("scripts/ds5_vibration_manager.gd")
	var file = File.new()
	if not file.file_exists(script_path):
		ModLoaderLog.error("Missing vibration manager: " + script_path, LOG_NAME)
		return
	var script_res = load(script_path)
	if script_res == null:
		ModLoaderLog.error("Failed to load vibration manager.", LOG_NAME)
		return
	var node = Node.new()
	node.name = "DS5VibrationManager"
	node.set_script(script_res)
	add_child(node)
	ModLoaderLog.info("DS5VibrationManager added.", LOG_NAME)


func _add_ds5_settings_tab_manager() -> void:
	var script_path = mod_dir_path.plus_file("scripts/ds5_settings_tab_manager.gd")
	var file = File.new()
	if not file.file_exists(script_path):
		ModLoaderLog.error("Missing settings tab manager: " + script_path, LOG_NAME)
		return
	var script_res = load(script_path)
	if script_res == null:
		ModLoaderLog.error("Failed to load settings tab manager.", LOG_NAME)
		return
	var node = Node.new()
	node.name = "DS5SettingsTabManager"
	node.set_script(script_res)
	add_child(node)
	ModLoaderLog.info("DS5SettingsTabManager added.", LOG_NAME)


func _add_ds5_vibration_bus() -> void:
	var script_path = mod_dir_path.plus_file("scripts/ds5_vibration_bus.gd")
	var script_res = load(script_path)
	if script_res == null:
		ModLoaderLog.error("Failed to load vibration bus.", LOG_NAME)
		return
	var node = Node.new()
	node.name = "DS5VibrationBus"
	node.set_script(script_res)
	add_child(node)
	ModLoaderLog.info("DS5VibrationBus added.", LOG_NAME)


func _ensure_default_config() -> void:
	var mod_data = ModLoaderMod.get_mod_data("wangerry-DualSensePlus")
	if mod_data == null or mod_data.manifest == null:
		return

	var default_config = mod_data.manifest.load_mod_config_defaults()
	if default_config == null:
		ModLoaderLog.error("Failed to load or create default config for DualSensePlus.", LOG_NAME)
		return

	# Mod Loader generates schema defaults in memory on first launch but does
	# not persist them before resolving the active profile.
	if not default_config.save_to_file():
		ModLoaderLog.error("Failed to persist default config for DualSensePlus.", LOG_NAME)
		return
	mod_data.configs[ModLoaderConfig.DEFAULT_CONFIG_NAME] = default_config

	if mod_data.current_config == null:
		ModLoaderConfig.set_current_config(default_config)
		ModLoaderLog.info("Default config activated for DualSensePlus.", LOG_NAME)

	if mod_data.current_config != null and str(mod_data.current_config.name) != ModLoaderConfig.DEFAULT_CONFIG_NAME:
		_migrate_reduced_vibration_defaults(mod_data.current_config)

	var manager = get_node_or_null("DS5VibrationManager")
	if manager != null and manager.has_method("reload_config_from_mod_loader"):
		manager.reload_config_from_mod_loader()


func _migrate_reduced_vibration_defaults(current_config) -> void:
	var config = current_config.data
	if bool(config.get(VIBRATION_DEFAULTS_MIGRATION_KEY, false)):
		return

	var migrated_keys = []
	for key in REDUCED_VIBRATION_DEFAULTS:
		var legacy_key = str(VIBRATION_LEGACY_KEYS[key])
		var value = config.get(key, config.get(legacy_key, null))
		if value != null and is_equal_approx(float(value), float(REDUCED_VIBRATION_DEFAULTS[key])):
			config[key] = 1.0
			if config.has(legacy_key):
				config[legacy_key] = 1.0
			migrated_keys.append(key)

	config[VIBRATION_DEFAULTS_MIGRATION_KEY] = true
	current_config.data = config
	if not current_config.save_to_file():
		ModLoaderLog.error("Failed to save restored vibration defaults.", LOG_NAME)
	elif not migrated_keys.empty():
		ModLoaderLog.info("Restored v1 vibration defaults: " + PoolStringArray(migrated_keys).join(", "), LOG_NAME)
