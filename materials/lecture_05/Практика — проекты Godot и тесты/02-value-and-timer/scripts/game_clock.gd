extends Node
## Игра берёт один и тот же отсчёт для всех обработчиков одного физического шага.
var _seconds := 0.0
var _sampled_frame := -1

func _enter_tree() -> void:
    _sampled_frame = Engine.get_physics_frames()

func _physics_process(_delta: float) -> void:
    now()

func now() -> float:
    var frame := Engine.get_physics_frames()
    if frame != _sampled_frame:
        _sampled_frame = frame
        if not get_tree().paused:
            _seconds += get_physics_process_delta_time()
    return _seconds
