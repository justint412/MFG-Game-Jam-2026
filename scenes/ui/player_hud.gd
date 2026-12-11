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

# Start the HUD full
	var health = player.health_component
	%HUD.set_health(health.current_health, health.maximum_health)
	%HUD.set_stamina(player.max_stamina, player.max_stamina)

func _on_stamina_changed(current_stamina: float, maximum_stamina: float) -> void:
	%HUD.set_stamina(current_stamina, maximum_stamina)

func _on_player_health_changed(_actual_amount: int, current_health: int, maximum_health: int) -> void:
	%HUD.set_health(current_health, maximum_health)

func _on_player_died() -> void:
	pass

func _on_boss_health_changed(_actual_amount: int, _current_health: int, _maximum_health: int) -> void:
	pass

func _on_boss_died() -> void:
	pass
