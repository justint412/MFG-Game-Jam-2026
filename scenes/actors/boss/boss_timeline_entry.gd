## One attack entry on the boss timeline
class_name BossTimelineEntry
extends Resource

## Beat number which this attack's hitbox should actually be active.
@export var hit_beat: float = 0.0

## The attack scene to spawn. ITS ROOT MUST EXTEND BOSSATTACK
@export var attack_scene: PackedScene

## Overrides for the attack's values. Leave at -1 to use the scene's own value.
@export var windup_override: float = -1.0
@export var active_override: float = -1.0
@export var recovery_override: float = -1.0
@export var damage_override: int = -1
@export_group("Placement Override (laser)")
@export var override_placement: bool = false
@export var spawn_position_override: Vector2 = Vector2.ZERO
@export var direction_override: Vector2 = Vector2.RIGHT
@export var beam_length_override: float = -1.0
@export var beam_width_override: float = -1.0
