extends CharacterBody2D

@onready var anim :AnimatedSprite2D = $AnimatedSprite2D
@onready var area :Area2D = $Area2D

var player : Node2D = null

var speed : float = 120.0
var attack_damage : float = 15.0
var attack_range: float = 20.0
var can_attack: bool = false

func _ready():
    area.body_entered.connect(_on_area_2d_body_entered)
    area.body_exited.connect(_on_area_2d_body_exited)


func _physics_process(delta: float) -> void:

    if not is_on_floor():
        velocity += get_gravity() * delta

    if player:
        var distance = absf(player.global_position.x - global_position.x)

        if distance > attack_range:
            var direction = signf(player.global_position.x - global_position.x)

            velocity.x = direction * speed
            anim.flip_h = direction < 0
            anim.play("run")
        else:
            velocity.x = 0
            anim.play("idle")
    else:
        velocity.x = 0
        anim.play("idle")

    move_and_slide()

func _on_area_2d_body_entered(body: Node2D) -> void:
    if body.is_in_group("player"):
        player = body

func _on_area_2d_body_exited(body: Node2D) -> void:
    if body == player:
        player = null