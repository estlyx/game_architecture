extends Node2D

const Field = preload("res://grass_field.gd")
const ORIGIN := Vector2(48, 76)
const SPEED := 210.0
const BEND_RADIUS := 55.0
const REACH := 108.0
const HALF_ANGLE := PI / 3.0
const START := Vector2(150, 258)

var field := Field.new()
var player := START
var facing := Vector2.RIGHT
var attack_origin := Vector2.ZERO
var attack_direction := Vector2.RIGHT
var attack_left := 0.0
var result := Vector2i.ZERO
var status: Label

func _ready() -> void:
    status = Label.new()
    status.position = Vector2(48, 21)
    status.add_theme_font_size_override("font_size", 19)
    status.add_theme_color_override("font_color", Color("#e6f4df"))
    add_child(status)
    _refresh()

func _physics_process(delta: float) -> void:
    var movement := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    if movement != Vector2.ZERO:
        facing = movement.normalized()
        var bounds := Vector2(Field.SIZE) * Field.CELL
        player = (player + movement * SPEED * delta).clamp(Vector2.ONE * 12.0,
            bounds - Vector2.ONE * 12.0)
    if Input.is_action_just_pressed("ui_accept"):
        attack_origin = player
        attack_direction = facing
        attack_left = 0.25
        result = field.apply_sweep(attack_origin, attack_direction, REACH, HALF_ANGLE)
    else:
        attack_left = maxf(0.0, attack_left - delta)
    _refresh()

func _unhandled_key_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
        field = Field.new()
        player = START
        facing = Vector2.RIGHT
        attack_left = 0.0
        result = Vector2i.ZERO
        _refresh()

func _refresh() -> void:
    status.text = "Стрелки · идти    Пробел · взмах    R · сброс\nЯчейки среза: %d    Изменённые чанки: %d    Последний взмах: %d из %d кандидатов" % [
        field.cut_count, field.changed_chunks(), result.y, result.x
    ]
    queue_redraw()

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, Vector2(960, 640)), Color("#142b23"))
    draw_rect(Rect2(ORIGIN, Vector2(Field.SIZE) * Field.CELL), Color("#254c37"))
    for row in range(Field.SIZE.y):
        for col in range(Field.SIZE.x):
            var cell := Vector2i(col, row)
            var base: Vector2 = field.center(cell)
            var at := ORIGIN + base
            var height: int = field.height_at(cell)
            var bend: float = field.bend_at(cell, player, BEND_RADIUS)
            var away := (base - player).normalized()
            var tip := at + Vector2(-1, -float(height) * 0.12) + away * bend * 12.0
            var color := Color("#a6c76d") if height == Field.FULL_HEIGHT else Color("#e6ae62")
            draw_line(at, tip, color, 3.0, true)
            draw_line(at + Vector2(4, 1), tip + Vector2(6, 3), color.darkened(0.22), 2.0, true)
    var world_size := Vector2(Field.SIZE) * Field.CELL
    for col in range(Field.CHUNK, Field.SIZE.x, Field.CHUNK):
        var x := float(col * Field.CELL)
        draw_line(ORIGIN + Vector2(x, 0), ORIGIN + Vector2(x, world_size.y), Color("#608477"), 1.0)
    for row in range(Field.CHUNK, Field.SIZE.y, Field.CHUNK):
        var y := float(row * Field.CELL)
        draw_line(ORIGIN + Vector2(0, y), ORIGIN + Vector2(world_size.x, y), Color("#608477"), 1.0)
    if attack_left > 0.0:
        var angle := attack_direction.angle()
        draw_arc(ORIGIN + attack_origin, REACH, angle - HALF_ANGLE,
            angle + HALF_ANGLE, 32, Color("#ffd681"), 3.0, true)
    draw_circle(ORIGIN + player, 11.0, Color("#f0f3e7"))
    draw_line(ORIGIN + player, ORIGIN + player + facing * 19.0, Color("#86d7ee"), 3.0, true)
