extends Area2D
@onready var fade: CanvasLayer = $Fade_Out


# Called when the node enters the scene tree for the first time.
func _ready():
	# Player enters area
	body_entered.connect(_on_entry)

func _on_entry(body):
	print("Player Entered")
	await fade.fade(1.0, 1.5).finished
	print("Faded")
