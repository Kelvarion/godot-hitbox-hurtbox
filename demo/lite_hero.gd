extends Node2D
## Lite demo hero: walk around and swing a KlvHitbox2D.

const SPEED := 220.0
const REACH := 40.0
const SWING_TIME := 0.14

var facing := Vector2.RIGHT
var swing_left := 0.0

var _cooldown := 0.0

@onready var hitbox := KlvHitbox2D.new()


func _ready() -> void:
	hitbox.team = &"player"
	hitbox.damage = 10.0
	hitbox.knockback_force = 320.0
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 28.0
	shape.shape = circle
	hitbox.add_child(shape)
	add_child(hitbox)


func attack() -> bool:
	if _cooldown > 0.0:
		return false
	_cooldown = 0.3
	swing_left = SWING_TIME
	hitbox.position = facing * REACH
	hitbox.swing(SWING_TIME)
	return true


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	var click := event as InputEventMouseButton
	if key != null and key.pressed and not key.echo and key.physical_keycode in [KEY_SPACE, KEY_J]:
		attack()
	elif click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		var aim := get_global_mouse_position() - global_position
		if aim.length() > 4.0:
			facing = aim.normalized()
		attack()


func _physics_process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	swing_left = maxf(swing_left - delta, 0.0)
	var keys := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	var direction := (Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down") + keys).limit_length(1.0)
	if direction != Vector2.ZERO:
		facing = direction.normalized()
	position = (position + direction * SPEED * delta).clamp(Vector2(60, 110), Vector2(1220, 630))


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2(0, 18), 15.0, Color(0, 0, 0, 0.3))
	draw_circle(Vector2.ZERO, 19.0, Color("#0b1020"))
	draw_circle(Vector2.ZERO, 16.0, Color("#5ad1ff"))
	var side := facing.orthogonal() * 6.0
	draw_circle(facing * 8.0 + side, 3.0, Color("#0b1020"))
	draw_circle(facing * 8.0 - side, 3.0, Color("#0b1020"))
	if swing_left > 0.0:
		var from := facing.angle() - 1.1 + (1.0 - swing_left / SWING_TIME) * 0.5
		draw_arc(Vector2.ZERO, REACH + 12.0, from, from + 1.6, 18, Color(1, 1, 1, 0.9), 7.0)
		draw_arc(Vector2.ZERO, REACH + 12.0, from, from + 1.6, 18, Color("#ffc857"), 3.0)
