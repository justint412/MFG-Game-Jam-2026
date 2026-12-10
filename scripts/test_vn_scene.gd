extends Node2D

@onready var character = %CharacterPlaceholder
@onready var dialogue_ui = %DialogueUI

const dialogue_lines : Array[String] = [
	#REPLACE LINES OF DIALOGUE HERE
	"Gluon: Meowdy",
	"Dullahan: .....",
	"Gluon: Well, that's not nice seeing that you were my former body",
	"Dullahan: ..",
	"Gluon: Not particularly" 
	]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#process the first line of dialogue
	process_line(parse_line(dialogue_lines[0]))
	
func _input(event):
	pass
	

func parse_line(line: String):
	var line_info = line.split(":")
	assert(len(line_info) >= 2)
	return {
		"speaker_name": line_info[0],
		"dialogue_line": line_info[1]
	}
func process_line(line_info: Dictionary):
	dialogue_ui.speaker_name.text = line_info["speaker_name"]
	dialogue_ui.dialogue_line.text = line_info["dialogue_line"]
