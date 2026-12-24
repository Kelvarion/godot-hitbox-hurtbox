extends Node2D
## Lite demo: a hero with a KlvHitbox2D and four dummies with KlvHurtbox2D.

const Dummy := preload("res://demo/dummy.gd")

var hero: Node2D
var dummies: Array[Node2D] = []
var total := 0


func _ready() -> void:
	for i in 4:
		var dummy: Dummy = Dummy.new()
		dummy.position = Vector2(560 + i * 150, 280 + (i % 2) * 190)
		dummy.struck.connect(func(_count: int) -> void: total += 1)
		add_child(dummy)
		dummies.append(dummy)
	hero = (load("res://demo/lite_hero.gd") as GDScript).new()
	hero.position = Vector2(300, 370)
	add_child(hero)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("#10162b"))
	draw_rect(Rect2(46, 96, 1188, 548), Color("#2f3d6b"), false, 4.0)
	draw_rect(Rect2(50, 100, 1180, 540), Color("#1a2342"))
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(24, 52), "Hits landed: %d" % total, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("#c9d3f5"))
	draw_string(font, Vector2(24, 696), "Move: WASD / arrows     Attack: Space, J or click", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#8c9bc2"))
	draw_string(ThemeDB.fallback_font, Vector2(24, 672), "The full kit adds KlvHealthComponent, KlvEnemyBrain, an arena demo and the tests.", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("8c9bc2"))
