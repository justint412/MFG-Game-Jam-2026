extends AnimatableBody2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var trigger_spot: Area2D = $Area2D

var triggered := false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	trigger_spot.body_entered.connect(_on_entry)
	

func _on_entry(body: Node2D) -> void:
	print("Something entered")
	if triggered:
			return
	if body.is_in_group("Player"):
		print("Player Trigger")
		triggered = true
		animation_player.play("move")
