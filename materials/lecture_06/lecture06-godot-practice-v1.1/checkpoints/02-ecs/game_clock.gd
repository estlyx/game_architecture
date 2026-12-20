class_name GameClock
extends RefCounted
var now: float = 0.0
func advance(delta: float) -> void:
    now += delta
