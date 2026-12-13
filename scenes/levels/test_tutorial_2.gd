extends Node2D

var sequenced_parry_on = false
var passed_sequenced_parry = false

# Called when the node enters the scene tree for the first time.
func _ready():
	$Player.successful_parry.connect(_on_player_parry)

func _on_player_parry():
	if sequenced_parry_on:
		sequenced_parry()
	
	
func allow_sequenced_parry():
	sequenced_parry_on = true 
	
func sequenced_parry():
	sequenced_parry_on = false
	passed_sequenced_parry = true
	
func spawn_enemy():
	var enemy_scene = preload("res://scenes/actors/boss/boss.tscn")
	var enemy = enemy_scene.instantiate()
	
	add_child(enemy)
	
	enemy.global_position = $DullahanSpawnPoint.global_position
