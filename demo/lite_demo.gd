extends Node2D
## Lite demo: a hero with a KlvHitbox2D and four barrels with KlvHurtbox2D.

const Art := preload("res://demo/art.gd")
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
	draw_rect(Rect2(-640, -360, 2560, 1440), Color("#73372f"))
	var pick := RandomNumberGenerator.new()
	pick.seed = 5
	for column in range(-1, 25):
		for row in range(-2, 12):
			var roll := pick.randf()
			var tile := 42 if roll < 0.05 else 49 if roll < 0.14 else 48
			if row == -2:
				tile = 1 if column < 0 else 3 if column > 23 else 2
			elif row == 11:
				tile = 25 if column < 0 else 27 if column > 23 else 26
			elif column < 0 or column > 23:
				tile = 13 if column < 0 else 15
			elif row == -1:
				tile = 29 if column % 6 == 3 else 40
			elif row == 0:
				tile = 50
			var ground := row >= 0 and row < 11 and column >= 0 and column < 24
			var tint := Color("#dba08c") if ground else Color.WHITE
			Art.tile(self, tile, Vector2(88 + column * 48, 160 + row * 48), tint)
	Art.words(self, Vector2(40, 42), "Hits landed: %d" % total, 26, Color("#ffd27a"))
	Art.words(self, Vector2(0, 712), "WASD or arrows move      Space, J or click to strike", 20, Color("#e9b98f"), HORIZONTAL_ALIGNMENT_CENTER, 1280.0)
	Art.words(self, Vector2(440, 42), "The full kit adds health, enemy AI, an arena demo and the tests.", 20, Color("#e9b98f"), HORIZONTAL_ALIGNMENT_RIGHT, 800.0)
