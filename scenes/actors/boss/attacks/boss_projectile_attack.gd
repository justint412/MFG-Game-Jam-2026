## Fires one or more boss projectiles at the player
class_name BossProjectileAttack
extends BossAttack

## How many projectiles to fire
@export var projectile_count: int = 1

## Total spread in degrees
@export var spread_degrees: float = 0.0

## boss_projectile.tscn.
@export var projectile_scene: PackedScene

## How far from the boss center to spawn the projectiles
@export var spawn_offset_pixels: float = 60.0

## Fires the projectiles.
func _on_active_start() -> void:
	var base_direction: Vector2 = (player.global_position - boss.global_position).normalized()
	for i in range(projectile_count):
		var offset_degrees: float = 0.0
		if projectile_count > 1:
			var step: float = spread_degrees / float(projectile_count - 1)
			offset_degrees = -spread_degrees / 2.0 + step * float(i)
		var direction: Vector2 = base_direction.rotated(deg_to_rad(offset_degrees))
		var spawn_position: Vector2 = boss.global_position + base_direction * spawn_offset_pixels
		var projectile: BossProjectile = projectile_scene.instantiate()
		projectile.travel_direction = direction
		projectile.global_position = spawn_position
		get_parent().add_child.call_deferred(projectile)
