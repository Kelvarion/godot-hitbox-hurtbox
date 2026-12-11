class_name KlvHurtbox2D
extends Area2D
## The part of a character that can be hurt. Give it a CollisionShape2D. Point
## [member health] at a KlvHealthComponent, or just listen to [signal hurt].

## Emitted when a hit was accepted.
signal hurt(info: KlvHitInfo)

@export var team: StringName = &"enemy"
## Turn off while rolling, talking, in a cutscene.
@export var enabled: bool = true
## Anything with apply_hit(info) -> bool, for example a KlvHealthComponent.
## Leave empty to react to [signal hurt] yourself.
@export var health: Node


func _ready() -> void:
	monitoring = false
	monitorable = true


## Called by a KlvHitbox2D. False means the hit did not count.
func receive_hit(info: KlvHitInfo) -> bool:
	if not enabled:
		return false
	if health != null and health.has_method(&"apply_hit") and not bool(health.call(&"apply_hit", info)):
		return false
	hurt.emit(info)
	return true
