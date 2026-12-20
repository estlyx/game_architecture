class_name GameWorld
extends Node2D
const COIN = preload("res://coin.tscn")
const PLAYER = preload("res://player.tscn")
var clock := GameClock.new()
var session := GameSession.new()
var rule := ScoringRule.new()
var controller := PickupController.new()
var coins: Array[Coin] = []
func _enter_tree() -> void:
    process_mode = Node.PROCESS_MODE_PAUSABLE
    var pause_input := Node.new()
    pause_input.set_script(preload("res://pause_input.gd"))
    pause_input.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(pause_input)
func _ready() -> void:
    controller.game_clock = clock
    controller.session = session
    controller.scoring_rule = rule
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
    for pos in [Vector2(170, 465), Vector2(330, 380), Vector2(550, 310), Vector2(770, 240)]:
        var coin := COIN.instantiate() as Coin
        coin.position = pos
        if coins.is_empty():
            coin.has_deadline = true
            coin.deadline = clock.now + 3.0
        coin.configure(controller, clock)
        add_child(coin)
        coins.append(coin)
func _physics_process(delta: float) -> void:
    clock.advance(delta)
    for coin in coins:
        if is_instance_valid(coin) and not coin.is_queued_for_deletion():
            coin.update_expiry()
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
