extends CharacterBody2D

@onready var stamina_bar: ProgressBar = $"../CanvasLayer/Stamina"
@onready var health_bar: ProgressBar = $"../CanvasLayer/Health"
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_hitbox: Area2D = $AttackHitbox

var attack_stamina_cost: float = 15.0

var max_health: float = 100.0
var health: float = 100.0
var health_regen: float = 5.0
var regen_delay: float = 2.5
var time_since_hit: float = 0.0
var invuln_time: float = 0.6
var invuln_timer: float = 0.0

var max_stamina: float = 100.0
var stamina: float = 100.0
var stamina_drain: float = 20.0
var stamina_regen: float = 5.0

var floor_friction: float = 50.0
var air_drag: float = 5.0
var sprint_speed: float = 275.0
var walk_speed: float = 175.0
var SPEED: float 
var JUMP: float 
var high_jump : float = 350.0
var low_jump : float = 285.0
var fall_velocity: float = 0.0

var attack_damage: float = 15.0
const HIT_FRAME: int = 4
var attack_hit_done: bool = false
var facing: int = 1

var is_sprinting: bool = false
var is_attacking: bool = false
var has_died: bool = false
var is_hurt: bool = false

var health_fill: StyleBoxFlat
var stamina_fill: StyleBoxFlat


func _ready() -> void:
    anim.show()
    add_to_group("player")

    health_fill = _make_own_fill(health_bar, max_health)
    stamina_fill = _make_own_fill(stamina_bar, max_stamina)
    _update_bars()

    if not anim.animation_finished.is_connected(_on_animated_sprite_2d_animation_finished):
        anim.animation_finished.connect(_on_animated_sprite_2d_animation_finished)
    anim.frame_changed.connect(_on_frame_changed)


func _make_own_fill(bar: ProgressBar, max_v: float) -> StyleBoxFlat:
    var style := bar.get_theme_stylebox("fill").duplicate() as StyleBoxFlat
    if style == null:
        style = StyleBoxFlat.new()
    bar.add_theme_stylebox_override("fill", style)
    bar.max_value = max_v
    return style


func _physics_process(delta: float) -> void:
    if has_died:
        velocity.x = 0
        if not is_on_floor():
            velocity += get_gravity() * delta
        move_and_slide()
        return

    var was_on_floor := is_on_floor()
    var input_vector := Input.get_axis("left", "right")

    invuln_timer = maxf(invuln_timer - delta, 0.0)

    if Input.is_action_just_pressed("sprint") and stamina > 50 and is_on_floor():
        is_sprinting = true
    if Input.is_action_just_released("sprint") or stamina <= 0:
        is_sprinting = false

    if is_sprinting:
        SPEED = move_toward(SPEED, sprint_speed, 5)
        JUMP = high_jump
        if input_vector:
            stamina -= stamina_drain * delta
    else:
        JUMP = low_jump
        SPEED = walk_speed
        stamina += stamina_regen * delta

    if input_vector:
        velocity.x = input_vector * SPEED
        _set_facing(1 if input_vector > 0 else -1)
    elif is_on_floor():
        velocity.x = move_toward(velocity.x, 0, floor_friction)
    else:
        velocity.x = move_toward(velocity.x, 0, air_drag)

    if is_on_floor() and Input.is_action_just_pressed("jump"):
        velocity.y = - JUMP
    if not is_on_floor():
        velocity += get_gravity() * delta

    if Input.is_action_just_pressed("attack") and not is_attacking and not is_hurt and stamina >= attack_stamina_cost:
        stamina -= attack_stamina_cost
        attack_once(input_vector)

    if not is_attacking and not is_hurt:
        if not is_on_floor():
            anim.play("jump")
        elif input_vector:
            anim.play("run" if is_sprinting else "walk")
        else:
            anim.play("idle")

    if not is_on_floor():
        fall_velocity = maxf(fall_velocity, velocity.y)

    move_and_slide()

    if not was_on_floor and is_on_floor():
        if fall_velocity > 500.0:
            take_damage((fall_velocity - 500.0) * 0.4)
        fall_velocity = 0.0

    _handle_regen(delta)
    _update_bars()


func _set_facing(dir: int) -> void:
    facing = dir
    anim.flip_h = dir < 0
    anim.offset.x = -10 if dir < 0 else 0
    attack_hitbox.position.x = absf(attack_hitbox.position.x) * dir


func _handle_regen(delta: float) -> void:
    if is_hurt or health >= max_health:
        return
    time_since_hit += delta
    if time_since_hit >= regen_delay:
        health = minf(health + health_regen * delta, max_health)


func _update_bars() -> void:
    stamina = clampf(stamina, 0.0, max_stamina)
    health = clampf(health, 0.0, max_health)
    stamina_bar.value = stamina
    health_bar.value = health
    stamina_fill.bg_color = Color.RED.lerp(Color.GREEN, stamina / max_stamina)
    health_fill.bg_color = Color.RED.lerp(Color.GREEN, health / max_health)


func attack_once(input_vector: float) -> void:
    is_attacking = true
    attack_hit_done = false

    if not is_on_floor():
        if velocity.y < 0:
            anim.play("jump_attack")
        else:
            anim.play("fall_attack")
    elif input_vector == 0:
        anim.play("idle_attack" + str(randi_range(1, 2)))
    elif is_sprinting:
        anim.play("run_attack" + str(randi_range(1, 2)))
    else:
        anim.play("walk_attack" + str(randi_range(1, 2)))

func _on_frame_changed() -> void:
    if not is_attacking or attack_hit_done or has_died:
        return
    if not "attack" in anim.animation:
        return
    var last_frame: int = anim.sprite_frames.get_frame_count(anim.animation) - 1
    if anim.frame != mini(HIT_FRAME, last_frame):
        return

    attack_hit_done = true
    for body in attack_hitbox.get_overlapping_bodies():
        if body.is_in_group("enemy") and body.has_method("damage"):
            body.damage(attack_damage)


func take_damage(amount: float) -> void:
    if has_died or invuln_timer > 0.0:
        return

    health = clampf(health - amount, 0.0, max_health)
    time_since_hit = 0.0
    invuln_timer = invuln_time
    _update_bars()

    if health <= 0.0:
        die()
        return

    is_hurt = true
    is_attacking = false
    anim.play("damage")


func die() -> void:
    if has_died:
        return
    has_died = true
    is_attacking = false
    is_hurt = false
    health_bar.value = 0
    anim.play("die")


func _on_animated_sprite_2d_animation_finished() -> void:
    match anim.animation:
        "damage":
            is_hurt = false
        "die":
            anim.hide()
            await get_tree().create_timer(1.0).timeout
            get_tree().reload_current_scene()
        _:
            if "attack" in anim.animation:
                is_attacking = false