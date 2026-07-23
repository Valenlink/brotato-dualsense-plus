extends PopupPanel
class_name DS5ConfigPopup

const MOD_ID = "wangerry-DualSensePlus"
const PROGRESS_SETTINGS_KEY = "mod_wangerry_dualsense_plus"
const MENU_FONT_PATH = "res://resources/fonts/actual/base/font_menus.tres"
const TOGGLE_FONT_PATH = "res://resources/fonts/actual/base/font_40_outline.tres"
const BUTTON_HOVER_STYLE_PATH = "res://resources/themes/button_styles/button_hover.tres"

const TAB_GENERAL = "general"
const TAB_BATTLE = "battle"
const TAB_CONTROLLER = "controller"
const TAB_AUDIO = "audio"

const SETTING_DEFS = [
	{
		"key": "enable_vibration",
		"legacy_key": "vibration_enabled",
		"type": "toggle",
		"group": TAB_GENERAL,
		"title_zh": "启用震动",
		"title_en": "Enable vibration",
		"desc_zh": "关闭后会禁用这个 Mod 的所有手柄震动。",
		"desc_en": "Turn off all controller vibration from this mod.",
		"default": true
	},
	{
		"key": "overall_strength",
		"legacy_key": "vibration_intensity",
		"type": "slider",
		"group": TAB_GENERAL,
		"title_zh": "全局强度",
		"title_en": "Overall strength",
		"desc_zh": "统一缩放所有震动效果。",
		"desc_en": "Scales every vibration effect in the mod.",
		"default": 1.0,
		"min": 0.0,
		"max": 3.0,
		"step": 1.0
	},
	{
		"key": "menu_strength",
		"legacy_key": "vibration_menu_intensity",
		"type": "slider",
		"group": TAB_GENERAL,
		"title_zh": "菜单强度",
		"title_en": "Menu strength",
		"desc_zh": "按钮点击、菜单导航等轻反馈。",
		"desc_en": "Button taps and menu navigation feedback.",
		"default": 1.0,
		"min": 0.0,
		"max": 3.0,
		"step": 1.0
	},
	{
		"key": "shop_strength",
		"legacy_key": "vibration_shop_intensity",
		"type": "slider",
		"group": TAB_GENERAL,
		"title_zh": "商店强度",
		"title_en": "Shop strength",
		"desc_zh": "购买、刷新、Ban 等商店操作反馈。",
		"desc_en": "Buy, reroll, and ban feedback.",
		"default": 1.0,
		"min": 0.0,
		"max": 3.0,
		"step": 1.0
	},
	{
		"key": "battle_strength",
		"legacy_key": "vibration_battle_intensity",
		"type": "slider",
		"group": TAB_BATTLE,
		"title_zh": "战斗总强度",
		"title_en": "Battle strength",
		"desc_zh": "战斗里所有震动的基础强度。",
		"desc_en": "Base strength for all battle vibrations.",
		"default": 1.0,
		"min": 0.0,
		"max": 3.0,
		"step": 1.0
	},
	{
		"key": "battle_melee_strength",
		"legacy_key": "vibration_battle_melee_intensity",
		"type": "slider",
		"group": TAB_BATTLE,
		"title_zh": "近战冲击",
		"title_en": "Melee hits",
		"desc_zh": "挥刀、近距离打击这类反馈。",
		"desc_en": "Weapon swings and close-range impact feedback.",
		"default": 1.0,
		"min": 0.0,
		"max": 3.0,
		"step": 1.0
	},
	{
		"key": "battle_ranged_strength",
		"legacy_key": "vibration_battle_ranged_intensity",
		"type": "slider",
		"group": TAB_BATTLE,
		"title_zh": "远程射击",
		"title_en": "Ranged shots",
		"desc_zh": "枪声、连射等远程开火反馈。",
		"desc_en": "Gunshots, bursts, and other ranged fire feedback.",
		"default": 1.0,
		"min": 0.0,
		"max": 3.0,
		"step": 1.0
	},
	{
		"key": "battle_fire_strength",
		"legacy_key": "vibration_battle_fire_intensity",
		"type": "slider",
		"group": TAB_BATTLE,
		"title_zh": "火焰灼烧",
		"title_en": "Fire and burn",
		"desc_zh": "火焰、灼烧、持续伤害反馈。",
		"desc_en": "Flame, burn, and damage-over-time feedback.",
		"default": 1.0,
		"min": 0.0,
		"max": 3.0,
		"step": 1.0
	},
	{
		"key": "battle_explosion_strength",
		"legacy_key": "vibration_battle_explosion_intensity",
		"type": "slider",
		"group": TAB_BATTLE,
		"title_zh": "爆炸冲击",
		"title_en": "Explosions",
		"desc_zh": "爆炸和重击反馈。",
		"desc_en": "Explosion and big-hit feedback.",
		"default": 1.0,
		"min": 0.0,
		"max": 3.0,
		"step": 1.0
	},
	{
		"key": "battle_damage_strength",
		"legacy_key": "vibration_battle_player_damage_intensity",
		"type": "slider",
		"group": TAB_BATTLE,
		"title_zh": "受伤反馈",
		"title_en": "Damage taken",
		"desc_zh": "角色真的挨打时的反馈。",
		"desc_en": "Feedback when your player actually gets hit.",
		"default": 1.0,
		"min": 0.0,
		"max": 3.0,
		"step": 1.0
	},
	{
		"key": "battle_landing_strength",
		"legacy_key": "vibration_battle_landing_intensity",
		"type": "slider",
		"group": TAB_BATTLE,
		"title_zh": "落地反馈",
		"title_en": "Landings",
		"desc_zh": "跳伞和下水落地反馈。",
		"desc_en": "Parachute and swim landing feedback.",
		"default": 1.0,
		"min": 0.0,
		"max": 3.0,
		"step": 1.0
	},
	{
		"key": "battle_notification_strength",
		"legacy_key": "vibration_battle_notification_intensity",
		"type": "slider",
		"group": TAB_BATTLE,
		"title_zh": "提示通知",
		"title_en": "Notifications",
		"desc_zh": "拾取、提示等小反馈。",
		"desc_en": "Small non-combat feedback such as item pickups and alerts.",
		"default": 1.0,
		"min": 0.0,
		"max": 3.0,
		"step": 1.0
	},
	{
		"key": "steamdeck_strength",
		"legacy_key": "controller_steamdeck_intensity",
		"type": "slider",
		"group": TAB_CONTROLLER,
		"title_zh": "Steam Deck 强度",
		"title_en": "Steam Deck strength",
		"desc_zh": "把 Steam Deck 偏弱的震动补强一些。",
		"desc_en": "Boost weak Steam Deck vibration so it feels closer to other pads.",
		"default": 1.8,
		"min": 0.0,
		"max": 3.0,
		"step": 1.0
	},
	{
		"key": "dualsense_strength",
		"legacy_key": "controller_dualsense_intensity",
		"type": "slider",
		"group": TAB_CONTROLLER,
		"title_zh": "DualSense / PlayStation 强度",
		"title_en": "DualSense / PlayStation strength",
		"desc_zh": "DualSense 和 PlayStation 手柄的震动倍率。",
		"desc_en": "Vibration strength multiplier for DualSense and PlayStation controllers.",
		"default": 1.0,
		"min": 0.0,
		"max": 3.0,
		"step": 1.0
	},
	{
		"key": "xbox_strength",
		"legacy_key": "controller_xbox_intensity",
		"type": "slider",
		"group": TAB_CONTROLLER,
		"title_zh": "Xbox 强度",
		"title_en": "Xbox strength",
		"desc_zh": "Xbox 手柄的震动倍率。",
		"desc_en": "Vibration strength multiplier for Xbox controllers.",
		"default": 1.1,
		"min": 0.0,
		"max": 3.0,
		"step": 1.0
	},
	{
		"key": "generic_strength",
		"legacy_key": "controller_generic_intensity",
		"type": "slider",
		"group": TAB_CONTROLLER,
		"title_zh": "通用手柄强度",
		"title_en": "Generic strength",
		"desc_zh": "其它手柄的兜底倍率。",
		"desc_en": "Fallback multiplier for other controllers.",
		"default": 1.0,
		"min": 0.0,
		"max": 3.0,
		"step": 1.0
	},
	{
		"key": "advanced_haptics_enabled",
		"legacy_key": "",
		"type": "toggle",
		"group": TAB_CONTROLLER,
		"title_zh": "DualSense 高级触觉",
		"title_en": "DualSense advanced haptics",
		"desc_zh": "有线 Windows DualSense 使用独立四声道精细触觉，支持多手柄。",
		"desc_en": "Use per-controller four-channel high-definition haptics on wired Windows DualSense controllers.",
		"default": true
	},
	{
		"key": "speaker_enabled",
		"legacy_key": "",
		"type": "toggle",
		"group": TAB_AUDIO,
		"title_zh": "启用手柄扬声器",
		"title_en": "Enable speaker audio",
		"desc_zh": "把支持的游戏音频送到 DualSense 扬声器。",
		"desc_en": "Send supported game audio to the DualSense speaker.",
		"default": true
	},
	{
		"key": "speaker_volume",
		"legacy_key": "",
		"type": "slider",
		"group": TAB_AUDIO,
		"title_zh": "扬声器音量",
		"title_en": "Speaker volume",
		"desc_zh": "DualSense 扬声器输出音量。",
		"desc_en": "DualSense speaker output volume.",
		"default": 0.15,
		"min": 0.0,
		"max": 1.0,
		"step": 1.0
	},
	{
		"key": "lightbar_enabled",
		"legacy_key": "",
		"type": "toggle",
		"group": TAB_AUDIO,
		"title_zh": "启用灯条",
		"title_en": "Enable lightbar",
		"desc_zh": "控制 DualSense 自适应灯条。",
		"desc_en": "Control the DualSense adaptive lightbar.",
		"default": true
	}
]

