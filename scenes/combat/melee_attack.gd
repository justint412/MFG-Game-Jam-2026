## Melee swing. Handles its own windup, active, and recovery
## spawned by the player
class_name MeleeAttack
extends Node2D


@export var windup_time: float = 0.00
@export var active_time: float = 0.1
@export var recovery_time: float = 0.1
@export var damage_amount: int = 1

## Node2D this attack is anchored to. Set by the spawner before _ready() runs.
## The attack snaps to this node's global position every physics tick and
## aims at the mouse. If null attack stays where it spawned.
var follow_target: Node2D = null


@onready var hitbox_component: HitboxComponent = $HitboxComponent
@onready var phase_timer: Timer = $PhaseTimer
@onready var slash: Sprite2D = $Slash


## Configures the hitbox aims once and starts attack lifecycle
func _ready() -> void:
	hitbox_component.damage_amount = damage_amount
	_update_aim()
	phase_timer.one_shot = true
	_play_slash()
	_run_lifecycle()

## Tracks the follow target position and mouse direction every physics tick.
func _physics_process(_delta: float) -> void:
	_update_aim()

## Snaps position to the follow target and rotates toward the mouse.
## Also updates attack direction as aim
func _update_aim() -> void:
	if is_instance_valid(follow_target):
		global_position = follow_target.global_position
	rotation = (get_global_mouse_position() - global_position).angle()
	hitbox_component.attack_direction = Vector2.from_angle(rotation)

## Windup, active, recovery, free.
func _run_lifecycle() -> void:
	await _wait(windup_time)
	hitbox_component.activate()
	await _wait(active_time)
	hitbox_component.deactivate()
	await _wait(recovery_time)
	queue_free()

## Starts the shared Timer and awaits its timeout.
func _wait(duration: float) -> void:
	phase_timer.start(maxf(duration,0.001))
	await phase_timer.timeout


func _play_slash() -> void:
	var duration: float = windup_time + active_time + recovery_time
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(slash, "modulate:a", 0.0, duration)
	tween.tween_property(slash, "scale", slash.scale * 1.3, duration)
