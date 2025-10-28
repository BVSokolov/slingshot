extends Node2D

var is_charging := false

const MIN_FORCE_RAW : int = 40
const MAX_FORCE_RAW : int = 100
const FORCE_RAW_MULTIPLIER : int = 6
const MAX_IMPULSE_COUNT :int = 2

var impulse_count :int = 0
var impulse_count_reset_timer :float = 0


func _get_charge_force() -> float:
	var charge_vec = $RigidBody2D.global_position - get_global_mouse_position()
	return charge_vec.length()


func _get_impulse_vec2() -> Vector2:
	var charge_vec = $RigidBody2D.global_position - get_global_mouse_position()
	var force_raw = charge_vec.length()
	print('\nforce raw is ', force_raw)

	var force = min(force_raw, MAX_FORCE_RAW)
	print(force)

	var impulse_vec = charge_vec.normalized() * force
	print(impulse_vec)
	return impulse_vec


func _physics_process(_delta: float) -> void:
	if is_charging:
		var charge_vec = _get_impulse_vec2()
		$Line2D.set_point_position(0, -charge_vec)
		$Line2D.set_point_position(1, charge_vec)

		if _get_charge_force() > MIN_FORCE_RAW:
			$Line2D.set("default_color", Color.GREEN_YELLOW)
		else:
			$Line2D.set("default_color", Color.INDIAN_RED)

	#print($RigidBody2D.linear_velocity.length())
	#print(impulse_count_reset_timer)
	if  $RigidBody2D.linear_velocity.length() < 1:
		impulse_count_reset_timer += _delta
		if impulse_count_reset_timer > 0.25:
			impulse_count = 0
			$RigidBody2D/Button.disabled = false
			$RigidBody2D/CollisionPolygon2D.set("modulate", Color.DODGER_BLUE)
			$RigidBody2D/CollisionPolygon2D.set("self_modulate", Color.DODGER_BLUE)
	else:
		impulse_count_reset_timer = 0


func _reset_charge() -> void:
	is_charging = false
	$Line2D.set_point_position(0, Vector2.ZERO)
	$Line2D.set_point_position(1, Vector2.ZERO)
	$Line2D.set("default_color", Color.INDIAN_RED)


func _on_button_button_up() -> void:
	if not is_charging:
		return

	_reset_charge()

	if _get_charge_force() < MIN_FORCE_RAW:
		return

	impulse_count += 1
	var impulse_vec = _get_impulse_vec2()
	var torque_impulse = impulse_vec.length()
	if impulse_vec.x < 0:
		torque_impulse *= -1
	$RigidBody2D.apply_central_impulse(impulse_vec * FORCE_RAW_MULTIPLIER)
	$RigidBody2D.apply_torque_impulse(torque_impulse)

	if impulse_count >= MAX_IMPULSE_COUNT:
		$RigidBody2D/Button.disabled = true
		$RigidBody2D/CollisionPolygon2D.set("modulate", Color.INDIAN_RED)
		$RigidBody2D/CollisionPolygon2D.set("self_modulate", Color.INDIAN_RED)

func _on_button_button_down() -> void:
	is_charging = true
	$Line2D.global_position = $RigidBody2D.global_position
