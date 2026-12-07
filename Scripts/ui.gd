extends Control

@onready var start : Button = $VBoxContainer/Start
@onready var stats: CanvasLayer = $"../../CanvasLayer"

func _ready() -> void:
	get_tree().paused = true
	stats.hide()
	start.pressed.connect(_on_start_pressed)

func _on_start_pressed() -> void:
	get_tree().paused = false
	stats.show()
	hide()
