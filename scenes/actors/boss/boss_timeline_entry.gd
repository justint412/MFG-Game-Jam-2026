## One attack entry on the boss timeline
class_name BossTimelineEntry
extends Resource

## Beat number which this attack's hitbox should actually be active.
@export var hit_beat: float = 0.0

## The attack scene to spawn. ITS ROOT MUST EXTEND BOSSATTACK
@export var attack_scene: PackedScene
