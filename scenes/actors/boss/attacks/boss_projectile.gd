## projectile the boss shoots in a straight line
class_name BossProjectile
extends Area2D

var travel_direction: Vector2 = Vector2.LEFT

@export var speed: float = 500.0
@export var damage_amount: int = 2
@export var lifetime_seconds: float = 5.0

@onready var hitbox_component: HitboxComponent = $HitboxComponent

func _ready() -> void:
	hitbox_component.damage_amount = damage_amount
	hitbox_component.attack_direction = travel_direction
	hitbox_component.activate()
	await get_tree().create_timer(lifetime_seconds).timeout
	queue_free()

## Moves the projectile each frame. No physics
func _physics_process(delta: float) -> void:
	global_position += travel_direction * speed * delta
