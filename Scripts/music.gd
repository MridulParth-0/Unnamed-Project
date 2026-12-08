extends HSlider

@export var Audio_bus : String 

func _on_value_changed(value: float) -> void:
	var db : float = linear_to_db(value)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(Audio_bus),db)
