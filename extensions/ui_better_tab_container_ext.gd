extends "res://ui/hud/ui_better_tab_container.gd"

const MOD_ID = "wangerry-DualSensePlus"

var _ds5_button_registered = false


func _ready() -> void:
	._ready()
	set_process(true)
	_try_register_ds5_button()


func _process(_delta: float) -> void:
	if _ds5_button_registered:
		set_process(false)
		return
	_try_register_ds5_button()


func _try_register_ds5_button() -> void:
	if _ds5_button_registered:
		return
	if tab_container == null or not is_instance_valid(tab_container):
		return

	var button = get_node_or_null("HBoxContainer2/DualSensePlus_but")
	if button == null or not (button is Button):
		return

	if buttons_tab_np.size() > 4 and str(buttons_tab_np[4]) == "HBoxContainer2/DualSensePlus_but":
		_ds5_button_registered = true
		return

	var template_button = get_node_or_null("HBoxContainer2/Accessibility_but")
	if template_button != null and template_button is Button:
		_copy_button_visuals(template_button, button)

	if button.group == null and buttons_tab.size() > 0 and buttons_tab[0] is Button:
		button.group = buttons_tab[0].group
	button.toggle_mode = true
	if not button.is_connected("pressed", self, "_change_tab"):
		button.connect("pressed", self, "_change_tab", [tab_container.get_child_count() - 1])

	buttons_tab_np.append(NodePath("HBoxContainer2/DualSensePlus_but"))
	buttons_tab.append(button)
	_ds5_button_registered = true


func _copy_button_visuals(source: Button, target: Button) -> void:
	target.theme = source.theme
	target.rect_min_size = source.rect_min_size
	target.size_flags_horizontal = source.size_flags_horizontal
	target.size_flags_vertical = source.size_flags_vertical
	target.add_color_override("font_color_focus", source.get_color("font_color_focus"))
	target.add_color_override("font_color_hover_pressed", source.get_color("font_color_hover_pressed"))
	target.add_color_override("font_color", source.get_color("font_color"))
	target.add_color_override("font_color_hover", source.get_color("font_color_hover"))
	target.add_color_override("font_color_pressed", source.get_color("font_color_pressed"))
