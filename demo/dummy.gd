extends Node2D
## A training dummy: a KlvHurtbox2D that wobbles and counts the hits it takes.

signal struck(total: int)

var hits := 0
var flash := 0.0

var _home := Vector2.ZERO
var _offset := Vector2.ZERO


func _ready() -> void:
	_home = position
	var box := KlvHurtbox2D.new()
	box.team = &"enemy"
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 24.0
	shape.shape = circle
	box.add_child(shape)
	box.hurt.connect(_on_hurt)
	add_child(box)


func _on_hurt(info: KlvHitInfo) -> void:
	hits += 1
	flash = 0.15
	_offset = info.knockback.limit_length(60.0) * 0.4
	struck.emit(hits)


func _physics_process(delta: float) -> void:
	flash = maxf(flash - delta, 0.0)
	_offset = _offset.move_toward(Vector2.ZERO, 160.0 * delta)
	position = _home + _offset


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2(0, 26), 22.0, Color(0, 0, 0, 0.3))
	draw_circle(Vector2.ZERO, 27.0, Color("#0b1020"))
	draw_circle(Vector2.ZERO, 24.0, Color.WHITE if flash > 0.0 else Color("#ff9d5c"))
	draw_string(ThemeDB.fallback_font, Vector2(-30, 6), str(hits), HORIZONTAL_ALIGNMENT_CENTER, 60, 20, Color("#0b1020"))
