extends Control

var master_bus_index = AudioServer.get_bus_index("Master")
# Called when the node enters the scene tree for the first time.



func _on_master_volume_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(master_bus_index, linear_to_db(value))
