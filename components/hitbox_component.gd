## Deals damage when it overlaps a HurtboxComponent.
## Starts DISABLED.
## An attack must call activate() during active window then deactivate().
## Tracks which actors it has already hit during the current activation, so
## one activation damages each actor at most once even when multiple
## hurtboxes overlap (player + orbs) or the target leaves and enters again

class_name HitboxComponent
extends Area2D


@export var damage_amount: int = 1


## Used by directional blocking. Orchestrator sets this
@export var attack_direction: Vector2 = Vector2.ZERO


## Orchestrators use this for hit-stop, screen shake, VFX, and sound.
signal hit_landed(damage_data: DamageData)


## List of already hit actors. Cleared on activate(), so the attack can hit
## the same targets again in consecutive windows
var _hit_targets: Array[Node] = []


## Starts disabled and connects overlap detection.
func _ready() -> void:
	monitoring = false
	area_entered.connect(_on_area_entered)


## Turns the hitbox on and resets the hit list.
## Call at the start of an attack's active window.
func activate() -> void:
	_hit_targets.clear()
	monitoring = true


## Turns the hitbox off. Call at the end of an attack's active window.
func deactivate() -> void:
	monitoring = false


## Packages the hit as DamageData for the hurtbox.
## Skips non HurtboxComponent overlaps and actors already hit.
func _on_area_entered(area: Area2D) -> void:
	if not area is HurtboxComponent:
		return
	# Track by the hurtbox's owning actor, not the hurtbox node itself, so
	# multiple hurtboxes on the same actor don't cause extra hits.
	var target_actor: Node = area.get_parent()
	if target_actor in _hit_targets:
		return
	_hit_targets.append(target_actor)
	var damage_data := DamageData.new(damage_amount, owner, attack_direction)
	area.receive_hit(damage_data)
	hit_landed.emit(damage_data)
