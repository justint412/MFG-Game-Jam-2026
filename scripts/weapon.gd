extends Node2D

@export var float_distance: float = 220.0
@export var bob_height: float = 15.0
@export var bob_speed: float = 3.0
@export var follow_speed: float = 12.0
@export var attack_reach: float = 120.0
@export var swing_arc_degrees: float = 120.0
@export var swing_time: float = 0.2
@export var block_distance: float = 200.0

@onready var player: Player = get_parent()

var _is_swinging: bool = false
var _swing_progress: float = 0.0
var _swing_direction: Vector2 = Vector2.RIGHT
var _time: float = 0.0


func _ready() -> void:
	player.attack_started.connect(_on_attack_started)


func _physics_process(delta: float) -> void:
	_time += delta
	var aim: Vector2 = (get_global_mouse_position() - player.global_position).normalized()
	if aim == Vector2.ZERO:
		aim = Vector2.RIGHT

	if _is_swinging:
		_swing_progress = minf(_swing_progress + delta / swing_time, 1.0)
		var arc: float = deg_to_rad(swing_arc_degrees)
		var side: float = -1.0 if _swing_direction.x < 0.0 else 1.0
		var start_angle: float = _swing_direction.angle() - arc * 0.5 * side
		rotation = start_angle + arc * side * _swing_progress
		position = Vector2.from_angle(rotation) * attack_reach
		if _swing_progress >= 1.0:
			_is_swinging = false
		return

	var target_position: Vector2
	var target_rotation: float
	if player.current_state == Player.PlayerState.BLOCKING:
		target_position = aim * block_distance
		target_rotation = aim.angle() + PI / 2.0
	else:
		target_position = -aim * float_distance + Vector2(0.0, sin(_time * bob_speed) * bob_height)
		target_rotation = -PI / 2.0

	var weight: float = 1.0 - exp(-follow_speed * delta)
	position = position.lerp(target_position, weight)
	rotation = lerp_angle(rotation, target_rotation, weight)


func _on_attack_started(direction: Vector2) -> void:
	_is_swinging = true
	_swing_progress = 0.0
	_swing_direction = direction
