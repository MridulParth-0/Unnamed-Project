extends VBoxContainer

var original_sizes : Dictionary= {}

func _ready() -> void:
    for button in get_children():
        if button is Button:
            original_sizes[button] = button.get_theme_font_size("font_size")
            button.mouse_entered.connect(_on_hover.bind(button))
            button.mouse_exited.connect(_on_exit.bind(button))


func _on_hover(button : Button) -> void:   
    button.add_theme_font_size_override("font_size",80)
    
func _on_exit(button : Button) -> void:
    button.add_theme_font_size_override("font_size",original_sizes[button])

