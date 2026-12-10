extends Control

@onready var dialogue_line = %DialogueLine
@onready var speaker_name = %SpeakerName
@onready var text_blip_sound = %TextBlipSound
@onready var text_blip_timer = %TextBlipTimer
@onready var sentence_pause_timer = %SentencePauseTimer

const ANIMATION_SPEED : int = 30
const NO_SOUND_CHARS : Array = ["!", "?"]


var animate_text : bool = false
var current_visible_characters : int = 0
var current_character_details : Dictionary
var current_character: Character.Name

func _ready() -> void:
	text_blip_timer.timeout.connect(_on_text_blip_timeout)
	sentence_pause_timer.timeout.connect(_on_sentence_pause_timeout)
	
func _process(delta):
	if animate_text and sentence_pause_timer.is_stopped():
		if dialogue_line.visible_ratio < 1:
			dialogue_line.visible_ratio += (1.0/dialogue_line.text.length()) * (ANIMATION_SPEED * delta)
			if dialogue_line.visible_characters > current_visible_characters:
				current_visible_characters = dialogue_line.visible_characters
				var current_char = dialogue_line.text[current_visible_characters - 1]
				if current_visible_characters < dialogue_line.text.length():
					var next_char = dialogue_line.text[current_visible_characters]
					if NO_SOUND_CHARS.has(current_char) and next_char == " ":
						text_blip_timer.stop()
						sentence_pause_timer.start()
		else:
			animate_text = false
			text_blip_timer.stop()
			
func change_line(character_name: Character.Name, line: String):
	current_character_details = Character.CHARACTER_DETAILS[character_name]
	speaker_name.text = current_character_details["name"]
	current_visible_characters = 0
	dialogue_line.text = line
	dialogue_line.visible_characters = 0
	animate_text = true
	text_blip_timer.start()
	
func _on_text_blip_timeout():
	text_blip_sound.play_sound(current_character_details)
	
func _on_sentence_pause_timeout():
	text_blip_timer.start()
