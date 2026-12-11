class_name KlvHitInfo
extends RefCounted
## What one hit carries from a KlvHitbox2D to whatever it struck.

var damage: float = 1.0
## Push for the victim in pixels per second, already aimed away from the attacker.
var knockback: Vector2 = Vector2.ZERO
var team: StringName = &""
var critical: bool = false
## The node that attacked, usually the hitbox's parent.
var source: Node
## World position of the hitbox when it connected.
var position: Vector2 = Vector2.ZERO


func _init(p_damage: float = 1.0, p_knockback: Vector2 = Vector2.ZERO, p_team: StringName = &"", p_source: Node = null) -> void:
	damage = p_damage
	knockback = p_knockback
	team = p_team
	source = p_source
