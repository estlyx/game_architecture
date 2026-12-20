extends SceneTree

const Field = preload("res://grass_field.gd")
var failures := 0

func _initialize() -> void:
    var field := Field.new()
    var cell := Vector2i(8, 8)
    var origin: Vector2 = field.center(Vector2i(7, 8))
    _check(field.bend_at(cell, field.center(cell), 50.0) == 1.0, "bend near player")
    _check(field.bend_at(cell, Vector2.ZERO, 50.0) == 0.0, "bend disappears")
    _check(field.changed_chunks() == 0 and field.height_at(cell) == Field.FULL_HEIGHT,
        "walking never writes height")
    var first: Vector2i = field.apply_sweep(origin, Vector2.RIGHT, 30.0, PI / 4.0)
    _check(first.x < Field.SIZE.x * Field.SIZE.y and first.y == 1, "local sector visits and cuts")
    _check(field.height_at(cell) == Field.CUT_HEIGHT and field.changed_chunks() == 1,
        "cross-chunk cut persists")
    _check(field.height_at(Vector2i(6, 8)) == Field.FULL_HEIGHT, "grass behind stays tall")
    var repeated: Vector2i = field.apply_sweep(origin, Vector2.RIGHT, 30.0, PI / 4.0)
    _check(repeated.y == 0 and field.cut_count == 1, "repeat is idempotent")
    _check(field.bend_at(cell, Vector2.ZERO, 50.0) == 0.0
        and field.height_at(cell) == Field.CUT_HEIGHT, "cut survives moving away")
    quit(1 if failures else 0)

func _check(condition: bool, label: String) -> void:
    print(("PASS " if condition else "FAIL ") + label)
    if not condition:
        failures += 1
