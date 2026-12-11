class_name HitFlashComponent
extends Node

@export var target: ColorRect
@export var flash_color: Color = Color(1, 1, 1, 1)
@export var flash_duration: float = 0.1

var _original_color: Color = Color(1, 1, 1, 1)
var _flash_tween: Tween

## detects the target and captures its starting color.
func _ready() -> void:
	_original_color = target.color

## Sets the target to flash_color, then tweens back.
func flash() -> void:
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	target.color = flash_color
	_flash_tween = create_tween()
	_flash_tween.tween_property(target, "color", _original_color, flash_duration)
