extends Node

var dialogue_running := false 
signal dialogue_finished

# Functionality for triggered VN scenes via area2D
func start_vn(scene: PackedScene):
	if dialogue_running:
		return
	else:
		dialogue_finished.emit()
	
	dialogue_running = true
	get_tree().paused = true
	
	var dialogue = scene.instantiate()
	
	get_tree().root.add_child(dialogue)
	dialogue.process_mode = Node.PROCESS_MODE_ALWAYS
	
	return dialogue
