extends PopupPanel
class_name DS5ConfigPopup

const MOD_ID = "wangerry-DualSensePlus"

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
		"default": 0.8,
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
		"default": 0.9,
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
		"default": 0.9,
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
		"default": 0.8,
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
		"default": 0.7,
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
		"default": 0.6,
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
var _subtitle_label = null
var _tab_container = null
var _first_focusable = null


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

	_subtitle_label = Label.new()
	_subtitle_label.text = _t(
		"配置会自动保存并即时生效，支持中文和英文。",
		"Changes save automatically and apply immediately. English and Chinese only."
	)
	_subtitle_label.align = Label.ALIGN_CENTER
	_subtitle_label.autowrap = true
	_subtitle_label.rect_min_size = Vector2(0, 52)
	_subtitle_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_subtitle_label.add_font_size_override("font_size", 26)
	vbox.add_child(_subtitle_label)

	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.scroll_horizontal_enabled = false
	vbox.add_child(scroll)

	_tab_container = TabContainer.new()
	_tab_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(_tab_container)

	var tabs = {}
	tabs[TAB_GENERAL] = _make_tab(_t("常规", "General"))
	tabs[TAB_BATTLE] = _make_tab(_t("战斗", "Battle"))
	tabs[TAB_CONTROLLER] = _make_tab(_t("手柄", "Controllers"))
	tabs[TAB_AUDIO] = _make_tab(_t("音频与灯条", "Audio & lightbar"))

	_tab_container.add_child(tabs[TAB_GENERAL])
	_tab_container.add_child(tabs[TAB_BATTLE])
	_tab_container.add_child(tabs[TAB_CONTROLLER])
	_tab_container.add_child(tabs[TAB_AUDIO])

	for def in SETTING_DEFS:
		var tab = tabs[def.group]
		if def.type == "toggle":
			_add_toggle_setting(tab, def)
		else:
			_add_slider_setting(tab, def)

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

	var close_button = Button.new()
	close_button.name = "CloseButton"
	close_button.text = _t("关闭", "Close")
	close_button.rect_min_size = Vector2(240, 62)
	close_button.focus_mode = Control.FOCUS_ALL
	if not embedded_mode:
		close_button.connect("pressed", self, "_close_popup")
		buttons.add_child(close_button)

	_first_focusable = reset_button
	if not embedded_mode:
		_first_focusable = close_button


func _make_tab(tab_title: String) -> VBoxContainer:
	var tab = VBoxContainer.new()
	tab.name = tab_title
	tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tab.add_constant_override("separation", 14)
	tab.margin_left = 8
	tab.margin_top = 8
	tab.margin_right = 8
	tab.margin_bottom = 8
	return tab


func _add_toggle_setting(parent: VBoxContainer, def: Dictionary) -> void:
	var container = VBoxContainer.new()
	container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container.add_constant_override("separation", 10)
	parent.add_child(container)

	var top = HBoxContainer.new()
	top.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_constant_override("separation", 12)
	container.add_child(top)

	var label = Label.new()
	label.text = _localized(def)
	label.clip_text = true
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_font_size_override("font_size", 28)
	top.add_child(label)

	var toggle = CheckButton.new()
	toggle.text = _t("启用", "Enabled")
	toggle.focus_mode = Control.FOCUS_ALL
	toggle.connect("toggled", self, "_on_toggle_toggled", [def])
	top.add_child(toggle)

	var desc = Label.new()
	desc.text = _localized_desc(def)
	desc.autowrap = true
	desc.rect_min_size = Vector2(0, 44)
	desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desc.add_font_size_override("font_size", 22)
	container.add_child(desc)

	_controls[def.key] = toggle
	_value_labels[def.key] = null
	_register_focusable(toggle)


func _add_slider_setting(parent: VBoxContainer, def: Dictionary) -> void:
	var container = VBoxContainer.new()
	container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container.add_constant_override("separation", 10)
	parent.add_child(container)

	var top = HBoxContainer.new()
	top.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_constant_override("separation", 12)
	container.add_child(top)

	var label = Label.new()
	label.text = _localized(def)
	label.clip_text = true
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_font_size_override("font_size", 28)
	top.add_child(label)

	var value_label = Label.new()
	value_label.align = Label.ALIGN_RIGHT
	value_label.rect_min_size = Vector2(120, 0)
	value_label.clip_text = true
	top.add_child(value_label)

	var slider = HSlider.new()
	slider.min_value = float(def.min) * 100.0
	slider.max_value = float(def.max) * 100.0
	slider.step = float(def.step)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.focus_mode = Control.FOCUS_ALL
	slider.connect("value_changed", self, "_on_slider_value_changed", [def, value_label])
	container.add_child(slider)

	var desc = Label.new()
	desc.text = _localized_desc(def)
	desc.autowrap = true
	desc.rect_min_size = Vector2(0, 44)
	desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desc.add_font_size_override("font_size", 22)
	container.add_child(desc)

	_controls[def.key] = slider
	_value_labels[def.key] = value_label
	_register_focusable(slider)


func _register_focusable(control: Control) -> void:
	if _first_focusable == null:
		_first_focusable = control


func _load_config_into_ui() -> void:
	var mod_data = _get_mod_data()
	if mod_data == null or mod_data.current_config == null:
		return

	_updating_ui = true
	var config = mod_data.current_config.data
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

	if save_now:
		_save_and_apply()


func _save_and_apply() -> void:
	var mod_data = _get_mod_data()
	if mod_data == null or mod_data.current_config == null:
		return
	if not mod_data.current_config.save_to_file():
		ModLoaderLog.error("[DS5] Failed to save config.", MOD_ID)
		return
	var manager = _get_manager()
	if manager != null and manager.has_method("apply_config_data"):
		manager.apply_config_data(mod_data.current_config.data)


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
	var root = get_tree().root if get_tree() else null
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
