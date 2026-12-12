extends Control

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/Start_Black_Screen.tscn") # Replace with function body.


func _on_exit_pressed() -> void:
	get_tree().quit() # Replace with function body.


func _on_credits_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/credits_menu.tscn") # Replace with function body.
