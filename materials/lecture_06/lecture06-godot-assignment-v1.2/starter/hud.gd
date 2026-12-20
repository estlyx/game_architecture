class_name GameHUD
extends CanvasLayer
var score_label: Label
func _ready() -> void:
    score_label = Label.new()
    score_label.position = Vector2(24, 16)
    score_label.add_theme_font_size_override("font_size", 30)
    score_label.add_theme_color_override("font_color", Color("173b63"))
    add_child(score_label)
func show_score(value: int) -> void:
    score_label.text = "Очки: " + str(value)
