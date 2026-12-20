extends CanvasLayer
var _world: Node

func _ready() -> void:
    _world = get_parent()

func _process(_delta: float) -> void:
    var timed := _world.get_node_or_null("TimedCoin")
    var label: Label = $ClockStatus
    var state := "Пауза" if get_tree().paused else "Игра идёт"
    if timed == null:
        label.text = "%s · монетки с таймером больше нет" % state
        return
    var lifetime: Node = timed.get_node("Lifetime")
    label.text = "%s · до исчезновения зелёной монетки: %.1f с" % [state, lifetime.remaining(_world.get_node("GameClock").now())]

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("pause_demo"):
        get_tree().paused = not get_tree().paused
        get_viewport().set_input_as_handled()
    elif event.is_action_pressed("restart"):
        get_tree().paused = false
        get_viewport().set_input_as_handled()
        get_tree().reload_current_scene()
