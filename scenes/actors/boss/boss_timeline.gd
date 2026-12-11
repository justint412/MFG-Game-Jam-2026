## Fires attacks on their scheduled hit_beats.
## hit_beat is when the hitbox should be active, not start telegraphing.
class_name BossTimeline
extends Node

@export var conductor: Conductor
@export var boss: Node2D
@export var player: Node2D
@export var entries: Array[BossTimelineEntry] = []

## When the list runs out, jump back to this beat and replay from there
## Set to -1 to turn looping off
@export var loop_from_beat: float = -1.0

## How many beats of calm to leave after the last attack before looping.
@export var loop_gap_beats: float = 4.0

## Spawn beat for each entry. Worked out at start, so the per frame
## check is just a single number comparison per entry.
var _spawn_beats: Array[float] = []

## The next entry to fire.
var _next_index: int = 0

## offset added to the clock so a loop pass counts from loop_from_beat
var _timeline_offset: float = 0.0


## Sort the entries and work out when each attack needs to be spawned
## so its hitbox lands on its hit beat.
func _ready() -> void:
	entries.sort_custom(func(a: BossTimelineEntry, b: BossTimelineEntry) -> bool:
		return a.hit_beat < b.hit_beat
	)

	for entry in entries:
		var temp: BossAttack = entry.attack_scene.instantiate()
		_spawn_beats.append(entry.hit_beat - temp.windup_beats)
		temp.free()


## Fire any attacks whose spawn beat is passed over, and check if the looping
func _process(_delta: float) -> void:
	var current_beat: float = conductor.get_elapsed_beats() - _timeline_offset
	while _next_index < entries.size() and current_beat >= _spawn_beats[_next_index]:
		_fire_entry(entries[_next_index])
		_next_index += 1
	_check_loop(current_beat)


## Spawn an attack and give it data
func _fire_entry(entry: BossTimelineEntry) -> void:
	var attack: BossAttack = entry.attack_scene.instantiate()
	attack.conductor = conductor
	attack.boss = boss
	attack.player = player
	add_child(attack)


## If every entry is fired and loop_from_beat is not -1, jump to that beat
func _check_loop(current_beat: float) -> void:
	if loop_from_beat < 0.0:
		return
	if _next_index < entries.size():
		return
	var last_hit_beat: float = entries[entries.size() - 1].hit_beat
	if current_beat < last_hit_beat + loop_gap_beats:
		return
	_timeline_offset += last_hit_beat + loop_gap_beats - loop_from_beat
	# Start firing from the first entry at or after loop_from_beat.
	_next_index = 0
	while entries[_next_index].hit_beat < loop_from_beat:
		_next_index += 1
