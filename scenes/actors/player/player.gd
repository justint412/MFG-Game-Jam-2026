## Player orchestrator. Handles movement, block/parry, dash, stamina, and
## spawning health orbs when damaged. Combat math lives in components.
class_name Player
extends CharacterBody2D


## Player states for available actions
enum PlayerState { IDLE, BLOCKING, DASHING }


## Movement vars
const SPEED: float = 450.0
const CROUCH_SPEED_MULTIPLIER: float = 0.4


@export var block_flat_reduction: int = 1
@export var block_arc_degrees: float = 120.0
@export var parry_window_seconds: float = 0.2
@export var health_orb_scene: PackedScene
@export var dash_speed: float = 800.0
@export var dash_duration: float = 0.15
@export var max_stamina: float = 100.0
@export var stamina_regen_per_second: float = 30.0
@export var block_press_cost: float = 10.0
@export var block_drain_per_second: float = 5.0
@export var dash_cost: float = 20.0
@export var melee_attack_scene: PackedScene
@export var attack_cost: float = 10.0
@export var attack_cooldown_time: float = 0.2

@export_group("jump")
@export var jump_height: float = 260.0
@export var jump_distance_to_apex: float = 180.0
@export var max_air_jumps: int = 1
@export var min_jump_height: float = 60.0
@export var jump_distance_to_land: float = 140.0
## Near the top of a jump, gravity is reduced for a brief hang.
@export var apex_hang_threshold: float = 80.0
@export var apex_gravity_multiplier: float = 0.5
# Cap the fall speed, we are not hollow knight pause menu speed run tech
@export var max_fall_speed: float = 1200.0
# geometry dash reference
@export var coyote_time: float = 0.1
# Remembers the jump press made just before landing.
@export var jump_buffer_time: float = 0.12
@export_group("")

@export_group("movement")
@export var ground_acceleration: float = 3500.0
@export var ground_friction: float = 4000.0
@export var air_acceleration: float = 2400.0
@export var air_friction: float = 1200.0
@export_group("")


## Emitted every frame stamina changes. Hook a stamina bar up to this.
signal stamina_changed(current_stamina: float, maximum_stamina: float)
signal player_died
signal attack_started(direction: Vector2)
signal successful_parry



@onready var health_component: HealthComponent = $HealthComponent
@onready var hurtbox_component: HurtboxComponent = $HurtboxComponent
@onready var parry_window_timer: Timer = $ParryWindowTimer
@onready var attack_cooldown_timer: Timer = $AttackCooldownTimer


var current_state: PlayerState = PlayerState.IDLE
var stamina: float = 0.0
var is_within_parry_window: bool = false
var _last_damage_direction: Vector2 = Vector2.ZERO
var _last_valid_facing: Vector2 = Vector2.RIGHT
var _dash_velocity: Vector2 = Vector2.ZERO
var _dash_time_remaining: float = 0.0
var _gravity: float = 0.0
var _fall_gravity: float = 0.0
var _jump_velocity: float = 0.0
var _air_jumps_remaining: int = 0
var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _cut_gravity: float = 0.0
var _is_jump_cut: bool = false


## Wires component signals and configures default player vals
func _ready() -> void:
	stamina = max_stamina
	_recalculate_jump_physics()
	health_component.damaged.connect(_on_health_component_damaged)
	health_component.died.connect(_on_health_component_died)
	parry_window_timer.one_shot = true
	parry_window_timer.wait_time = parry_window_seconds
	parry_window_timer.timeout.connect(_on_parry_window_timer_timeout)
	attack_cooldown_timer.one_shot = true
	attack_cooldown_timer.wait_time = attack_cooldown_time

## Routes input events. Block is press/release (not held)
## because the parry window starts on the initial press.
## Dash is a once per press thing.
func _unhandled_input(event: InputEvent) -> void:
	_handle_block_input(event)
	_handle_dash_input(event)
	_handle_debug_input(event)
	_handle_attack_input(event)

## per tick movement stuff. Dashing skips jump and horizontal movement
## so the dash velocity is preserved for its full duration.
func _physics_process(delta: float) -> void:
	_apply_gravity(delta * 0.5)
	_update_stamina(delta)
	if current_state == PlayerState.DASHING:
		_update_dash(delta)
	else:
		_handle_jump(delta)
		_handle_horizontal_movement(delta)
	move_and_slide()
	_apply_gravity(delta * 0.5)

