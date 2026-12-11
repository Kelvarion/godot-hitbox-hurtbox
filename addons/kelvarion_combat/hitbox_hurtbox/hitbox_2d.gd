class_name KlvHitbox2D
extends Area2D
## The part of an attacker that deals damage. Give it a CollisionShape2D, switch
## [member active] on for the frames that should hurt, and it strikes every
## KlvHurtbox2D it overlaps once per activation.
##
##     $Sword.swing(0.12)                    # on for 0.12 s
##     $Sword.hit.connect(func(hurtbox, info): print(info.damage))

## Emitted for each hurtbox that accepted the hit.
signal hit(hurtbox: KlvHurtbox2D, info: KlvHitInfo)

@export var damage: float = 10.0
## Pixels per second of push, away from this hitbox's centre.
@export var knockback_force: float = 260.0
## Hurtboxes on the same team are ignored unless [member friendly_fire] is on.
@export var team: StringName = &"player"
@export var friendly_fire: bool = false
@export_range(0.0, 1.0) var critical_chance: float = 0.0
@export var critical_multiplier: float = 2.0
## For lingering hazards: forget past victims this often (seconds) while active, so they get hit again. 0 means never.
@export var rehit_interval: float = 0.0
## Defaults to the parent node.
@export var source: Node

## Turn on for the frames that should hurt. Turning it on forgets earlier victims.
var active: bool = false:
	set(value):
		if value and not active:
			_struck.clear()
			_since_reset = 0.0
		if not value:
			_swing_left = -1.0
		active = value
		set_deferred(&"monitoring", value)

var _struck: Dictionary = {}
var _since_reset: float = 0.0
var _swing_left: float = -1.0


func _ready() -> void:
	monitorable = false
	monitoring = active
	if source == null:
		source = get_parent()
	area_entered.connect(_on_area_entered)


func _physics_process(delta: float) -> void:
	if _swing_left >= 0.0:
		_swing_left -= delta
		if _swing_left < 0.0:
			active = false
	# Monitoring follows [member active] one frame later.
	if not active or not monitoring:
		return
	if rehit_interval > 0.0:
		_since_reset += delta
		if _since_reset >= rehit_interval:
			_since_reset = 0.0
			_struck.clear()
	# Covers hurtboxes that were already inside when the hitbox switched on.
	for area in get_overlapping_areas():
		_try_hit(area)


## Active for [param duration] seconds, then off. A newer swing replaces an older one.
func swing(duration: float = 0.12) -> void:
	active = true
	_swing_left = maxf(duration, 0.0)


## Forget who was already hit, so the next overlap counts again.
func reset_hits() -> void:
	_struck.clear()


## The hit this box would deliver to [param hurtbox] right now.
func make_info(hurtbox: Node2D) -> KlvHitInfo:
	var away := hurtbox.global_position - global_position
	var direction := away.normalized() if away.length_squared() > 0.0001 else Vector2.RIGHT
	var critical := critical_chance > 0.0 and randf() < critical_chance
	var info := KlvHitInfo.new(damage * (critical_multiplier if critical else 1.0), direction * knockback_force, team, source)
	info.critical = critical
	info.position = global_position
	return info


func _on_area_entered(area: Area2D) -> void:
	_try_hit(area)


func _try_hit(area: Area2D) -> void:
	var hurtbox := area as KlvHurtbox2D
	if hurtbox == null or not active:
		return
	var id := hurtbox.get_instance_id()
	if _struck.has(id):
		return
	if hurtbox.team == team and not friendly_fire:
		return
	_struck[id] = true
	var info := make_info(hurtbox)
	if hurtbox.receive_hit(info):
		hit.emit(hurtbox, info)
