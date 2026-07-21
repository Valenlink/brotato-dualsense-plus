extends SceneTree


func _init() -> void:
	var direction_script = load("res://scripts/ds5_directional_haptics.gd")
	_assert(direction_script != null, "directional haptics script must load")
	var direction = Reference.new()
	direction.set_script(direction_script)
	var origin = Vector2(100, 100)
	var left = direction.stereo_gains(origin, Vector2(-400, 100))
	var right = direction.stereo_gains(origin, Vector2(600, 100))
	var vertical = direction.stereo_gains(origin, Vector2(100, -400))
	_assert(float(left.left) > float(left.right), "left contact must favor the left haptic channel")
	_assert(float(right.right) > float(right.left), "right contact must favor the right haptic channel")
	_assert(is_equal_approx(float(vertical.left), float(vertical.right)), "vertical contact must remain centered")
	var horizontal_attack = direction.sweep_positions(origin, 0.0, 1.0)
	_assert(is_equal_approx(float(horizontal_attack.from.x), float(horizontal_attack.to.x)), "a horizontal attack's vertical arc must not invent left/right travel")
	var vertical_attack = direction.sweep_positions(origin, PI / 2.0, 1.0)
	_assert(float(vertical_attack.from.x) < origin.x and float(vertical_attack.to.x) > origin.x, "a vertical attack's arc must cross the haptic channels")
	print("DS5 directional haptics tests passed")
	quit(0)


func _assert(condition: bool, message: String) -> void:
	assert(condition, message)