# Movement
func _recalculate_jump_physics() -> void:
	var time_to_apex: float = jump_distance_to_apex / SPEED
	var time_to_land: float = jump_distance_to_land / SPEED
	_gravity = 2.0 * jump_height / (time_to_apex * time_to_apex)
	_fall_gravity = 2.0 * jump_height / (time_to_land * time_to_land)
	_jump_velocity = -2.0 * jump_height / time_to_apex
	_cut_gravity = (_jump_velocity * _jump_velocity) / (2.0 * maxf(min_jump_height, 1.0))
	_cut_gravity = maxf(_cut_gravity, _gravity)

## Adds downward velocity only while airborne.
func _apply_gravity(delta) -> void:
	if is_on_floor():
		return
	var gravity: float = _gravity
	if velocity.y > 0.0:
		gravity = _fall_gravity
	elif _is_jump_cut:
		gravity = _cut_gravity
	if not _is_jump_cut and absf(velocity.y) < apex_hang_threshold and Input.is_action_pressed("jump"):
		gravity *= apex_gravity_multiplier
	velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)
		
## Sets upward velocity on a fresh jump press.
func _handle_jump(delta: float) -> void:
	if is_on_floor():
		_coyote_timer = coyote_time
		_air_jumps_remaining = max_air_jumps
		_is_jump_cut = false
	else:
		_coyote_timer -= delta

	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = jump_buffer_time
	else:
		_jump_buffer_timer -= delta

	if _jump_buffer_timer > 0.0:
		if _coyote_timer > 0.0:
			_do_jump()
		elif Input.is_action_just_pressed("jump") and _air_jumps_remaining > 0:
			_air_jumps_remaining -= 1
			_do_jump()

	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		_is_jump_cut = true

func _do_jump() -> void:
	velocity.y = _jump_velocity
	_jump_buffer_timer = 0.0
	_coyote_timer = 0.0
	_is_jump_cut = not Input.is_action_pressed("jump")

## Sets horizontal velocity, slowed while crouching.
func _handle_horizontal_movement(delta: float) -> void:
	var direction: float = Input.get_axis("move_left", "move_right")
	var target_speed: float = direction * SPEED
	if Input.is_action_pressed("crouch") and is_on_floor():
		target_speed *= CROUCH_SPEED_MULTIPLIER
	var rate: float
	if is_on_floor():
		rate = ground_acceleration if direction != 0.0 else ground_friction
	else:
		rate = air_acceleration if direction != 0.0 else air_friction
	velocity.x = move_toward(velocity.x, target_speed, rate * delta)

# Block / parry

## Routes block input to start/end handlers. Press starts block
## (with parry window), release ends it.
func _handle_block_input(event: InputEvent) -> void:
	if event.is_action_pressed("block"):
		_try_start_block()
	elif event.is_action_released("block"):
		_try_end_block()

## Attempts to enter BLOCKING. Cancels a dash if one is in progress,
## but only after confirming we can afford the block press.
func _try_start_block() -> void:
	if current_state == PlayerState.BLOCKING:
		return
	if stamina < block_press_cost:
		return
	if current_state == PlayerState.DASHING:
		_end_dash()
	stamina = maxf(0.0, stamina - block_press_cost)
	stamina_changed.emit(stamina, max_stamina)
	current_state = PlayerState.BLOCKING
	is_within_parry_window = true
	parry_window_timer.start()

## Ends BLOCKING if we're currently in it
func _try_end_block() -> void:
	if current_state != PlayerState.BLOCKING:
		return
	current_state = PlayerState.IDLE
	is_within_parry_window = false

## Closes the parry window. Still blocking if the button is held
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
## Only blocks when in BLOCKING state.
func try_intercept_damage(damage_data: DamageData) -> bool:
	_last_damage_direction = damage_data.direction
	if current_state != PlayerState.BLOCKING:
		return false
	if not _is_hit_within_block_arc(damage_data):
		return false
	if is_within_parry_window:
		successful_parry.emit()
		return true
	damage_data.amount = maxi(0, damage_data.amount - block_flat_reduction)
	return damage_data.amount == 0

# Dash

## Routes dash input
func _handle_dash_input(event: InputEvent) -> void:
	if event.is_action_pressed("dash"):
		_try_start_dash()

