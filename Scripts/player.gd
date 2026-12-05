extends CharacterBody2D


@onready var stamina_bar: ProgressBar = $"../CanvasLayer/Stamina"
@onready var health_bar: ProgressBar = $"../CanvasLayer/Health"
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var max_health: float = 100.0
var health: float = 100
var health_regen = 10

var stamina: float = 100.0
var stamina_drain: float = 20
var stamina_regen: float = 5
var floor_friction: float = 50.0
var air_drag: float = 5.0 # when not input_vector

var sprint_speed: float = 275.0
var walk_speed: float = 175.0
var SPEED: float = 150.0
const JUMP: float = 285.0
var fall_velocity: float = 0.0

var is_sprinting: bool = false
var is_attacking: bool = false
var has_died: bool = false
var is_hurt: bool = false

func _physics_process(delta: float) -> void:
	if has_died:
		return
	
	var was_on_floor = is_on_floor()

	var input_vector = Input.get_axis("left", "right")

	#Sprinting

	if Input.is_action_just_pressed("sprint") and stamina > 50 and is_on_floor():
			is_sprinting = true
			
	if Input.is_action_just_released("sprint") or stamina <= 0:
			is_sprinting = false
	
	if is_sprinting:
		SPEED = move_toward(SPEED,sprint_speed,5)
		if input_vector:
			stamina -= stamina_drain * delta

	else:
		SPEED = walk_speed
		stamina += stamina_regen * delta

	#Basic mechanics

	if input_vector:
		velocity.x = input_vector * SPEED
	
		if input_vector > 0:
			anim.flip_h = false
			anim.offset.x = 0
		elif input_vector < 0:
			anim.flip_h = true
			anim.offset.x = -10
			
			
	else:
		if is_on_floor():
			velocity.x = move_toward(velocity.x, 0, floor_friction)

		else:
			velocity.x = move_toward(velocity.x, 0, air_drag)


	#Jump

	if is_on_floor() and Input.is_action_just_pressed("jump"):
		velocity.y = - JUMP
	
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	# Progress bars
	stamina = clampf(stamina, 0.0, 100.0)
	stamina_bar.value = stamina
	var stamina_progress = stamina / 100.0
	var stamina_fill = stamina_bar.get_theme_stylebox("fill")
	stamina_fill.bg_color = Color.RED.lerp(Color.GREEN, stamina_progress)

	health = clampf(health, 0.0, max_health)
	health_bar.value = health
	var health_progress = health / max_health
	var health_fill = health_bar.get_theme_stylebox("fill")
	health_fill.bg_color = Color.RED.lerp(Color.GREEN, health_progress)

	# Animation handling:

	if Input.is_action_just_pressed("attack") and not is_attacking and not is_hurt:
		attack_once(input_vector)
		

	if not is_attacking and not is_hurt:
		if not is_on_floor():
			anim.play("jump")
		elif input_vector:
			if is_sprinting:
				anim.play("run")
			else:
				anim.play("walk")
		else:
			anim.play("idle")

	if not is_on_floor():
		fall_velocity = maxf(fall_velocity, velocity.y)
		
	move_and_slide()

	if not was_on_floor and is_on_floor():
		if fall_velocity > 500.0:
			var damage = (fall_velocity - 500.0) * 0.4
			take_damage(damage)
		fall_velocity = 0.0

func attack_once(input_vector):
	is_attacking = true

	if not is_on_floor():
		if velocity.y > 0:
			anim.play("jump_attack")
		else:
			anim.play("fall_attack")
	elif input_vector == 0:
		var variation: int = randi_range(1, 2)
		anim.play("idle_attack" + str(variation))
	elif is_sprinting:
		var variation: int = randi_range(1, 2)
		anim.play("run_attack" + str(variation))
	else:
		var variation: int = randi_range(1, 2)
		anim.play("walk_attack" + str(variation))

func take_damage(amount: float):
	if has_died:
		return
	health -= amount
	health = clampf(health, 0.0, max_health)

	if health <= 0:
		health_bar.value = 0
		die()
		return
	is_hurt = true
	anim.play("damage")

	var regen_time: float = 3

	while health < max_health and not has_died:
		await get_tree().create_timer(regen_time).timeout
		if is_hurt:
			continue
		health = minf(health + health_regen, max_health)
		regen_time += 0.5

func die():
	if has_died:
		return
	has_died = true
	anim.play("die")

func _on_animated_sprite_2d_animation_finished() -> void:
	if "attack" in anim.animation:
		is_attacking = false
	if anim.animation == "die":
		anim.hide()
		await get_tree().create_timer(1.0).timeout
		get_tree().reload_current_scene()
	if anim.animation == "damage":
		is_hurt = false
		

func _ready() -> void:
	anim.show()
