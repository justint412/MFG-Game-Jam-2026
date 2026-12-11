extends Control

@onready var health_row = %HealthRow
@onready var stamina_bar = %StaminaBar

func set_health(current: int, maximum: int) -> void:
	var slimes = health_row.get_children()
	for i in slimes.size():
		var slime: TextureRect = slimes[i]
		slime.visible = i < maximum
		var was_full = slime.modulate.a == 1.0
		var is_full = i < current
		slime.modulate.a = 1.0 if is_full else 0.25
		if was_full != is_full:
			_pop(slime)

func set_stamina(current: float, maximum: float) -> void:
	stamina_bar.max_value = maximum
	stamina_bar.value = current

func _pop(slime: TextureRect) -> void:
	slime.pivot_offset = slime.size / 2
	var tween = create_tween()
	tween.tween_property(slime, "scale", Vector2(1.3, 1.3), 0.08)
	tween.tween_property(slime, "scale", Vector2.ONE, 0.15)
