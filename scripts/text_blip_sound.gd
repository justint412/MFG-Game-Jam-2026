extends AudioStreamPlayer

const sounds : Dictionary = {
	"thing": preload("res://assets/audio/music/test_music/speech2.ogg")
}

func play_sound(character_details: Dictionary):
	var character_designation = character_details["designation"]
	stream = sounds[character_designation]
	play()
