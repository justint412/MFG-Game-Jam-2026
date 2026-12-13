extends Area2D


# Called when the node enters the scene tree for the first time.
func _ready():
	# Player enters area
	body_entered.connect(_on_entry)

func _on_entry(body):
	# Ensures cut-ins / areas are only triggered once
	if body.is_in_group("Player"):
		print("Player Entered Area")
		get_parent().allow_sequenced_parry()
		if get_parent().sequenced_parry_on:
			print("Can special parry")