var _controls = {}
var _value_labels = {}
var _updating_ui = false
var embedded_mode = false
var _title_label = null
var _first_focusable = null
var _focusable_controls = []
var _save_generation = 0
const CONFIG_SAVE_DEBOUNCE_SECONDS = 0.2


func _ready() -> void:
	pause_mode = Node.PAUSE_MODE_PROCESS
	rect_min_size = Vector2(1180, 840)
	theme = load("res://resources/themes/base_theme.tres")
	_build_ui()
	connect("popup_hide", self, "_on_popup_hide")


func open_popup() -> void:
	_load_config_into_ui()
	popup_centered_ratio(0.88)
	call_deferred("_focus_first_control")


func _input(event) -> void:
	if visible and event.is_action_released("ui_cancel"):
		_close_popup()
		get_tree().set_input_as_handled()


func _build_ui() -> void:
	_controls.clear()
	_value_labels.clear()
	_focusable_controls.clear()
	_first_focusable = null

	var margin = MarginContainer.new()
	margin.add_constant_override("margin_left", 24)
	margin.add_constant_override("margin_top", 20)
	margin.add_constant_override("margin_right", 24)
	margin.add_constant_override("margin_bottom", 20)
	add_child(margin)

	var vbox = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_constant_override("separation", 16)
	margin.add_child(vbox)

	_title_label = Label.new()
	_title_label.text = _t("震动设置", "Vibration Settings")
	_title_label.align = Label.ALIGN_CENTER
	_title_label.rect_min_size = Vector2(0, 44)
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.add_font_size_override("font_size", 44)
	vbox.add_child(_title_label)

	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.scroll_horizontal_enabled = false
	scroll.follow_focus = true
	vbox.add_child(scroll)

	var settings = VBoxContainer.new()
	settings.name = "Settings"
	settings.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings.add_constant_override("separation", 25)
	scroll.add_child(settings)

	for def in SETTING_DEFS:
		if def.type == "toggle":
			_add_toggle_setting(settings, def)
		else:
			_add_slider_setting(settings, def)

	var buttons = HBoxContainer.new()
	buttons.add_constant_override("separation", 16)
	buttons.alignment = BoxContainer.ALIGN_END
	vbox.add_child(buttons)

	var reset_button = Button.new()
	reset_button.name = "ResetButton"
	reset_button.text = _t("恢复默认", "Reset defaults")
	reset_button.rect_min_size = Vector2(240, 62)
	reset_button.focus_mode = Control.FOCUS_ALL
	reset_button.connect("pressed", self, "_on_reset_pressed")
	buttons.add_child(reset_button)
	_register_focusable(reset_button)

	var close_button = Button.new()
	close_button.name = "CloseButton"
	close_button.text = _t("关闭", "Close")
	close_button.rect_min_size = Vector2(240, 62)
	close_button.focus_mode = Control.FOCUS_ALL
	if not embedded_mode:
		close_button.connect("pressed", self, "_close_popup")
		buttons.add_child(close_button)
		_register_focusable(close_button)

	_wire_focus_chain()


