extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false 
#											calls function when previous statement is true
	get_node("settings").visibility_changed.connect(func():
#									If settings visible, pause menu not visible and vice versa	
		get_node("CenterContainer").visible = not get_node("settings").visible)
		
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
	music_player.stream_paused = true


func _on_settings_pressed() -> void:
	get_node("settings").visible = true
