## Runtime data describing a single hit. Created by HitboxComponent
## for each hit then passed to the HurtboxComponent.
## RefCounted because this is a transient runtime struct.
class_name DamageData
extends RefCounted


## How much damage this hit deals.
var amount: int = 0


## The node that caused this hit (for VFX colouring).
var source: Node = null


## Unit vector describing the direction the attack is travelling
## Vector2.ZERO means "unset" and is treated as blockable by the player.
var direction: Vector2 = Vector2.ZERO


## Builds one hit's worth of data.
func _init(p_amount: int = 0, p_source: Node = null, p_direction: Vector2 = Vector2.ZERO) -> void:
	amount = p_amount
	source = p_source
	direction = p_direction
