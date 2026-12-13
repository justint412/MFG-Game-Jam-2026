extends Area2D


# Called when the node enters the scene tree for the first time.
func _ready():
	# Player enters area
	body_entered.connect(_on_entry)

func _on_entry(body):
	print("Player Entered")
	get_tree().change_scene_to_file("res://scenes/levels/TestTutorial2.tscn")
