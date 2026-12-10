extends Control

		
func _on_return_pressed() -> void:
	visible = false

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause"):
		#Makes sure only one node receives the escape key
		get_viewport().set_input_as_handled()
		visible = false
