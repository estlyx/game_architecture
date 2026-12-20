extends RefCounted

var positions: Dictionary = {}
var velocities: Dictionary = {}
var deadlines: Dictionary = {}
var nominals: Dictionary = {}
# Присутствие ID означает, что монетку пока нельзя подобрать.
var pickup_locks: Dictionary = {}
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

func _pickup(_contacts: Array[int], _rule: ScoringRule) -> int:
    # TODO: обработайте очередь контактов согласно index.html в корне архива.
    # Заглушка намеренно не начисляет очки.
    return 0

func _remove(entity: int) -> void:
    positions.erase(entity)
    velocities.erase(entity)
    deadlines.erase(entity)
    nominals.erase(entity)
    pickup_locks.erase(entity)