func _add_toggle_setting(parent: VBoxContainer, def: Dictionary) -> void:
	var toggle = CheckButton.new()
	toggle.name = str(def.key)
	toggle.text = _localized(def)
	toggle.rect_min_size = Vector2(0, 70)
	toggle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toggle.focus_mode = Control.FOCUS_ALL
	toggle.add_font_override("font", load(TOGGLE_FONT_PATH))
	toggle.add_stylebox_override("hover_pressed", load(BUTTON_HOVER_STYLE_PATH))
	toggle.connect("toggled", self, "_on_toggle_toggled", [def])
	parent.add_child(toggle)

	_controls[def.key] = toggle
	_value_labels[def.key] = null
	_register_focusable(toggle)


func _add_slider_setting(parent: VBoxContainer, def: Dictionary) -> void:
	var row = HBoxContainer.new()
	row.name = str(def.key)
	row.rect_min_size = Vector2(0, 64)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_constant_override("separation", 50)
	parent.add_child(row)

	var label = Label.new()
	label.text = _localized(def)
	label.clip_text = true
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_font_override("font", load(MENU_FONT_PATH))
	row.add_child(label)

	var slider = HSlider.new()
	slider.min_value = float(def.min) * 100.0
	slider.max_value = float(def.max) * 100.0
	slider.step = float(def.step)
	slider.rect_min_size = Vector2(200, 0)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.focus_mode = Control.FOCUS_ALL
	row.add_child(slider)

	var value_label = Label.new()
	value_label.align = Label.ALIGN_RIGHT
	value_label.rect_min_size = Vector2(90, 0)
	value_label.clip_text = true
	value_label.add_font_override("font", load(MENU_FONT_PATH))
	row.add_child(value_label)

	slider.connect("value_changed", self, "_on_slider_value_changed", [def, value_label])

	_controls[def.key] = slider
	_value_labels[def.key] = value_label
	_register_focusable(slider)


