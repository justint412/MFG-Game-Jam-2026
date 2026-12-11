class_name LaserPillar
extends Node2D
## Telegraphed vertical laser beam
## Cycles: idle (attack_interval), telegraph, active, repeat

## Seconds between attacks (start of idle to start of next idle).
@export var attack_interval: float = 3.0

## Seconds the warning strip is shown before damage is live.
@export var telegraph_duration: float = 0.8

## Seconds the beam is damaging. Once this ends, the hitbox deactivates.
@export var active_duration: float = 0.3

## Damage per hit.
@export var damage_amount: int = 0


@onready var hitbox: HitboxComponent = $HitboxComponent
@onready var telegraph_visual: ColorRect = $TelegraphVisual
@onready var beam_visual: ColorRect = $BeamVisual


## Configures the hitbox and starts the attack cycle
func _ready() -> void:
	hitbox.damage_amount = damage_amount
	hitbox.deactivate()
	telegraph_visual.hide()
	beam_visual.hide()
	_run_cycle()

## endless attack loop
func _run_cycle() -> void:
	while true:
		print("laser cycle start")
		await get_tree().create_timer(attack_interval).timeout
		await _telegraph()
		await _fire()

## Shows the warning strip, giving the player time to react before damage.
func _telegraph() -> void:
	print("telegraph")
	telegraph_visual.show()
	await get_tree().create_timer(telegraph_duration).timeout

## Hides the warning, shows the beam, enables the hitbox, then disables it
func _fire() -> void:
	telegraph_visual.hide()
	beam_visual.show()
	hitbox.activate()
	await get_tree().create_timer(active_duration).timeout
	hitbox.deactivate()
	beam_visual.hide()
