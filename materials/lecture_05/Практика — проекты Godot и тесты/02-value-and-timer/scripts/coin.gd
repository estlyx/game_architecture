extends Area2D
signal collected(value: int)
enum Status { AVAILABLE, COLLECTED, EXPIRED }
@export_range(1, 99) var value: int = 1
var status := Status.AVAILABLE
var _clock: Node
@onready var _lifetime: Node = get_node_or_null("Lifetime")

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    if _lifetime != null:
        _lifetime.elapsed.connect(_expire)

func configure_clock(clock: Node) -> void:
    _clock = clock
    if _lifetime != null:
        _lifetime.arm(clock, clock.now())

func _on_body_entered(body: Node2D) -> void:
    if not get_tree().paused and body.is_in_group("player"):
        _try_collect(_clock.now())

func _try_collect(at: float) -> void:
    if status != Status.AVAILABLE:
        return
    if _lifetime != null and _lifetime.reached(at):
        _expire()
        return
    status = Status.COLLECTED
    collected.emit(value)
    queue_free()

func _expire() -> void:
    if status == Status.AVAILABLE:
        status = Status.EXPIRED
        queue_free()
