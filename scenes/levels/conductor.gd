## Beat counter and clock for the boss fight. Tracks the elapsed time to
## signals on every music beat that everything that needs musical timing reads.
class_name Conductor
extends Node

signal beat_hit(beat_number: int)
signal looped(loop_beat: float)

@export var bpm: float = 120.0
@export var music_player: AudioStreamPlayer
@export var first_beat_offset: float = 0.0
@export var loop_from_beat: float = 0.0
@export var loop_end_beat: float = 0.0

## Seconds since the conductor was last reset.
var elapsed_time: float = 0.0
var current_beat: int = 0
var _last_song_position: float = 0.0

func _ready() -> void:
	music_player.stream.loop = true
	music_player.stream.loop_offset = first_beat_offset + loop_from_beat * get_beat_duration()
	music_player.play()

## Accumulates time and emits beat_hit for each beat crossed.
func _process(_delta: float) -> void:
	var loop_end_time: float = first_beat_offset + loop_end_beat * get_beat_duration()
	if music_player.get_playback_position() >= loop_end_time:
		music_player.seek(music_player.stream.loop_offset)
	var song_position: float = music_player.get_playback_position()
	if song_position < _last_song_position - 1.0:
		current_beat = int(ceil(loop_from_beat)) - 1
		looped.emit(loop_from_beat)
	_last_song_position = song_position
	elapsed_time = song_position - first_beat_offset
	elapsed_time += AudioServer.get_time_since_last_mix()
	elapsed_time -= AudioServer.get_output_latency()
	var beats_passed: int = int(floor(elapsed_time / get_beat_duration()))
	while current_beat < beats_passed:
		current_beat += 1
		beat_hit.emit(current_beat)

## Starts time count.
func start() -> void:
	music_player.stream_paused = false

## Halts time count.
func stop() -> void:
	music_player.stream_paused = true

## Set elapsed_time and current_beat to zero.
func reset() -> void:
	current_beat = 0
	_last_song_position = 0.0
	music_player.play(0.0)

## Seconds per beat.
func get_beat_duration() -> float:
	return 60.0 / bpm

## Seconds until the next beat_hit fires.
func get_time_to_next_beat() -> float:
	return get_beat_duration() - fposmod(elapsed_time, get_beat_duration())
	
## Beat count as a float for anything needing sub beat precision
func get_elapsed_beats() -> float:
	return elapsed_time / get_beat_duration()
