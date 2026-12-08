extends Control

@onready var start : Button = $VBoxContainer/Start
@onready var stats: CanvasLayer = $"../../CanvasLayer"
@onready var tiles: TileMapLayer = $"../../Tiles"
@onready var quit: Button = $VBoxContainer/Quit
@onready var options: Panel = $Options

func _ready() -> void:
	get_tree().paused = true
	stats.hide()
	tiles.hide()
	start.visible = true
	quit.visible = true
	options.visible = false
	

func _on_start_pressed() -> void:
	get_tree().paused = false
	stats.show()
	tiles.show()
	hide()
	
func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_options_toggled(toggled_on: bool) -> void:
	start.visible = not toggled_on
	quit.visible = not toggled_on
	options.visible = toggled_on
