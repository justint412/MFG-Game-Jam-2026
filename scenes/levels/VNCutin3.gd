extends Area2D

@export var dialogue_scene: PackedScene
var triggered := false

# Called when the node enters the scene tree for the first time.
func _ready():
	# Player enters area
	body_entered.connect(_on_entry)

func _on_entry(body):
	# Ensures cut-ins / areas are only triggered once
	if triggered:
		return
		
	if body.is_in_group("Player"):
		triggered = true
		print("Player Entered Area")
		print("Dialogue scene: ", dialogue_scene)
		
		# Plays specified VN scene found in the area2D node
		await GameManager.start_vn(dialogue_scene).dialogue_finished
		get_parent().spawn_enemy()
		
