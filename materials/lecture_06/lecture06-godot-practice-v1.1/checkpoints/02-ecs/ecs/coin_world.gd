extends RefCounted

var positions: Dictionary = {}
var velocities: Dictionary = {}
var deadlines: Dictionary = {}
var nominals: Dictionary = {}
var _next_id := 1

func spawn(position: Vector2, nominal: int) -> int:
    var entity := _next_id
    _next_id += 1
    positions[entity] = position
    nominals[entity] = nominal
    return entity

func step(now: float, delta: float, contacts: Array[int], rule: ScoringRule) -> int:
    # Velocity is registered only for entities that already own Position.
    # Structural removal clears both stores, preserving the movement query.
    for entity in velocities:
        positions[entity] += velocities[entity] * delta
    for entity in deadlines.keys():
        if now >= deadlines[entity]:
            _remove(entity)
    return _pickup(contacts, rule)

func _pickup(contacts: Array[int], rule: ScoringRule) -> int:
    var points := 0
    for entity in contacts:
        if not positions.has(entity):
            continue
        points += rule.reward(nominals[entity])
        _remove(entity)
    return points

func _remove(entity: int) -> void:
    positions.erase(entity)
    velocities.erase(entity)
    deadlines.erase(entity)
    nominals.erase(entity)
