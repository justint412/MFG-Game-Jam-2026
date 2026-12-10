class_name LaserPillarSolid
extends Node2D
## A solid laser beam

## Damage per hit.
@export var damage_amount: int = 2

@onready var hitbox: HitboxComponent = $HitboxComponent
@onready var beam_visual: ColorRect = $BeamVisual


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hitbox.damage_amount = damage_amount
	hitbox.activate()
