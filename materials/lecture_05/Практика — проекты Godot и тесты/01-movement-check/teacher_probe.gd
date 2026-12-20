extends SceneTree

var failures := 0

func _initialize() -> void:
    call_deferred("_run")

func require(ok: bool, label: String) -> void:
    if not ok:
        failures += 1
        printerr("FAIL: ", label)
    else:
        print("PASS: ", label)

func wait_steps(n: int) -> void:
    for _i in range(n):
        await physics_frame
        await process_frame

func exercise(variant: String) -> void:
    var world: Node2D = load("res://scenes/world.tscn").instantiate()
    var coin = world.get_node("Coin")
    var player = world.get_node("Player")
    var sprite = coin.get_node("Sprite2D")
    var shape = coin.get_node("CollisionShape2D")
    var start: Vector2 = coin.position
    if variant != "static":
        var driver := AnimationPlayer.new()
        driver.root_node = NodePath("..")
        driver.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
        var clip := Animation.new()
        clip.length = 1.5
        clip.loop_mode = Animation.LOOP_LINEAR
        var track := clip.add_track(Animation.TYPE_VALUE)
        var sprite_only := variant == "sprite-only"
        clip.track_set_path(track, NodePath("Sprite2D:position" if sprite_only else ".:position"))
        var p: Vector2 = sprite.position if sprite_only else start
        clip.track_insert_key(track, 0.0, p)
        clip.track_insert_key(track, 0.42, p + Vector2(62, 0))
        clip.track_insert_key(track, 0.95, p + Vector2(62, 0))
        clip.track_insert_key(track, 1.49, p)
        var lib := AnimationLibrary.new()
        lib.add_animation("patrol", clip)
        driver.add_animation_library("", lib)
        driver.autoplay = "patrol"
        coin.add_child(driver)
    root.add_child(world)
    player.set_physics_process(false)
    await wait_steps(34)
    require(world.score == 0, variant + ": no contact means zero")
    if variant != "static":
        require(sprite.global_position.x - start.x >= 55, variant + ": visual moved")
    if variant == "sprite-only":
        require(shape.global_position.is_equal_approx(start), "sprite-only: collision stayed at start")
        player.global_position = sprite.global_position
        await wait_steps(4)
        require(world.score == 0, "sprite-only: visible coin position does not collect")
        player.global_position = shape.global_position
    else:
        require(shape.global_position.is_equal_approx(sprite.global_position), variant + ": visual and collision align")
        player.global_position = shape.global_position
    await wait_steps(4)
    require(world.score == 1, variant + ": physics contact counts once")
    require(not is_instance_valid(coin), variant + ": coin removed")
    await wait_steps(4)
    require(world.score == 1, variant + ": no additional point")
    world.queue_free()
    await process_frame

func _run() -> void:
    await exercise("static")
    await exercise("sprite-only")
    await exercise("moving-root")
    var w = load("res://scenes/world.tscn").instantiate()
    root.add_child(w)
    var c = w.get_node("Coin")
    var p = w.get_node("Player")
    c._on_body_entered(p)
    c._on_body_entered(p)
    require(w.score == 1, "two handler calls before deletion: exactly one point")
    quit(1 if failures else 0)
