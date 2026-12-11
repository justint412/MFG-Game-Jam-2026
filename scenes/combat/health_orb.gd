## Piece of the player's slime body. Pops off when taking damage. 
## Restores health when the player walks into it 
## destroyed if the boss hits it
class_name HealthOrb
extends CharacterBody2D


## How much HP this orb restores on pickup.
var heal_amount: int = 1

## Initial velocity vector
var initial_velocity: Vector2 = Vector2.ZERO

## Seconds before pickup is allowed.
@export var pickup_delay: float = 1

## Downward acceleration while airborne.
@export var gravity_strength: float = 1400.0

## Horizontal deceleration while grounded.
@export var ground_friction: float = 900.0

## Speed threshold for snapping to a stop
@export var stop_speed_threshold: float = 8.0


var can_be_picked_up: bool = false


@onready var health_component: HealthComponent = $HealthComponent
@onready var pickup_delay_timer: Timer = $PickupDelayTimer
@onready var pickup_area: Area2D = $PickupArea
@onready var hurtbox_component: HurtboxComponent = $HurtboxComponent


## Initial velocity, destruction and pickup signals, and pickup delay
func _ready() -> void:
	velocity = initial_velocity
	hurtbox_component.is_vulnerable = false
	health_component.died.connect(_on_health_component_died)
	pickup_area.body_entered.connect(_on_pickup_area_body_entered)
	pickup_delay_timer.one_shot = true
	pickup_delay_timer.timeout.connect(_on_pickup_delay_timer_timeout)
	pickup_delay_timer.start(pickup_delay)


## Apply gravity in air, friction on ground, stop when below threshold,
## and then disable physics.
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity_strength * delta
	else:
		velocity.x = move_toward(velocity.x, 0.0, ground_friction * delta)
	move_and_slide()
	if is_on_floor() and absf(velocity.x) < stop_speed_threshold and absf(velocity.y) < stop_speed_threshold:
		velocity = Vector2.ZERO
		set_physics_process(false)


## Opens the pickup window when the delay expires.
func _on_pickup_delay_timer_timeout() -> void:
	can_be_picked_up = true
	hurtbox_component.is_vulnerable = true
	_check_initial_overlap()


## Handles when player is already on orb when delay ends since body_entered only
## fires on entry.
func _check_initial_overlap() -> void:
	for body in pickup_area.get_overlapping_bodies():
		if body is Player:
			_on_pickup_area_body_entered(body)
			return


## Heals the player and consumes the orb if it can be picked up
func _on_pickup_area_body_entered(body: Node2D) -> void:
	if not can_be_picked_up:
		return
	if body is Player:
		body.health_component.heal(heal_amount)
		queue_free()


## Destroys the orb when its 1 HP is depleted by a boss hit.
func _on_health_component_died() -> void:
	queue_free()
