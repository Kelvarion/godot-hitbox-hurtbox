extends Node2D
## A barrel to train on: a KlvHurtbox2D that wobbles and counts the hits it takes.

const Art := preload("res://demo/art.gd")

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
	draw_set_transform(Vector2(0, 21), 0.0, Vector2(1.0, 0.42))
	draw_circle(Vector2.ZERO, 21.0, Color(0.25, 0.1, 0.1, 0.35))
	draw_set_transform(Vector2.ZERO)
	Art.tile(self, 82, Vector2.ZERO, Color(6, 6, 6) if flash > 0.0 else Color.WHITE, false, _offset.x * 0.02)
	Art.words(self, Vector2(-40, -32), str(hits), 26, Color("#ffd27a"), HORIZONTAL_ALIGNMENT_CENTER, 80.0)
