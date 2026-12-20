class_name Player
extends CharacterBody2D
func _physics_process(delta: float) -> void:
    velocity.x = Input.get_axis("ui_left", "ui_right") * 260.0
    if not is_on_floor():
        velocity.y += 980.0 * delta
    if is_on_floor() and Input.is_action_just_pressed("ui_accept"):
        velocity.y = -460.0
    move_and_slide()
    if position.y > 650:
        position = Vector2(70, 430)
        velocity = Vector2.ZERO
