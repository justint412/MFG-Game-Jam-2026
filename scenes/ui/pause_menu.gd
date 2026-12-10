extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false 

		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()


func _on_resume_pressed() -> void:
	toggle_pause() 


func _on_exit_pressed() -> void:
	toggle_pause()
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn") 
	
	
func toggle_pause() -> void:
	get_tree().paused = not get_tree().paused
	visible = get_tree().paused
