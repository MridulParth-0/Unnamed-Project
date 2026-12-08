extends AnimatableBody2D

@onready var area : Area2D = $Optional_hide
@onready var collision: CollisionShape2D = $CollisionShape2D

var timer : float = 1.0
var dissapear : bool = false

func _ready() -> void:
	area.body_entered.connect(_body_entered)
	area.body_exited.connect(_body_exited)

func _physics_process(delta: float) -> void:
	if dissapear == true:
		timer -= delta*1.5
		modulate.a = clampf(timer / 1.0,0.0,1.0)

		if timer <= 0:
			dissapear = false
			collision.set_deferred("disabled",true)

			await get_tree().create_timer(3.0).timeout

			collision.set_deferred("disabled",false)
			modulate.a = 1
			timer = 2.0

func _body_entered(body : Node2D) -> void:
	if body.is_in_group("player"):
		dissapear = true

func _body_exited(_body : Node2D) -> void:
	pass
