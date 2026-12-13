class_name Character
extends Node

enum Name {
	GLUON,
	DULLAHAN,
	VERN
}

const CHARACTER_DETAILS : Dictionary = {
	Name.GLUON: {
		"name": "Gluon",
		"designation": "thing",
		"offset": Vector2(0,0),
		"sprite_frames": preload("res://scenes/actors/player/GLUON.png")
	},
	Name.DULLAHAN: {
		"name": "Dullahan",
		"designation": "thing",
		"offset": Vector2(15, 20),
		"sprite_frames": preload("res://scenes/actors/boss/dullahan.png")
	},
	Name.VERN: {
		"name": "Vern",
		"designation": "thing",
		"offset": Vector2(0,0),
		"sprite_frames": preload("res://scenes/actors/Vern.png")
	}
}

static func get_enum_from_string(string_value: String) -> int:
	var upper_string = string_value.to_upper()
	if Name.has(upper_string):
			return Name[upper_string]
	else:
		push_error("Invalid Character name: " + string_value)
		return -1
		
