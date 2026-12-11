## Boss melee swing
class_name BossSwordSwing
extends BossAttack


@export var damage_amount: int = 2
@onready var hitbox_component: HitboxComponent = $HitboxComponent

## Position on the boss, aim at the player, set up the hitbox.
func _on_windup_start() -> void:
	global_position = boss.global_position
	var aim_direction: Vector2 = (player.global_position - boss.global_position).normalized()
	rotation = aim_direction.angle()
	hitbox_component.attack_direction = aim_direction
	hitbox_component.damage_amount = damage_amount
	hitbox_component.deactivate()

## Turn the hitbox on for the active window.
func _on_active_start() -> void:
	hitbox_component.activate()

## Turn the hitbox off when the active window ends.
func _on_active_end() -> void:
	hitbox_component.deactivate()