## Attempts to enter DASHING. Cancels a block if one is in progress if entered.
func _try_start_dash() -> void:
	if current_state == PlayerState.DASHING:
		return
	if stamina < dash_cost:
		return
	var direction: Vector2 = _get_dash_direction()
	if direction == Vector2.ZERO:
		return
	if current_state == PlayerState.BLOCKING:
		_try_end_block()
	stamina = maxf(0.0, stamina - dash_cost)
	stamina_changed.emit(stamina, max_stamina)
	current_state = PlayerState.DASHING
	_dash_velocity = direction * dash_speed
	_dash_time_remaining = dash_duration

## Returns a unit horizontal direction for the dash. Prefers movement input,
## falls back to facing (mouse side), then to the last valid horizontal facing.
func _get_dash_direction() -> Vector2:
	var move_input: float = Input.get_axis("move_left", "move_right")
	if move_input != 0.0:
		return Vector2(signf(move_input), 0.0)
	var facing: Vector2 = _get_facing_direction()
	if facing.x > 0.1:
		return Vector2.RIGHT
	if facing.x < -0.1:
		return Vector2.LEFT
	if _last_valid_facing.x >= 0.0:
		return Vector2.RIGHT
	return Vector2.LEFT

## Advances the dash each physics frame.
func _update_dash(delta: float) -> void:
	_dash_time_remaining -= delta
	velocity.x = _dash_velocity.x
	if _dash_time_remaining <= 0.0:
		_end_dash()

## Ends DASHING and returns to IDLE.
func _end_dash() -> void:
	current_state = PlayerState.IDLE
	_dash_time_remaining = 0.0
	_dash_velocity = Vector2.ZERO


# Attack

## Routes attack input.
func _handle_attack_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack"):
		_try_start_attack()

## Attempts to spawn a melee attack. 
## Can't while blocking, on cooldown, or low stamina.
func _try_start_attack() -> void:
	if current_state == PlayerState.BLOCKING:
		return
	if attack_cooldown_timer.time_left > 0.0:
		return
	if stamina < attack_cost:
		return
	stamina = maxf(0.0, stamina - attack_cost)
	stamina_changed.emit(stamina, max_stamina)
	_spawn_melee_attack()
	attack_started.emit(_get_facing_direction())
	attack_cooldown_timer.start()


## Instances melee attack scene as sibling of player.
## Tracks this node so it moves with the player and mouse until freed
func _spawn_melee_attack() -> void:
	var attack: MeleeAttack = melee_attack_scene.instantiate()
	attack.follow_target = self
	get_parent().add_child.call_deferred(attack)


# Stamina

## Drains stamina while blocking (no regen during block) regenerates otherwise. 
## If stamina hits 0 while blocking, the block breaks
func _update_stamina(delta: float) -> void:
	if current_state == PlayerState.BLOCKING:
		stamina = maxf(0.0, stamina - block_drain_per_second * delta)
		stamina_changed.emit(stamina, max_stamina)
		if stamina <= 0.0:
			_try_end_block()
	else:
		stamina = minf(max_stamina, stamina + stamina_regen_per_second * delta)
		stamina_changed.emit(stamina, max_stamina)

# Health / orbs

## Spawns one orb per point of health actually lost.
func _on_health_component_damaged(actual_amount: int, current_health: int, _maximum_health: int) -> void:
	if current_health <= 0:
		return
	_spawn_health_orbs(actual_amount, _last_damage_direction)

## Instances and pops off an orb of slime (health) per health lost when damaged
func _spawn_health_orbs(orb_count: int, attack_direction: Vector2) -> void:
	for i in range(orb_count):
		var orb: HealthOrb = health_orb_scene.instantiate()
		orb.heal_amount = 1
		orb.position = position + Vector2(0, -12)

		var pop_direction: Vector2
		if attack_direction != Vector2.ZERO:
			var spread_radians: float = deg_to_rad(randf_range(-10.0, 10.0))
			pop_direction = attack_direction.normalized().rotated(spread_radians)
		else:
			pop_direction = Vector2.from_angle(randf_range(-PI, PI))

		var pop_velocity: Vector2 = pop_direction * 180.0
		pop_velocity.y -= 320.0
		pop_velocity += Vector2(randf_range(-40.0, 40.0), randf_range(-60.0, 0.0))
		orb.initial_velocity = pop_velocity

		get_parent().add_child.call_deferred(orb)

## play on death thing, LATER WE'LL HAVE A DEATH SCREEN OR SOMETHING
func _on_health_component_died() -> void:
	print("Player died")
	player_died.emit()

# Debug

## DEBUG: Press K to take 1-3 random damage.
func _handle_debug_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_K:
		health_component.take_damage(randi_range(1, 3))
