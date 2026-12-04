extends CharacterBody2D

@onready var stamina_bar: ProgressBar = $"../CanvasLayer/ProgressBar"
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var stamina: float = 100.0
var stamina_drain: float = 20
var stamina_regen: float = 5
var floor_friction : float = 50.0
var air_drag : float = 5.0 #when not input_vector

var sprint_speed : float = 275.0
var walk_speed : float = 175.0
var SPEED: float = 150.0
const JUMP: float = 275.0

var is_sprinting: bool = false
var is_attacking : bool = false

func _physics_process(delta: float) -> void:
	var input_vector = Input.get_axis("left", "right")

	#Sprinting

	if Input.is_action_just_pressed("sprint") and stamina > 50 and is_on_floor():
			is_sprinting = true
			
	if Input.is_action_just_released("sprint") or stamina <= 0:
			is_sprinting = false
	
	if is_sprinting:
		SPEED = sprint_speed
		if input_vector:
			stamina -= stamina_drain * delta

	else:
		SPEED = walk_speed
		stamina += stamina_regen * delta

	#Basic mechanics

	if input_vector:
		if not is_on_floor():
			SPEED = SPEED * 0.85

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

		stamina += stamina_regen * delta

	#Jump

	if is_on_floor() and Input.is_action_just_pressed("jump"):
		velocity.y = - JUMP
	
	if not is_on_floor():
		velocity += get_gravity() * delta
		
		
	stamina = clampf(stamina, 0.0, 100.0)
	stamina_bar.value = stamina
	var progress = stamina / 100
	var fill = stamina_bar.get_theme_stylebox("fill")
	fill.bg_color = Color.RED.lerp(Color.GREEN, progress)

	# Animation handling:

	if Input.is_action_just_pressed("attack"):
		is_attacking = true
		attack_once()
		

	if not is_attacking:
		if not is_on_floor():
			anim.play("jump")
		elif input_vector:
			if is_sprinting:
				anim.play("run")
			else:
				anim.play("walk")
		else:
			anim.play("idle")

	move_and_slide()
		
func attack_once():
	var attack_variation : int = randi_range(0,1)
	if attack_variation == 0:
		anim.play("idle_attack1")
	else:
		anim.play("idle_attack2")


func _ready() -> void:
	pass


func _on_animated_sprite_2d_animation_finished() -> void:
	if anim.animation == "idle_attack1" or anim.animation == "idle_attack2":
		is_attacking = false
