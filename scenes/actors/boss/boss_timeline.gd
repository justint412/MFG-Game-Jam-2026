## Fires attacks on their scheduled hit_beats.
## hit_beat is when the hitbox should be active, not start telegraphing.
@tool
class_name BossTimeline
extends Node

@export var conductor: Conductor
@export var boss: Node2D
@export var player: Node2D
@export_tool_button("Sort by hit beat") var sort_button = _sort_entries_by_hit_beat
@export var entries: Array[BossTimelineEntry] = []:
	set(value):
		entries = value
		for i in entries.size():
			if entries[i] == null:
				entries[i]= BossTimelineEntry.new()


## The next entry to fire.
var _next_index: int = 0

## Sort the entries and work out when each attack needs to be spawned
## so its hitbox lands on its hit beat.
func _ready () -> void:
	if Engine.is_editor_hint():
		return
	for entry in entries:
		if entry.telegraph_beat >= 0.0:
			entry.spawn_beat = entry.telegraph_beat
		else:
			var temp: BossAttack = entry.attack_scene.instantiate()
			entry.spawn_beat = entry.hit_beat - temp.windup_beats
			temp.free()
	entries.sort_custom(func(a: BossTimelineEntry, b: BossTimelineEntry) -> bool:
		return a.spawn_beat< b.spawn_beat
	)
	conductor.looped.connect(_on_conductor_looped)

## Fire any attacks whose spawn beat is passed over, and check if the looping
func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var current_beat: float = conductor.get_elapsed_beats()
	while _next_index < entries.size() and current_beat >= entries[_next_index].spawn_beat:
		_fire_entry(entries[_next_index])
		_next_index += 1


## Spawn an attack and give it data
func _fire_entry(entry: BossTimelineEntry) -> void:
	var attack: BossAttack = entry.attack_scene.instantiate()
	attack.conductor = conductor
	attack.boss = boss
	attack.player = player
	if entry.telegraph_beat >= 0.0:
		attack.windup_beats = entry.hit_beat - entry.telegraph_beat
	if entry.active_override >= 0.0:
		attack.active_beats = entry.active_override
	if entry.recovery_override >= 0.0:
		attack.recovery_beats = entry.recovery_override
	if entry.damage_override >= 0:
		attack.set("damage_amount", entry.damage_override)
	if entry.override_placement:
		attack.set("spawn_position", entry.spawn_position_override)
		attack.set("travel_direction", entry.direction_override)
	if entry.beam_length_override >= 0.0:
		attack.set("beam_length", entry.beam_length_override)
	if entry.beam_width_override >= 0.0:
		attack.set("beam_width", entry.beam_width_override)
	if entry.override_target:
		attack.set("target_position", entry.target_position_override)
	add_child(attack)

func _on_conductor_looped(loop_beat: float) -> void:
	_next_index = 0
	while _next_index< entries.size() and entries[_next_index].spawn_beat < loop_beat:
		_next_index += 1

func _sort_entries_by_hit_beat () -> void:
	var sorted: Array[BossTimelineEntry] = entries.duplicate()
	sorted.sort_custom(func(a: BossTimelineEntry, b: BossTimelineEntry) -> bool:
		return a.hit_beat < b.hit_beat
		)
	entries = sorted
	notify_property_list_changed()
