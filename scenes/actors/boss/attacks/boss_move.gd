## move boss to position over active window
class_name BossMove
extends BossAttack

@export var target_position: Vector2 = Vector2.ZERO

## concrete dragging noise
func _on_active_start() -> void:
	var seconds: float = active_beats * conductor.get_beat_duration()
	(boss as Boss).move_to(target_position, seconds)
