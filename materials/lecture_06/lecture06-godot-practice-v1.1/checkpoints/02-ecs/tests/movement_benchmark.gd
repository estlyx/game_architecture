extends SceneTree

const COUNT := 5000
const WARMUP := 15
const SAMPLES := 31
const STEPS := 4

class MovingObject:
    var position: int
    var delta: int

    func _init(start: int, per_tick: int) -> void:
        position = start
        delta = per_tick

    func advance() -> void:
        position += delta

var objects: Array[MovingObject] = []
var aos := PackedVector2Array() # Record (position, displacement per tick).
var positions := PackedInt64Array()
var deltas := PackedInt64Array()
var query := PackedInt32Array()

func _initialize() -> void:
    call_deferred("_run")

func _advance_objects() -> void:
    for item in objects:
        item.advance()

func _advance_aos() -> void:
    for id in range(aos.size()):
        var row := aos[id]
        row.x += row.y
        aos[id] = row

func _advance_columns() -> void:
    for id in query:
        positions[id] += deltas[id]

func _run() -> void:
    var start_sum := 0
    var delta_sum := 0
    for id in range(COUNT):
        var per_tick := id % 7 - 3
        start_sum += id
        delta_sum += per_tick
        objects.append(MovingObject.new(id, per_tick))
        aos.append(Vector2(id, per_tick))
        positions.append(id)
        deltas.append(per_tick)
        query.append(id)

    var updates: Array[Callable] = [_advance_objects, _advance_aos, _advance_columns]
    var samples: Array[Array] = [[], [], []]
    var names := ["Object", "AoS", "ECS columns"]
    for update in updates:
        for tick in range(WARMUP):
            update.call()
    for sample in range(SAMPLES):
        # Rotate measurement order to limit first/last order bias.
        for offset in range(updates.size()):
            var mode := (sample + offset) % updates.size()
            var update := updates[mode]
            var started := Time.get_ticks_usec()
            for tick in range(STEPS):
                update.call()
            samples[mode].append(float(Time.get_ticks_usec() - started) / STEPS)

        var expected := start_sum + (WARMUP + (sample + 1) * STEPS) * delta_sum
        var totals := [0, 0, 0]
        for id in range(COUNT):
            totals[0] += objects[id].position
            totals[1] += int(aos[id].x)
            totals[2] += positions[id]
        for mode in range(totals.size()):
            if totals[mode] != expected:
                push_error("%s sample %d: total %d, expected %d" % [
                    names[mode], sample + 1, totals[mode], expected
                ])
                quit(1)
                return

    print("position checksum PASS; 5000 entities; fixed tick, 1/60 s")
    for mode in range(samples.size()):
        var times := samples[mode]
        times.sort()
        var median_index := int(floor(float(times.size()) / 2.0))
        var p95_index := int(ceil(0.95 * times.size())) - 1
        print("%s: median %.2f us/step; p95 %.2f us/step" % [
            names[mode], times[median_index], times[p95_index]
        ])
    quit(0)
