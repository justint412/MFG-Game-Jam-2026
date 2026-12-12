## laser beam!!!!!
class_name BossLaser
extends BossAttack


@export var damage_amount: int = 2
@export var spawn_position: Vector2 = Vector2.ZERO
@export var travel_direction: Vector2 = Vector2.RIGHT
@export var beam_length: float = 2000.0
@export var beam_width: float = 300.0

@onready var hitbox_component: HitboxComponent = $HitboxComponent
@onready var telegraph_visual: ColorRect = $TelegraphVisual
@onready var beam_visual: ColorRect = $BeamVisual
@onready var hitbox_shape: CollisionShape2D = $HitboxComponent/CollisionShape2D

## Positions the beam, aims it, sizes the visuals and hitbox, and shows
## the telegraph. Hitbox stays off until active.
func _on_windup_start() -> void:
	global_position = spawn_position
	rotation = travel_direction.angle()
	_update_beam_geometry()
	hitbox_component.attack_direction = travel_direction
	hitbox_component.damage_amount = damage_amount
	hitbox_component.deactivate()
	telegraph_visual.show()
	beam_visual.hide()

## Swap telegraph for solid beam, activate hitbox.
func _on_active_start() -> void:
	telegraph_visual.hide()
	beam_visual.show()
	hitbox_component.activate()

## Turn hitbox off, hide beam.
func _on_active_end() -> void:
	hitbox_component.deactivate()
	beam_visual.hide()

## Sizes the two ColorRects and the collision shape to match beam_length
## and beam_width. Called once at windup start.
func _update_beam_geometry() -> void:
	var half_height: float = beam_width / 2.0
	telegraph_visual.position = Vector2(0, -half_height)
	telegraph_visual.size = Vector2(beam_length, beam_width)
	beam_visual.position = Vector2(0, -half_height)
	beam_visual.size = Vector2(beam_length, beam_width)
	# Duplicate the shape so two simultaneous lasers don't share one
	# mutable RectangleShape2D and overwrite each other's sizes.
	var shape: RectangleShape2D = hitbox_shape.shape.duplicate()
	shape.size = Vector2(beam_length, beam_width)
	hitbox_shape.shape = shape
	hitbox_shape.position = Vector2(beam_length / 2.0, 0)
