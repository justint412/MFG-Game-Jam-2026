class_name PlayerHUD
extends CanvasLayer

@export var player: Player
@export var boss: Boss

func _ready() -> void:
	player.stamina_changed.connect(_on_stamina_changed)
	player.health_component.damaged.connect(_on_player_health_changed)
	player.health_component.healed.connect(_on_player_health_changed)
	player.player_died.connect(_on_player_died)
	boss.health_component.damaged.connect(_on_boss_health_changed)
	boss.health_component.healed.connect(_on_boss_health_changed)
	boss.boss_died.connect(_on_boss_died)

func _on_stamina_changed(_current_stamina: float, _maximum_stamina: float) -> void:
	pass

func _on_player_health_changed(_actual_amount: int, _current_health: int, _maximum_health: int) -> void:
	pass

func _on_player_died() -> void:
	pass

func _on_boss_health_changed(_actual_amount: int, _current_health: int, _maximum_health: int) -> void:
	pass

func _on_boss_died() -> void:
	pass
