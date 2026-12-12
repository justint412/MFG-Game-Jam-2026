extends Control

@export var player: Player

@export var pause_menu: Node

func _ready() -> void:
	hide()
	player.player_died.connect(_on_player_died)


func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

	
func _on_quit_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn") 


func _on_tutorial_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/levels/TestTutorial1.tscn") 


func _on_player_died() -> void:
	show()
	pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	get_tree().paused = true
