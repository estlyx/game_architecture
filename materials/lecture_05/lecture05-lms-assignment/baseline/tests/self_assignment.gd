extends SceneTree
var failures := 0
func check(ok: bool, label: String) -> void:
    print(("PASS " if ok else "FAIL ") + label)
    if not ok:
        failures += 1
func _initialize() -> void:
    call_deferred("run")
func new_world() -> GameWorld:
    var world := load("res://world.tscn").instantiate() as GameWorld
    root.add_child(world)
    return world
func find_player(world: GameWorld) -> Player:
    for child in world.get_children():
        if child is Player:
            return child
    return null
func run() -> void:
    var world := new_world()
    var coin: Coin = world.coins[0]
    check(coin.nominal == 3, "nominal 3")
    check(world.rule.multiplier == 2, "multiplier 2")
    check(coin.has_deadline and is_equal_approx(coin.deadline - world.clock.now, 6.0), "six seconds")
    var player := find_player(world)
    world.controller.try_pickup(coin, player)
    check(world.session.score == 6, "reward six")
    world.controller.try_pickup(coin, player)
    check(world.session.score == 6, "no duplicate reward")
    var fresh := new_world()
    var timed: Coin = fresh.coins[0]
    fresh.clock.advance(6.0)
    fresh.controller.try_pickup(timed, find_player(fresh))
    check(fresh.session.score == 0 and timed.status == Coin.Status.AVAILABLE, "deadline equality rejects")
    timed.update_expiry()
    check(timed.status == Coin.Status.EXPIRED and timed.is_queued_for_deletion(), "expired and queued")
    check(fresh.session.score == 0, "expiry no reward")
    quit(1 if failures else 0)
