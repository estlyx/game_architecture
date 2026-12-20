class_name Coin
extends Area2D
enum Status {AVAILABLE, COLLECTED, EXPIRED}
@export var nominal: int = 1
var status: Status = Status.AVAILABLE
var has_deadline: bool = false
var deadline: float = 0.0
var game_clock: GameClock
var pickup_controller: PickupController
func configure(controller: PickupController, clock: GameClock) -> void:
    pickup_controller = controller
    game_clock = clock
func _ready() -> void:
    body_entered.connect(on_body_entered)
func on_body_entered(body: Node2D) -> void:
    pickup_controller.try_pickup(self, body)
func try_claim(now: float) -> bool:
    if status != Status.AVAILABLE or (has_deadline and now >= deadline):
        return false
    status = Status.COLLECTED
    return true
func finish() -> void:
    queue_free()
func update_expiry() -> void:
    if status == Status.AVAILABLE and has_deadline and game_clock.now >= deadline:
        status = Status.EXPIRED
        finish()
