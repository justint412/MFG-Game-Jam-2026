## Beat counter and clock for the boss fight. Tracks the elapsed time to
## signals on every music beat that everything that needs musical timing reads.
class_name Conductor
extends Node

signal beat_hit(beat_number: int)

@export var bpm: float = 120.0

## Seconds since the conductor was last reset.
var elapsed_time: float = 0.0
var current_beat: int = 0
var _running: bool = true

## Accumulates time and emits beat_hit for each beat crossed.
func _process(delta: float) -> void:
	if not _running:
		return
	elapsed_time += delta
	var beats_passed: int = int(floor(elapsed_time / get_beat_duration()))
	while current_beat < beats_passed:
		current_beat += 1
		beat_hit.emit(current_beat)

## Starts time count.
func start() -> void:
	_running = true

## Halts time count.
func stop() -> void:
	_running = false

## Set elapsed_time and current_beat to zero.
func reset() -> void:
	elapsed_time = 0.0
	current_beat = 0

## Seconds per beat.
func get_beat_duration() -> float:
	return 60.0 / bpm

## Seconds until the next beat_hit fires.
func get_time_to_next_beat() -> float:
	return get_beat_duration() - fmod(elapsed_time, get_beat_duration())
	
## Beat count as a float for anything needing sub beat precision
func get_elapsed_beats() -> float:
	return elapsed_time / get_beat_duration()
