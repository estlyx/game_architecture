extends Node
## Подключается только к монетке со сроком жизни. Не знает о счёте.
signal elapsed
@export_range(0.1, 60.0, 0.1) var duration: float = 3.0
const EPSILON := 0.000001
var deadline := 0.0
var _clock: Node

func arm(clock: Node, started_at: float) -> void:
    _clock = clock
    deadline = started_at + duration

func reached(at: float) -> bool:
    # Допуск компенсирует погрешность накопления физических шагов.
    return at >= deadline - EPSILON

func remaining(at: float) -> float:
    return maxf(0.0, deadline - at)

func _physics_process(_delta: float) -> void:
    if is_instance_valid(_clock) and reached(_clock.now()):
        set_physics_process(false)
        elapsed.emit()
