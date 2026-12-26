extends Node2D
## Lite demo hero: walk around and swing a KlvHitbox2D.

const Art := preload("res://demo/art.gd")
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
	position = (position + direction * SPEED * delta).clamp(Vector2(80, 150), Vector2(1200, 646))


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var left := facing.x < 0.0
	draw_set_transform(Vector2(0, 21), 0.0, Vector2(1.0, 0.42))
	draw_circle(Vector2.ZERO, 19.0, Color(0.25, 0.1, 0.1, 0.35))
	draw_set_transform(Vector2.ZERO)
	Art.tile(self, 97, Vector2(0, -2), Color.WHITE, left)
	if swing_left > 0.0:
		var progress := 1.0 - swing_left / SWING_TIME
		var angle := facing.angle() - 1.25 + progress * 2.1
		for i in 7:
			var back := angle - 0.17 * float(i)
			draw_arc(Vector2.ZERO, REACH + 12.0, back - 0.17, back, 4, Color(1.0, 0.95, 0.86, 0.95 - 0.13 * float(i)), 16.0 - float(i) * 2.0)
		Art.tile(self, 106, Vector2.from_angle(angle) * REACH, Color.WHITE, false, angle + PI / 2.0)
	else:
		Art.tile(self, 106, Vector2(-15.0 if left else 15.0, 2.0), Color.WHITE, left, -0.35 if left else 0.35)
