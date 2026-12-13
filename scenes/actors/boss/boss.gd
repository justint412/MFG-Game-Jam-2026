class_name Boss
extends CharacterBody2D
## Boss orchestrator. Dummy version

@onready var health_component: HealthComponent = $HealthComponent
@onready var hurtbox_component: HurtboxComponent = $HurtboxComponent
@onready var hit_flash_component: HitFlashComponent = $HitFlashComponent

signal boss_died
signal phase_change(new_phase)

var current_phase = 1


## health signals
func _ready() -> void:
	health_component.damaged.connect(_on_health_component_damaged)
	health_component.died.connect(_on_health_component_died)
	# JUST HERE TO VERIFY THE CONDUCTOR IS TICKING, REMOVE WHEN TIMELINE DONE
	$Conductor.beat_hit.connect(_on_beat_hit)

func _on_health_component_damaged(actual_amount: int, current_health: int, maximum_health: int) -> void:
	hit_flash_component.flash()
	print("Boss HP: %d/%d (-%d)" % [current_health, maximum_health, actual_amount])

## Placeholder death handler
func _on_health_component_died() -> void:
	boss_died.emit()

## DEBUG: check if conductor  is ticking
func _on_beat_hit(beat_number: int) -> void:
	print("Beat:", beat_number, " | time to next: ", $Conductor.get_time_to_next_beat())

## move boss to the world position
var _move_tween: Tween
func move_to (target: Vector2, seconds: float) -> void:
	if _move_tween != null and _move_tween.is_valid():
		_move_tween.kill()
	_move_tween = create_tween()
	_move_tween.tween_property(self, "global_position", target, seconds) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		
func _change_phase():
	current_phase += 1
	phase_change.emit(current_phase)
