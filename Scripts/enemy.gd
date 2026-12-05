extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var area: Area2D = $Area2D
@onready var health_bar: ProgressBar = $ProgressBar

const ENEMY_TINT := Color(1.0, 0.55, 0.55)
const HIT_FRAME: int = 4

var player: Node2D = null

var speed: float = 120.0
var attack_damage: float = 15.0
var attack_range: float = 20.0
var is_attacking: bool = false
var attack_hit_done: bool = false

var max_health: float = 50.0
var health: float = 50.0
var health_regen: float = 5.0
var regen_delay: float = 3.0
var time_since_hit: float = 0.0
var has_died: bool = false
var is_hurt: bool = false

var attack_cooldown: float = 1.0
var cooldown_timer: float = 0.0

var fill_style: StyleBoxFlat


func _ready() -> void:
	add_to_group("enemy")
	anim.modulate = ENEMY_TINT

	area.body_entered.connect(_on_area_2d_body_entered)
	area.body_exited.connect(_on_area_2d_body_exited)
	anim.animation_finished.connect(_on_animated_sprite_2d_animation_finished)
	anim.frame_changed.connect(_on_frame_changed)

	var style := health_bar.get_theme_stylebox("fill").duplicate() as StyleBoxFlat
	fill_style = style if style != null else StyleBoxFlat.new()
	health_bar.add_theme_stylebox_override("fill", fill_style)
	health_bar.max_value = max_health
	_update_health_bar()


func _physics_process(delta: float) -> void:
	if has_died:
		return
	cooldown_timer = maxf(cooldown_timer - delta, 0.0)

	if not is_on_floor():
		velocity += get_gravity() * delta

	_handle_regen(delta)

	if is_hurt:
		velocity.x = 0
	elif player and not player.has_died:
		_chase_and_attack()
	else:
		velocity.x = 0
		if not is_attacking:
			anim.play("idle")

	move_and_slide()


func _chase_and_attack() -> void:
	var dx: float = player.global_position.x - global_position.x
	var direction: float = signf(dx)

	if direction != 0:
		anim.flip_h = direction < 0
		anim.offset.x = -10 if direction < 0 else 0

	if absf(dx) > attack_range:
		velocity.x = direction * speed
		if not is_attacking:
			anim.play("run")
	else:
		velocity.x = 0
		if not is_attacking:
			if cooldown_timer <= 0.0:
				is_attacking = true
				attack_hit_done = false
				cooldown_timer = attack_cooldown
				anim.play("idle_attack" + str(randi_range(1, 2)))
			else:
				anim.play("idle")

func _on_frame_changed() -> void:
	if not is_attacking or attack_hit_done or has_died or is_hurt:
		return
	if not "attack" in anim.animation:
		return
	var last_frame: int = anim.sprite_frames.get_frame_count(anim.animation) - 1
	if anim.frame != mini(HIT_FRAME, last_frame):
		return

	attack_hit_done = true
	if player and not player.has_died:
		var dx := absf(player.global_position.x - global_position.x)
		var dy := absf(player.global_position.y - global_position.y)
		if dx <= attack_range + 15.0 and dy < 40.0:
			player.take_damage(attack_damage)


func _handle_regen(delta: float) -> void:
	if is_hurt or health >= max_health:
		return
	time_since_hit += delta
	if time_since_hit >= regen_delay:
		health = minf(health + health_regen * delta, max_health)
		_update_health_bar()


func _update_health_bar() -> void:
	health_bar.value = health
	fill_style.bg_color = Color(0.55, 0.1, 0.35).lerp(Color(1.0, 0.45, 0.75), health / max_health)


func damage(amount: float) -> void:
	if has_died:
		return
	health = clampf(health - amount, 0.0, max_health)
	time_since_hit = 0.0
	_update_health_bar()

	if health <= 0.0:
		die()
		return

	is_hurt = true
	is_attacking = false
	anim.play("damage")

	anim.modulate = Color(2.0, 2.0, 2.0)
	create_tween().tween_property(anim, "modulate", ENEMY_TINT, 0.15)


func die() -> void:
	if has_died:
		return
	has_died = true
	velocity = Vector2.ZERO
	area.set_deferred("monitoring", false)
	set_deferred("collision_layer", 0)
	anim.play("die")


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player = body


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == player:
		player = null


func _on_animated_sprite_2d_animation_finished() -> void:
	match anim.animation:
		"damage":
			is_hurt = false
		"die":
			queue_free()
		"idle_attack1", "idle_attack2":
			if not has_died:
				is_attacking = false
