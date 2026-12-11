## Base class for boss attacks. There's a windup, active window, and recovery.
## Subclasses override the four _on_ hooks, timing is owned by this class
class_name BossAttack
extends Node2D


@export var windup_beats: float = 0.5
@export var active_beats: float = 0.5
@export var recovery_beats: float = 0.5

var conductor: Conductor
var boss: Node2D
var player: Node2D


## Runs the attack lifecycle
func _ready() -> void:
	_run_lifecycle()

## Drives the timing. Uses Timers based on seconds derived from the
## conductor's beat duration, so BPM changes propagate automatically.
func _run_lifecycle() -> void:
	_on_windup_start()
	await _wait_beats(windup_beats)
	_on_active_start()
	await _wait_beats(active_beats)
	_on_active_end()
	await _wait_beats(recovery_beats)
	_on_complete()
	queue_free()

## Converts beats to seconds and waits that duration.
func _wait_beats(beats: float) -> void:
	var seconds: float = beats * conductor.get_beat_duration()
	await get_tree().create_timer(seconds).timeout


# Hooks. Subclasses override.

## Called immediately. Should set up the attack details (aim, position, etc.)
func _on_windup_start() -> void:
	pass

## Called when the windup finishes and the hitbox should activate.
func _on_active_start() -> void:
	pass

## Called when the active window ends and the hitbox should deactivate.
func _on_active_end() -> void:
	pass

## Called just before queue_free. Play end-of-attack cleanup here.
func _on_complete() -> void:
	pass
