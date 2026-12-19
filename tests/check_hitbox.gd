extends SceneTree
## Headless behaviour check.
##   godot --headless --path . -s res://tests/check_hitbox.gd
## Exits 0 when every check passes. Writes nothing.

var _fails := 0
var _hurt_count := 0


func _init() -> void:
	var world := Node2D.new()
	root.add_child(world)
	var box := _make_hurtbox(world, &"enemy", Vector2(20, 0))
	box.hurt.connect(func(_info: KlvHitInfo) -> void: _hurt_count += 1)
	var hitbox := KlvHitbox2D.new()
	hitbox.team = &"player"
	hitbox.damage = 7.0
	hitbox.knockback_force = 100.0
	hitbox.add_child(_circle())
	world.add_child(hitbox)
	var got: Array = []
	hitbox.hit.connect(func(_hb: KlvHurtbox2D, info: KlvHitInfo) -> void: got.append(info))
	await physics_frame
	await physics_frame
	_check(got.is_empty() and _hurt_count == 0, "inactive hitbox hits nothing")
	hitbox.swing(0.5)
	for i in 6:
		await physics_frame
	_check(got.size() == 1, "one swing hits a hurtbox once (got %d)" % got.size())
	_check(_hurt_count == 1, "hurtbox emitted hurt once")
	if got.size() == 1:
		var info: KlvHitInfo = got[0]
		_check(is_equal_approx(info.damage, 7.0), "damage carried")
		_check(info.knockback.x > 0.0 and absf(info.knockback.length() - 100.0) < 0.01, "knockback aimed away from attacker")
	var ally := _make_hurtbox(world, &"player", Vector2(-20, 0))
	var ally_hurt := [0]
	ally.hurt.connect(func(_i: KlvHitInfo) -> void: ally_hurt[0] += 1)
	hitbox.swing(0.3)
	for i in 6:
		await physics_frame
	_check(ally_hurt[0] == 0, "same team is ignored")
	hitbox.friendly_fire = true
	hitbox.swing(0.3)
	for i in 6:
		await physics_frame
	_check(ally_hurt[0] == 1, "friendly_fire lets same team through")
	box.enabled = false
	var before := _hurt_count
	hitbox.swing(0.3)
	for i in 6:
		await physics_frame
	_check(_hurt_count == before, "disabled hurtbox refuses the hit")
	print("RESULT: %d failed" % _fails)
	quit(0 if _fails == 0 else 1)


func _check(ok: bool, label: String) -> void:
	print("%s %s" % ["PASS" if ok else "FAIL", label])
	if not ok:
		_fails += 1


func _circle() -> CollisionShape2D:
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 30.0
	shape.shape = circle
	return shape


func _make_hurtbox(parent: Node, team: StringName, pos: Vector2) -> KlvHurtbox2D:
	var box := KlvHurtbox2D.new()
	box.team = team
	box.position = pos
	box.add_child(_circle())
	parent.add_child(box)
	return box