func _register_focusable(control: Control) -> void:
	_focusable_controls.append(control)
	if _first_focusable == null:
		_first_focusable = control


func _wire_focus_chain() -> void:
	for index in range(_focusable_controls.size()):
		var control = _focusable_controls[index]
		var previous = _focusable_controls[max(index - 1, 0)]
		var next = _focusable_controls[min(index + 1, _focusable_controls.size() - 1)]
		control.focus_neighbour_top = control.get_path_to(previous)
		control.focus_previous = control.get_path_to(previous)
		control.focus_neighbour_bottom = control.get_path_to(next)
		control.focus_next = control.get_path_to(next)


func _load_config_into_ui() -> void:
	var mod_data = _get_mod_data()
	if mod_data == null or mod_data.current_config == null:
		return

	_updating_ui = true
	var config = _merge_progress_settings(mod_data.current_config.data)
	for def in SETTING_DEFS:
		var control = _controls.get(def.key, null)
		if control == null:
			continue
		var value = _read_config_value(config, def)
		if def.type == "toggle":
			control.set_pressed_no_signal(bool(value))
		else:
			control.set_value_no_signal(float(value) * 100.0)
			_update_value_label(def, float(value) * 100.0)
	_updating_ui = false


func _on_toggle_toggled(enabled: bool, def: Dictionary) -> void:
	if _updating_ui:
		return
	_write_setting(def, enabled)


func _on_slider_value_changed(raw_value: float, def: Dictionary, value_label: Label) -> void:
	if _updating_ui:
		return
	var value = clamp(raw_value / 100.0, float(def.min), float(def.max))
	_update_value_label(def, raw_value)
	_write_setting(def, value)


func _on_reset_pressed() -> void:
	var mod_data = _get_mod_data()
	if mod_data == null or mod_data.current_config == null:
		return

	_updating_ui = true
	for def in SETTING_DEFS:
		var control = _controls.get(def.key, null)
		if control == null:
			continue
		if def.type == "toggle":
			control.set_pressed_no_signal(bool(def.default))
		else:
			var slider_value = float(def.default) * 100.0
			control.set_value_no_signal(slider_value)
			_update_value_label(def, slider_value)
		_write_setting(def, def.default, false)
	_updating_ui = false
	_save_and_apply()


func _write_setting(def: Dictionary, value, save_now: bool = true) -> void:
	var mod_data = _get_mod_data()
	if mod_data == null or mod_data.current_config == null:
		return

	var config = mod_data.current_config.data
	config[def.key] = value
	if def.has("legacy_key") and str(def.legacy_key) != "":
		config[def.legacy_key] = value
	mod_data.current_config.data = config
	var saved_config = _get_progress_settings()
	saved_config[def.key] = value
	if def.has("legacy_key") and str(def.legacy_key) != "":
		saved_config[def.legacy_key] = value
	_set_progress_settings(saved_config)

	if save_now:
		_save_and_apply(str(def.key))


