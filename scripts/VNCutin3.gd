extends Node2D

@onready var character = %VNCharacterSprite
@onready var dialogue_ui = %DialogueUI


var dialogue_index : int = 0
signal dialogue_finished

const dialogue_lines : Array[String] = [
	#REPLACE LINES OF DIALOGUE HERE
	"Dullahan: Ah. That's a lot of lasers.", #SHOULD BE VERN
	"Gluon: I don't want to be microwaved. *Blrp*",
	"Dullahan: I'll figure it out, just sit tight and-", #SHOULD BE VERN
	"Dullahan: ...", # ACTUALLY DULLAHAN
	"Dullahan: H-Huh?! Is that...?", #SHOULD BE VERN
	"Gluon: Dullahan.",
	"Dullahan: I'll deactivate the lasers. Hold it off!" #SHOULD BE VERN
	]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#process the first line of dialogue
	dialogue_index = 0
	process_current_line()
	
func _input(event):
	if event.is_action_pressed("next_line"):
		if dialogue_index < len(dialogue_lines) - 1:
			dialogue_index +=1
			process_current_line()
		else:
			close_VN()
			dialogue_finished.emit()

func parse_line(line: String):
	var line_info = line.split(":")
	assert(len(line_info) >= 2)
	return {
		"speaker_name": line_info[0],
		"dialogue_line": line_info[1]
	}
func process_current_line():
	var line = dialogue_lines[dialogue_index]
	var line_info = parse_line(line)
	var character_name = Character.get_enum_from_string(line_info["speaker_name"])
	dialogue_ui.change_line(character_name, line_info["dialogue_line"])
	character.change_character(line_info["speaker_name"])
	
func close_VN(): 
	get_tree().paused = false
	GameManager.dialogue_running = false
	queue_free()
	
