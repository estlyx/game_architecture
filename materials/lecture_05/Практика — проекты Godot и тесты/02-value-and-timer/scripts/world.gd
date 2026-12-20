extends Node2D
var score: int = 0
@onready var score_label: Label = $HUD/Score

func _ready() -> void:
    for coin in get_tree().get_nodes_in_group("coins"):
        if is_ancestor_of(coin):
            coin.collected.connect(_on_coin_collected)
            coin.configure_clock($GameClock)

func _on_coin_collected(value: int) -> void:
    score += value
    score_label.text = "Очки: %d" % score
