extends CharacterBody2D

@onready var stamina_bar: ProgressBar = $"../CanvasLayer/ProgressBar"
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var stamina: float = 100.0
var stamina_drain: float = 20
var stamina_regen: float = 5
var SPEED: float = 200.0
const JUMP: float = 275.0

var is_sprinting: bool = false

func _physics_process(delta: float) -> void:
	var input_vector = Input.get_axis("left", "right")

	if Input.is_action_just_pressed("sprint") and stamina > 50 and is_on_floor():
			is_sprinting = true
			
	if Input.is_action_just_released("sprint") or stamina <= 0:
			is_sprinting = false
	
	if is_sprinting:
		SPEED = 300.0
		if input_vector:
			stamina -= stamina_drain * delta

		if is_on_floor():
			anim.play("run")

	else:
		SPEED = 200.0
		stamina += stamina_regen * delta
		if is_on_floor():
			anim.play("walk")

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
			velocity.x = move_toward(velocity.x, 0, SPEED)
			anim.play("idle")

		else:
			velocity.x = move_toward(velocity.x, 0, 5.0)
		stamina += stamina_regen * delta

	if is_on_floor() and Input.is_action_just_pressed("jump"):
		velocity.y = - JUMP
		anim.play("jump")
	
	if not is_on_floor():
		velocity += get_gravity() * delta
		
		
	stamina = clampf(stamina, 0.0, 100.0)
	stamina_bar.value = stamina
	var progress = stamina / 100
	var fill = stamina_bar.get_theme_stylebox("fill")
	fill.bg_color = Color.RED.lerp(Color.GREEN, progress)

	move_and_slide()
		

func _ready() -> void:
	pass
