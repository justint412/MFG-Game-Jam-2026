extends Control
@onready var test_arena: Node2D = $"../.."

@export var boss: Boss

@export var pause_menu: Node

func _ready() -> void:
	hide()
	boss.boss_died.connect(_on_boss_died)


func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/narrative/TestVNScene.tscn")

	
func _on_quit_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn") 


func _on_boss_died() -> void:
	await get_parent().get_parent().play_after_fight_dialogue()
	
	show()
	pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	get_tree().paused = true


func _on_credits_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/credits_menu.tscn")
