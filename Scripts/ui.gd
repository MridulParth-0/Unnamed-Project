extends Control

@onready var main_buttons : VBoxContainer = $VBoxContainer
@onready var stats: CanvasLayer = $"../../CanvasLayer"
@onready var tiles: TileMapLayer = $"../../Tiles"
@onready var options: Panel = $Options
@onready var options_back: Button = $options_back


func _ready() -> void:
	get_tree().paused = true
	stats.hide()
	tiles.hide()
	main_buttons.show()
	options.hide()
	options_back.hide()
	

func _on_start_pressed() -> void:
	get_tree().paused = false
	stats.show()
	tiles.show()
	hide()

	
func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_options_pressed() -> void:
	main_buttons.hide()
	options.show()
	options_back.show()


func _on_options_back_pressed() -> void:
	options.hide()
	main_buttons.show()
	options_back.hide()
