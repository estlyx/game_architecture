extends SceneTree
const CoinWorld = preload("res://ecs/coin_world.gd")
var failures := 0

func _initialize() -> void:
    call_deferred("_run")

func _check(ok: bool, label: String) -> void:
    print(("PASS " if ok else "FAIL ") + label)
    if not ok:
        failures += 1

func _check_pickup_lock(rule: ScoringRule) -> void:
    var world := CoinWorld.new()
    var locked := world.spawn(Vector2.ZERO, 5)
    var available := world.spawn(Vector2(40, 0), 2)
    world.pickup_locks[locked] = true

    var mixed_reward := world.step(1.0, 0.5, [locked, available, locked], rule)
    _check(mixed_reward == 4 and world.positions.has(locked)
        and world.nominals.get(locked) == 5 and world.pickup_locks.has(locked)
        and not world.positions.has(available), "locked coin survives mixed contacts")

    world.pickup_locks.erase(locked)
    var unlocked_reward := world.step(1.5, 0.5, [locked, locked], rule)
    var later_reward := world.step(2.0, 0.5, [locked], rule)
    _check(unlocked_reward == 10 and not world.positions.has(locked)
        and not world.nominals.has(locked) and later_reward == 0,
        "unlocked coin rewards once")

func _run() -> void:
    var rule := ScoringRule.new()
    rule.multiplier = 2
    var world := CoinWorld.new()
    var moving := world.spawn(Vector2.ZERO, 3)
    var standing := world.spawn(Vector2(40, 0), 1)
    var expired := world.spawn(Vector2.ZERO, 9)
    world.velocities[moving] = Vector2(12, 0)
    world.deadlines[expired] = 3.0
    _check(world.step(2.5, 0.5, [], rule) == 0, "empty queue")
    _check(world.positions[moving] == Vector2(6, 0), "position + velocity")
    _check(world.positions[standing] == Vector2(40, 0), "without velocity")
    _check(world.step(3.0, 0.5, [expired], rule) == 0, "deadline equality")
    _check(not world.positions.has(expired), "expired entity removed")
    var first_reward := world.step(3.5, 0.5, [999, moving, moving, standing], rule)
    _check(first_reward == 8, "distinct rewards, unknown ID and duplicate")
    _check(not world.positions.has(moving) and not world.velocities.has(moving)
        and not world.nominals.has(moving) and not world.positions.has(standing),
        "collected entities and their components removed")
    var stale_reward := world.step(4.0, 0.5, [moving, standing], rule)
    _check(first_reward == 8 and stale_reward == 0, "successful pickup then stale contacts")
    _check_pickup_lock(rule)
    var scene := load("res://world.tscn") as PackedScene
    if scene == null:
        _check(false, "load platformer scene")
    else:
        var platformer := scene.instantiate()
        root.add_child(platformer)
        _check(platformer.views.size() == 4, "four coin views")
        _check_hud_integration(platformer)
        platformer.free()
    quit(1 if failures else 0)

func _check_hud_integration(platformer) -> void:
    var player: Player = null
    var hud: GameHUD = null
    for child in platformer.get_children():
        if child is Player:
            player = child
        elif child is GameHUD:
            hud = child
    _check(player != null and hud != null, "scene has player and HUD")
    if player == null or hud == null:
        return

    _check(hud.score_label.text == "Очки: 0", "initial HUD label")
    var expected_increment: int = platformer.rule.reward(1)
    var ids: Array = platformer.views.keys()
    if ids.is_empty():
        _check(false, "scene has a collectible view")
        return
    var entity: int = ids[0]
    var view: Area2D = platformer.views[entity]
    # Inject a real signal through the view's connection without simulating overlap.
    view.body_entered.emit(player)
    view.body_entered.emit(player)
    platformer._physics_process(0.0)
    _check(platformer.session.score == expected_increment
        and hud.score_label.text == "Очки: " + str(expected_increment),
        "contact signal updates session and HUD once")
    _check(not platformer.views.has(entity) and view.is_queued_for_deletion(),
        "collected entity releases its view")
