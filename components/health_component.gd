## Tracks hit points for any actor

class_name HealthComponent
extends Node


## Emitted after heal/damage applied. Reports ACTUAL change after clamping
signal damaged(actual_amount: int, current_health: int, maximum_health: int)
signal healed(actual_amount: int, current_health: int, maximum_health: int)
## Emitted once when health first reaches zero.
signal died


@export var maximum_health: int = 10
var current_health: int


## Seeds current_health
func _ready() -> void:
	current_health = maximum_health


## Subtracts health and emits damaged, then died if it hit zero.
## The current_health <= 0 guard at the top makes this idempotent:
## calling it on a dead actor is a no op, so died fires exactly once.
## current_health can never leave [0, maximum_health]
func take_damage(amount: int) -> void:
	if amount <= 0:
		push_warning("HealthComponent.take_damage called with non-positive amount: %d" % amount)
		return
	if current_health <= 0:
		return
	var previous_health: int = current_health
	current_health = clamp(current_health - amount, 0, maximum_health)
	var actual_damage: int = previous_health - current_health
	if actual_damage > 0:
		damaged.emit(actual_damage, current_health, maximum_health)
	if current_health <= 0:
		died.emit()


## Adds health and emits healed. Dead actors can't be healed.
## current_health can never leave [0, maximum_health]
func heal(amount: int) -> void:
	if amount <= 0:
		push_warning("HealthComponent.heal called with non-positive amount: %d" % amount)
		return
	if current_health <= 0:
		return
	var previous_health: int = current_health
	current_health = clamp(current_health + amount, 0, maximum_health)
	var actual_heal: int = current_health - previous_health
	if actual_heal > 0:
		healed.emit(actual_heal, current_health, maximum_health)