func _save_and_apply(preview_key: String = "") -> void:
	var mod_data = _get_mod_data()
	if mod_data == null or mod_data.current_config == null:
		return
	var manager = _get_manager()
	if manager != null and manager.has_method("apply_config_data"):
		manager.apply_config_data(_merge_progress_settings(mod_data.current_config.data))
		if preview_key != "" and manager.has_method("preview_setting"):
			manager.preview_setting(preview_key)
	_schedule_config_save()


func _schedule_config_save() -> void:
	_save_generation += 1
	var generation = _save_generation
	var tree = Engine.get_main_loop()
	if tree == null or not tree.has_method("create_timer"):
		_persist_config_if_current(generation)
		return
	var timer = tree.create_timer(CONFIG_SAVE_DEBOUNCE_SECONDS, true)
	timer.connect("timeout", self, "_persist_config_if_current", [generation])


func _persist_config_if_current(generation: int) -> void:
	if generation != _save_generation:
		return
	if ProgressData == null or typeof(ProgressData.settings) != TYPE_DICTIONARY:
		ModLoaderLog.error("[DS5] ProgressData settings unavailable; config was not saved.", MOD_ID)
		return
	ProgressData.save_settings()


func _get_progress_settings() -> Dictionary:
	if ProgressData == null or typeof(ProgressData.settings) != TYPE_DICTIONARY:
		return {}
	var saved = ProgressData.settings.get(PROGRESS_SETTINGS_KEY, {})
	if typeof(saved) != TYPE_DICTIONARY:
		return {}
	return saved.duplicate(true)


func _set_progress_settings(saved_config: Dictionary) -> void:
	if ProgressData == null or typeof(ProgressData.settings) != TYPE_DICTIONARY:
		return
	ProgressData.settings[PROGRESS_SETTINGS_KEY] = saved_config.duplicate(true)


func _merge_progress_settings(base_config: Dictionary) -> Dictionary:
	var merged = base_config.duplicate(true) if base_config != null else {}
	var saved = _get_progress_settings()
	for key in saved:
		merged[key] = saved[key]
	return merged


func _update_value_label(def: Dictionary, raw_value: float) -> void:
	var value_label = _value_labels.get(def.key, null)
	if value_label == null:
		return
	value_label.text = _format_percent(raw_value)


func _format_percent(raw_value: float) -> String:
	return str(int(round(raw_value))) + "%"


func _focus_first_control() -> void:
	if _first_focusable != null and is_instance_valid(_first_focusable):
		_first_focusable.grab_focus()


func _close_popup() -> void:
	hide()


func _on_popup_hide() -> void:
	queue_free()


func _get_mod_data():
	return ModLoaderMod.get_mod_data(MOD_ID)


func _get_manager():
	# In embedded mode the controller object itself is not in SceneTree; only its
	# generated UI root is reparented into MenuOptions. Use the main loop instead
	# of Node.get_tree() so live settings can still reach the runtime manager.
	var tree = Engine.get_main_loop()
	var root = tree.root if tree != null else null
	if root == null:
		return null
	return root.get_node_or_null("ModLoader/%s/DS5VibrationManager" % MOD_ID)


func _read_config_value(config: Dictionary, def: Dictionary):
	if config.has(def.key):
		return config[def.key]
	if def.has("legacy_key") and str(def.legacy_key) != "" and config.has(def.legacy_key):
		return config[def.legacy_key]
	return def.default


func _localized(def: Dictionary) -> String:
	return str(def.title_zh) if _get_ui_language_code() == "zh" else str(def.title_en)


func _localized_desc(def: Dictionary) -> String:
	return str(def.desc_zh) if _get_ui_language_code() == "zh" else str(def.desc_en)


func _t(zh_text: String, en_text: String) -> String:
	return zh_text if _get_ui_language_code() == "zh" else en_text


func _get_ui_language_code() -> String:
	var language = ""
	if ProgressData != null and typeof(ProgressData.settings) == TYPE_DICTIONARY:
		language = str(ProgressData.settings.get("language", ""))
	if language == "":
		language = str(TranslationServer.get_locale())
	language = language.to_lower()
	if language.begins_with("zh"):
		return "zh"
	return "en"
