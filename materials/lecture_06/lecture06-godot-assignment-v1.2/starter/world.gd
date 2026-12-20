extends Node2D
const COIN = preload("res://coin.tscn")
const PLAYER = preload("res://player.tscn")
const CoinWorld = preload("res://ecs/coin_world.gd")
var clock := GameClock.new()
var session := GameSession.new()
var rule := ScoringRule.new()
var coin_world := CoinWorld.new()
var views: Dictionary = {}
var contacts: Array[int] = []

func _enter_tree() -> void:
    process_mode = Node.PROCESS_MODE_PAUSABLE
    var pause_input := Node.new()
    pause_input.set_script(preload("res://pause_input.gd"))
    pause_input.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(pause_input)

func _ready() -> void:
    var hud := GameHUD.new()
    add_child(hud)
    session.score_changed.connect(hud.show_score)
    hud.show_score(session.score)
    add_platform(Vector2(480, 515), Vector2(960, 50))
    add_platform(Vector2(330, 420), Vector2(180, 20))
    add_platform(Vector2(550, 350), Vector2(180, 20))
    add_platform(Vector2(770, 280), Vector2(180, 20))
    var player := PLAYER.instantiate() as Player
    player.position = Vector2(70, 450)
    add_child(player)
    var positions := [Vector2(170, 465), Vector2(330, 380), Vector2(550, 310), Vector2(770, 240)]
    for index in range(positions.size()):
        var entity := coin_world.spawn(positions[index], 1)
        if index == 0:
            coin_world.deadlines[entity] = 3.0
        if index == 1:
            coin_world.velocities[entity] = Vector2(18, 0)
        var view := COIN.instantiate() as Area2D
        view.position = positions[index]
        view.body_entered.connect(_queue_contact.bind(entity))
        add_child(view)
        views[entity] = view

# The signal can arrive before this frame's deadline check.
# The simulation evaluates eligibility at processing time.
func _queue_contact(body: Node2D, entity: int) -> void:
    if body is Player:
        contacts.append(entity)

func _physics_process(delta: float) -> void:
    clock.advance(delta)
    var reward: int = coin_world.step(clock.now, delta, contacts, rule)
    contacts.clear()
    if reward != 0:
        session.add_score(reward)
    for raw_id in views.keys():
        var entity: int = raw_id
        var view := views[entity] as Area2D
        if coin_world.positions.has(entity):
            view.position = coin_world.positions[entity]
        else:
            views.erase(entity)
            view.queue_free()

func add_platform(pos: Vector2, dimensions: Vector2) -> void:
    var body := StaticBody2D.new()
    body.position = pos
    body.collision_layer = 2
    var shape := RectangleShape2D.new()
    shape.size = dimensions
    var collider := CollisionShape2D.new()
    collider.shape = shape
    body.add_child(collider)
    var visual := Polygon2D.new()
    var half := dimensions / 2.0
    visual.polygon = PackedVector2Array([Vector2(-half.x,-half.y), Vector2(half.x,-half.y), half, Vector2(-half.x,half.y)])
    visual.color = Color("92704e")
    body.add_child(visual)
    var grass := Polygon2D.new()
    grass.polygon = PackedVector2Array([Vector2(-half.x,-half.y),Vector2(half.x,-half.y),Vector2(half.x,-half.y+5),Vector2(-half.x,-half.y+5)])
    grass.color = Color("65a30d")
    body.add_child(grass)
    add_child(body)
