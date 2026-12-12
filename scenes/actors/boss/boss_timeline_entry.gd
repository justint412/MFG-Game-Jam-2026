## One attack entry on the boss timeline
## -1 uses default values (have to set the hit beat)
## Sections for specific attacks, if altering the values change bool to true
@tool
class_name BossTimelineEntry
extends Resource

## Beats to start the telegraph and when to atcually start the hitbox
@export var telegraph_beat: float = -1
@export var hit_beat: float = 0.0

## The attack scene to spawn. ITS ROOT MUST EXTEND BOSSATTACK
@export var attack_scene: PackedScene

## Overrides for the attack's values.
@export var active_override: float = -1.0
@export var recovery_override: float = -1.0
@export var damage_override: int = -1
@export_group("Laser Overrides")
@export var override_placement: bool = false
@export var spawn_position_override: Vector2 = Vector2.ZERO
@export var direction_override: Vector2 = Vector2.RIGHT
@export var beam_length_override: float = -1.0
@export var beam_width_override: float = -1.0
@export_group("Movement Overrides")
@export var override_target: bool = false
@export var target_position_override: Vector2 = Vector2.ZERO
var spawn_beat: float = 0.0
