extends SceneTree
var failures := 0
func check(ok: bool, label: String) -> void:
    print(("PASS " if ok else "FAIL ") + label)
    if not ok:
        failures += 1
func _initialize() -> void:
    call_deferred("run")
func run() -> void:
    var world := load("res://world.tscn").instantiate() as GameWorld
    root.add_child(world)
    check(world.coins.size() == 4, "four coins")
    var coin: Coin = world.coins[0]
    var player: Player
    for child in world.get_children():
        if child is Player:
            player = child
    var expected: int = world.rule.reward(coin.nominal)
    check(coin.has_deadline and coin.deadline == 3.0, "three seconds")
    world.controller.try_pickup(coin, world)
    check(world.session.score == 0, "non-player rejected")
    world.controller.try_pickup(coin, player)
    world.controller.try_pickup(coin, player)
    check(world.session.score == expected, "single reward")
    check(coin.is_queued_for_deletion(), "queued deletion")
    var timed: Coin = world.coins[1]
    timed.has_deadline = true
    timed.deadline = world.clock.now + 3.0
    world.clock.advance(3.0)
    check(not timed.try_claim(world.clock.now), "deadline equality")
    timed.update_expiry()
    check(timed.status == Coin.Status.EXPIRED, "expired")
    quit(1 if failures else 0)
