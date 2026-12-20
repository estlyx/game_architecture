extends RefCounted

const CELL := 24
const CHUNK := 8
const SIZE := Vector2i(36, 22)
const FULL_HEIGHT := 100
const CUT_HEIGHT := 25

# Only chunks with at least one cut allocate storage.
var _heights: Dictionary = {}
var cut_count := 0

func center(cell: Vector2i) -> Vector2:
    return (Vector2(cell) + Vector2(0.5, 0.5)) * CELL

func chunk_of(cell: Vector2i) -> Vector2i:
    return Vector2i(floori(float(cell.x) / CHUNK), floori(float(cell.y) / CHUNK))

func _slot(cell: Vector2i) -> int:
    return (cell.y % CHUNK) * CHUNK + (cell.x % CHUNK)

func height_at(cell: Vector2i) -> int:
    var chunk := chunk_of(cell)
    if not _heights.has(chunk):
        return FULL_HEIGHT
    var buffer: PackedByteArray = _heights[chunk]
    return buffer[_slot(cell)]

func changed_chunks() -> int:
    return _heights.size()

# Transient visual value. It never writes to the height buffers.
func bend_at(cell: Vector2i, player: Vector2, radius: float) -> float:
    return maxf(0.0, 1.0 - center(cell).distance_to(player) / radius)

# Rasterize a circular sector by testing cell centers. The return value
# contains the number of candidate cells and the number of new cuts.
func apply_sweep(pivot: Vector2, facing: Vector2, reach: float,
        half_angle: float) -> Vector2i:
    var low := Vector2i(((pivot - Vector2.ONE * reach) / CELL).floor())
    var high := Vector2i(((pivot + Vector2.ONE * reach) / CELL).floor())
    low = low.clamp(Vector2i.ZERO, SIZE - Vector2i.ONE)
    high = high.clamp(Vector2i.ZERO, SIZE - Vector2i.ONE)
    var direction := facing.normalized()
    var threshold := cos(half_angle)
    var candidates := 0
    var changed := 0

    for row in range(low.y, high.y + 1):
        for col in range(low.x, high.x + 1):
            candidates += 1
            var cell := Vector2i(col, row)
            var offset := center(cell) - pivot
            var length_squared := offset.length_squared()
            if length_squared <= 0.0 or length_squared > reach * reach:
                continue
            if direction.dot(offset) < threshold * sqrt(length_squared):
                continue
            if height_at(cell) == FULL_HEIGHT:
                _cut(cell)
                changed += 1
    return Vector2i(candidates, changed)

func _cut(cell: Vector2i) -> void:
    var chunk := chunk_of(cell)
    var buffer: PackedByteArray
    if _heights.has(chunk):
        buffer = _heights[chunk]
    else:
        buffer = PackedByteArray()
        buffer.resize(CHUNK * CHUNK)
        buffer.fill(FULL_HEIGHT)
    buffer[_slot(cell)] = CUT_HEIGHT
    _heights[chunk] = buffer
    cut_count += 1
