extends Node2D

@onready var sprite = $Sprite2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func change_character(character_name: String) -> void:
	var id = Character.get_enum_from_string(character_name)
	if id == -1:
		return
	var details = Character.CHARACTER_DETAILS[id]
	sprite.texture = Character.CHARACTER_DETAILS[id]["sprite_frames"]
	sprite.position = details.get("offset", Vector2.ZERO)
