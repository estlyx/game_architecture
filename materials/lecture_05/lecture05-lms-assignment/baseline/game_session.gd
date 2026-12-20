class_name GameSession
extends RefCounted
signal score_changed(value: int)
var score: int = 0
func add_score(points: int) -> void:
    score += points
    score_changed.emit(score)
