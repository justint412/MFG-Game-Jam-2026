extends Area2D

@export var dialogue_scene: PackedScene
var triggered := false

# Called when the node enters the scene tree for the first time.
func _ready():
	body_entered.connect(_on_entry)

func _on_entry(body):
	if triggered:
		return
		
	if body.is_in_group("Player"):
		triggered = true
		print("Player Entered Area")
		print("Dialogue scene: ", dialogue_scene)
		
		GameManager.start_vn(dialogue_scene)
