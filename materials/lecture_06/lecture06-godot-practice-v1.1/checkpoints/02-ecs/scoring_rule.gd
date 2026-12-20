class_name ScoringRule
extends RefCounted
var multiplier: int = 1
func reward(nominal: int) -> int:
    return nominal * multiplier
