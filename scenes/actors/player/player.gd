## Player orchestrator. Handles movement, block/parry, and
## spawning health orbs when damaged. Combat math lives in components.
class_name Player
extends CharacterBody2D


## Movement vars
const SPEED: float = 300.0
const JUMP_VELOCITY: float = -520.0
const GRAVITY: float = 1400.0
const CROUCH_SPEED_MULTIPLIER: float = 0.4

## Damage subtracted from each hit while a normal block is held (not a parry).
@export var block_flat_reduction: int = 1

## Blockable arc
@export var block_arc_degrees: float = 120.0

## Seconds after pressing Block during which a hit is treated as a parry.
@export var parry_window_seconds: float = 0.2

## The orb scene spawned for each point of health lost. Assign in the Inspector.
@export var health_orb_scene: PackedScene

@onready var health_component: HealthComponent = $HealthComponent
@onready var hurtbox_component: HurtboxComponent = $HurtboxComponent
@onready var parry_window_timer: Timer = $ParryWindowTimer

var is_blocking: bool = false
var is_within_parry_window: bool = false

## Last valid facing direction, used as a fallback when the mouse overlaps
## the player exactly and direction cannot be derived.
var _last_valid_facing: Vector2 = Vector2.RIGHT

## Wires component signals and configures the parry timer.
func _ready() -> void:
	health_component.damaged.connect(_on_health_component_damaged)
	health_component.died.connect(_on_health_component_died)
	parry_window_timer.one_shot = true
	parry_window_timer.wait_time = parry_window_seconds
	parry_window_timer.timeout.connect(_on_parry_window_timer_timeout)

## Routes input events. Block is press/release (not held-polled)
## because the parry window starts on the initial press.
func _unhandled_input(event: InputEvent) -> void:
	_handle_block_input(event)
	_handle_debug_input(event)

## per tick movement stuff
func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	_handle_jump()
	_handle_horizontal_movement()
	move_and_slide()

# Movement

## Adds downward velocity only while airborne.
func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta

## Sets upward velocity on a fresh jump press while grounded.
func _handle_jump() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

## Sets horizontal velocity, slowed while crouching.
func _handle_horizontal_movement() -> void:
	print("input: ", Input.get_axis("move_left", "move_right"))
	var direction: float = Input.get_axis("move_left", "move_right")
	var current_speed: float = SPEED
	if Input.is_action_pressed("crouch") and is_on_floor():
		current_speed *= CROUCH_SPEED_MULTIPLIER
	velocity.x = direction * current_speed

# Block / parry

## Starts a parry window on block press and ends block state on release.
func _handle_block_input(event: InputEvent) -> void:
	if event.is_action_pressed("block"):
		is_blocking = true
		is_within_parry_window = true
		parry_window_timer.start()
	elif event.is_action_released("block"):
		is_blocking = false
		is_within_parry_window = false

## Closes the parry window. Still blocking if the button is held, just no parry.
func _on_parry_window_timer_timeout() -> void:
	is_within_parry_window = false

## Returns direction player is facing.
func _get_facing_direction() -> Vector2:
	var to_mouse: Vector2 = get_global_mouse_position() - global_position
	if to_mouse.length() < 1.0:
		return _last_valid_facing
	_last_valid_facing = to_mouse.normalized()
	return _last_valid_facing

## Returns true if incoming attack's origin is within block arc.
## attack_origin_direction = -damage_data.direction = from player toward attacker.
func _is_hit_within_block_arc(damage_data: DamageData) -> bool:
	# Unset direction = blockable.
	if damage_data.direction == Vector2.ZERO:
		return true
	var facing: Vector2 = _get_facing_direction()
	var attack_origin_direction: Vector2 = -damage_data.direction.normalized()
	var angle_degrees: float = abs(rad_to_deg(facing.angle_to(attack_origin_direction)))
	return angle_degrees <= block_arc_degrees / 2.0

## Called by HurtboxComponent before damage is applied. True if the
## hit should be fully negated (parry, or fully-blocked small hit);
## otherwise block damage reduce damage_data.amount and returns false.
func try_intercept_damage(damage_data: DamageData) -> bool:
	if not is_blocking:
		return false
	if not _is_hit_within_block_arc(damage_data):
		return false
	if is_within_parry_window:
		return true
	damage_data.amount = maxi(0, damage_data.amount - block_flat_reduction)
	return damage_data.amount == 0

# Health / orbs

## Spawns one orb per point of health actually lost.
func _on_health_component_damaged(actual_amount: int, current_health: int, _maximum_health: int) -> void:
	if current_health <= 0:
		return
	_spawn_health_orbs(actual_amount)

## Instances and places one orb per point of damage, scattered around the player.
func _spawn_health_orbs(orb_count: int) -> void:
	if health_orb_scene == null:
		push_warning("Player.health_orb_scene is not set — no orbs will spawn.")
		return
	for i in range(orb_count):
		var orb: HealthOrb = health_orb_scene.instantiate()
		orb.heal_amount = 1
		var scatter: Vector2 = Vector2(randf_range(-24.0, 24.0), randf_range(-20.0, -6.0))
		orb.position = position + scatter
		get_parent().add_child.call_deferred(orb)

## play on death thing, LATER WE'LL HAVE A DEATH SCREEN OR SOMETHING
func _on_health_component_died() -> void:
	print("Player died")

# Debug

## DEBUG: Press K to take 1-3 random damage.
func _handle_debug_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_K:
		health_component.take_damage(randi_range(1, 3))
