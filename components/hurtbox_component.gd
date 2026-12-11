## Receives damage. Gives its owner a chance to block/parry
## before applying damage to the sibling HealthComponent.
class_name HurtboxComponent
extends Area2D


@export var is_vulnerable: bool = true

## Entry point for all incoming damage. Called by HitboxComponent on overlap.
func receive_hit(damage_data: DamageData) -> void:
	if not is_vulnerable: 
		return
	
	var owner_node: Node = get_parent()

	# Ask the owner if it wants to intercept. Owners without this method
	# (orbs) skip the check and take damage normally.
	if owner_node.has_method("try_intercept_damage"):
		if owner_node.try_intercept_damage(damage_data):
			return

	var health_component: HealthComponent = owner_node.get_node_or_null("HealthComponent")
	health_component.take_damage(damage_data.amount)
