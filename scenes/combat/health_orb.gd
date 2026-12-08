## A dropped piece of the player's slime body. Restores health when the player
## walks into it, and destroyed permanently if the boss hits it.

class_name HealthOrb
extends Area2D


## How much HP this orb restores on pickup.
var heal_amount: int = 1

## Seconds before pickup is allowed.
@export var pickup_delay: float = 0.6

var can_be_picked_up: bool = false


@onready var health_component: HealthComponent = $HealthComponent
@onready var pickup_delay_timer: Timer = $PickupDelayTimer


## Connects destruction and pickup signals, then starts the pickup delay.
func _ready() -> void:
	health_component.died.connect(_on_health_component_died)
	body_entered.connect(_on_body_entered)
	pickup_delay_timer.one_shot = true
	pickup_delay_timer.timeout.connect(_on_pickup_delay_timer_timeout)
	pickup_delay_timer.start(pickup_delay)

## once the delay expires, allows pickup and checks if player is standing on it
func _on_pickup_delay_timer_timeout() -> void:
	can_be_picked_up = true
	_check_initial_overlap()

## Handles the case where the player is already standing inside the pickup
## radius when the delay ends.
func _check_initial_overlap() -> void:
	for body in get_overlapping_bodies():
		if body is Player:
			_on_body_entered(body)
			return

## Heals the player and consumes the orb. Only fires once the pickup
## delay has elapsed.
func _on_body_entered(body: Node2D) -> void:
	if not can_be_picked_up:
		return
	if body is Player:
		body.health_component.heal(heal_amount)
		queue_free()

## Destroys the orb when its 1 HP is depleted by a boss hit.
func _on_health_component_died() -> void:
	queue_free()
