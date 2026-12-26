extends RefCounted
## The demo's pictures: one sheet of 16 pixel tiles, Tiny Dungeon by Kenney (kenney.nl, CC0).

const SHEET := preload("res://demo/art/tiny_dungeon.png")
const FONT := preload("res://demo/art/jersey15.ttf")
const COLUMNS := 12
const PX := 48.0


## Draw one tile. Call it from the _draw() of [param canvas]; [param where] is the tile's centre.
static func tile(canvas: CanvasItem, index: int, where: Vector2, tint := Color.WHITE, flip := false, turn := 0.0, squash := Vector2.ONE) -> void:
	var size := squash * PX / 16.0
	canvas.draw_set_transform(where, turn, Vector2(-size.x if flip else size.x, size.y))
	var cell := Vector2(index % COLUMNS, int(index / float(COLUMNS))) * 16.0
	canvas.draw_texture_rect_region(SHEET, Rect2(-8, -8, 16, 16), Rect2(cell, Vector2(16, 16)), tint)
	canvas.draw_set_transform(Vector2.ZERO)


static func words(canvas: CanvasItem, where: Vector2, text: String, size := 26, tint := Color("#fff1dc"), align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0) -> void:
	canvas.draw_string_outline(FONT, where, text, align, width, size, 8, Color("#3f2631"))
	canvas.draw_string(FONT, where, text, align, width, size, tint)
