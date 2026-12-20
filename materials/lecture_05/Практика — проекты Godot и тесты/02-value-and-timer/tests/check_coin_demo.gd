extends SceneTree

var failures := 0

func _initialize() -> void:
    call_deferred("_run")

func require(ok: bool, label: String) -> void:
    if ok:
        print("PASS: ", label)
    else:
        failures += 1
        printerr("FAIL: ", label)

func steps(n: int) -> void:
    for _i in range(n):
        await physics_frame
        await process_frame

func press(action: StringName) -> void:
    var event := InputEventAction.new()
    event.action = action
    event.pressed = true
    Input.parse_input_event(event)
    var released := InputEventAction.new()
    released.action = action
    Input.parse_input_event(released)

func _run() -> void:
    require(change_scene_to_file("res://scenes/world.tscn") == OK, "main scene loads")
    await scene_changed
    var w = current_scene
    var player = w.get_node("Player")
    player.set_physics_process(false)
    await steps(4)
    require(w.score == 0, "starts at zero")
    player.global_position = w.get_node("Coin").global_position
    await steps(5)
    require(w.score == 1 and not w.has_node("Coin"), "actual contact: ordinary coin gives +1 and leaves")
    player.global_position = w.get_node("ValuableCoin").global_position
    await steps(8)
    require(w.score == 6 and not w.has_node("ValuableCoin"), "actual contact: valuable coin gives +5; total 6")
    await steps(50)
    var timed = w.get_node("TimedCoin")
    var timer = timed.get_node("Lifetime")
    var clock = w.get_node("GameClock")
    var before: float = timer.remaining(clock.now())
    require(before > 1.0 and before < 2.2, "one second of play consumes part of the timer")
    press("pause_demo")
    await steps(3)
    require(paused, "P action pauses simulation")
    var frozen: float = clock.now()
    await steps(300)
    require(is_equal_approx(clock.now(), frozen) and is_instance_valid(timed), "timer survives five seconds of paused headless frames")
    press("pause_demo")
    await steps(3)
    require(not paused, "P action resumes simulation")
    await steps(60)
    require(is_instance_valid(timed), "coin not removed early after resume")
    await steps(125)
    require(not is_instance_valid(timed) and w.score == 6, "expiration removes coin without scoring")
    press("restart")
    await scene_changed
    w = current_scene
    require(w.score == 0 and w.has_node("TimedCoin") and w.has_node("Coin"), "R action restores initial state")
    var c = w.get_node("TimedCoin")
    var lifetime = c.get_node("Lifetime")
    c._try_collect(lifetime.deadline)
    c._expire()
    require(w.score == 0 and c.status == c.Status.EXPIRED, "exact deadline: contact first still awards zero")
    press("restart")
    await scene_changed
    w = current_scene
    c = w.get_node("TimedCoin")
    lifetime = c.get_node("Lifetime")
    c._expire()
    c._try_collect(lifetime.deadline)
    require(w.score == 0 and c.status == c.Status.EXPIRED, "exact deadline: expiration first still awards zero")
    press("restart")
    await scene_changed
    w = current_scene
    c = w.get_node("TimedCoin")
    lifetime = c.get_node("Lifetime")
    c._try_collect(lifetime.deadline + 1.0 / 60.0)
    require(w.score == 0 and c.status == c.Status.EXPIRED, "after deadline: zero")
    press("restart")
    await scene_changed
    w = current_scene
    c = w.get_node("TimedCoin")
    lifetime = c.get_node("Lifetime")
    c._try_collect(lifetime.deadline - 1.0 / 60.0)
    c._try_collect(lifetime.deadline - 1.0 / 60.0)
    c._expire()
    require(w.score == 1 and c.status == c.Status.COLLECTED, "one step before deadline: exactly one point despite duplicate")
    print("RESULT: ", "PASS" if failures == 0 else "FAIL")
    quit(1 if failures else 0)
