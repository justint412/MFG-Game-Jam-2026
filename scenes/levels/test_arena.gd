extends Node2D

var phase_2_VN = preload("res://scenes/narrative/Boss_Phase_2.tscn")
var phase_3_VN = preload("res://scenes/narrative/Boss_Phase_3.tscn")
var after_fight_VN = preload("res://scenes/narrative/Boss_After_Fight_VN.tscn")

# Called when the node enters the scene tree for the first time.
func _ready():
	$Boss.phase_change.connect(_on_boss_phase_change)
	

func _on_boss_phase_change(new_phase):
	
	match new_phase:
		2:
			await GameManager.start_vn(phase_2_VN).dialogue_finished
		3:
			await GameManager.start_vn(phase_3_VN).dialogue_finished

func play_after_fight_dialogue():
	await GameManager.start_vn(after_fight_VN).dialogue_finished
