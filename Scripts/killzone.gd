extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		while body.health >= 0:
			await get_tree().create_timer(0.5).timeout
			body.take_damage(30.0)
	
