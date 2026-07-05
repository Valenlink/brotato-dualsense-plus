extends Node

const MOD_DIR = "wangerry-DualSensePlus"
const LOG_NAME = "wangerry-DualSensePlus"

var mod_dir_path = ""


func _init() -> void:
	mod_dir_path = ModLoaderMod.get_unpacked_dir().plus_file(MOD_DIR)

	# install_script_extension: take_over_path on game scripts
	# Brotato 的 SoundManager 单例是在 ModLoader 初始化完成后才 auto-load 的，
	# 所以 _init() 里调用 install_script_extension 能生效（已验证通过）
	_install_extension("extensions/sound_manager_ext.gd", "SoundManager")
	_install_extension("extensions/sound_manager_2d_ext.gd", "SoundManager2D")
	_install_extension("extensions/player_ext.gd", "Player")


func _ready() -> void:
	ModLoaderLog.info("DualSensePlus loaded.", LOG_NAME)
	_add_ds5_vibration_manager()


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
