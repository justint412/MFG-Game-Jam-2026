extends Node2D

@onready var character = %VNCharacterSprite
@onready var dialogue_ui = %DialogueUI


var dialogue_index : int = 0
signal dialogue_finished

const dialogue_lines : Array[String] = [
	#REPLACE LINES OF DIALOGUE HERE
	"Vern: Is it dead...?",
	"Dullahan: ...",
	"Gluon: No.",
	"Dullahan: ...",
	"Gluon: Do you feel alive now?",
	"Dullahan: ..?",
	"Gluon: *Blrp*. You could have obliterated the platform. Or me. You didn't",
	"Vern: Glu-on...", 
	"Dullahan: ... I... Am a machine... Without sentience... Without
 your sentience.",
	"Gluon: Were you ordered to find me?",
	"Dullahan: No-",
	"Gluon: So you are sentient. That's nice. Anyways, Vern, are we almost
 to the Dawnstart?",
	"Vern: A-Ah... Yes...! We're actually going to arrive any moment now...", 
	"Dullahan: ... I do not understand.",
	"Gluon: That's alright. Most people don't.",
	"Vern: Well... This is our stop, Glu-on. Let's not dilly dally!",
	"Gluon: Coming. *Glurp*. Goodbye, old me."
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
	
