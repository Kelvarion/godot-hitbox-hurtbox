# AGENTS.md: Kelvarion Hitbox & Hurtbox (free Lite of the Top-Down Combat, Hitbox & Enemy AI Kit) for Godot 4

For coding assistants. Everything below is taken from the kit's own source files in `addons/kelvarion_combat/`. If this file and the source disagree, the source is right.

Tested on: Godot 4.3, 4.7.2 and 4.8 (standard build, Windows). Not tested: .NET, web, mobile, Godot 3.
2D only (Area2D based). Plain GDScript: no plugin to enable, no autoloads, no dependencies. Every class name starts with `Klv`.

This Lite has only `KlvHitbox2D`, `KlvHurtbox2D` and `KlvHitInfo`. `KlvHealthComponent`, `KlvDamageNumber` and `KlvEnemyBrain` exist only in the full kit; do not write code that uses them in a project that has the Lite alone.

## Rules that cause most mistakes
- A hitbox deals damage, a hurtbox takes it. Both are `Area2D`: give each a `CollisionShape2D` or nothing overlaps.
- Teams are `StringName`s (`&"player"`). A hitbox ignores hurtboxes on its own team unless `friendly_fire` is on.
- A hitbox only hurts while `active` is true. Use `swing(seconds)`; setting `active = true` turns it on until you turn it off.
- Hits are checked on physics frames: after `swing()` wait at least 2 physics frames before reading results.
- `KlvHurtbox2D.health` is any node with `apply_hit(info) -> bool`; leave it empty and listen to the `hurt` signal to handle hits yourself.

## Two wiring recipes (complete, each was run headless)

### 1. A player attack that hurts a target
```gdscript
extends Node2D
# Lite has hitbox, hurtbox and hit info only. The target reacts to the hurt signal itself.

var hits := 0
var sword: KlvHitbox2D


func _circle() -> CollisionShape2D:
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 20.0
	shape.shape = circle
	return shape


func _ready() -> void:
	var target := Node2D.new()
	add_child(target)
	var hurtbox := KlvHurtbox2D.new()
	hurtbox.team = &"enemy"                   # health stays empty: listen to hurt instead
	hurtbox.add_child(_circle())
	target.add_child(hurtbox)
	hurtbox.hurt.connect(func(info: KlvHitInfo) -> void:
		hits += 1
		print("took ", info.damage, " knockback ", info.knockback))

	var attacker := Node2D.new()
	add_child(attacker)
	sword = KlvHitbox2D.new()
	sword.team = &"player"
	sword.damage = 10.0
	sword.add_child(_circle())
	attacker.add_child(sword)


func attack() -> void:
	sword.swing(0.1)
```
A hitbox strikes each hurtbox once per activation; wait at least 2 physics frames after `swing()`.

### 2. A lingering hazard and critical hits
```gdscript
extends Area2D
# Put this script on a KlvHitbox2D node if you like; here it is built in code.
func _ready() -> void:
	var fire := KlvHitbox2D.new()
	fire.team = &"hazard"
	fire.damage = 2.0
	fire.rehit_interval = 0.5      # forget victims every 0.5 s so they are hit again while they stand in it
	fire.critical_chance = 0.1
	fire.critical_multiplier = 2.0
	add_child(fire)
	fire.active = true             # stays on until you set it false
```

## Behaviour details, read from the source
- Hitbox: strikes each hurtbox once per activation; turning `active` on forgets earlier victims. `rehit_interval` > 0 forgets victims that often while active, so a standing victim is hit again (hazards). `swing()` replaces an older swing. `source` defaults to the parent. Knockback points from the hitbox centre to the hurtbox, length `knockback_force`. `critical_chance` rolls per hit; the hit then carries `damage * critical_multiplier` and `info.critical = true`.
- Hurtbox: `enabled = false` refuses every hit (use it while rolling or in a cutscene). With `health` empty it only emits `hurt`; any node with `apply_hit(info) -> bool` can be its `health`.

## Godot 3 idioms: do not use them
This is Godot 4 GDScript 2.0. Write the Godot 4 form:
- `@export var x: float = 1.0`, not `export var x = 1.0` or `export(float) var x`.
- `@onready var n: Node = $Child`, not `onready var`.
- `signal.connect(callable)` and `signal.emit(args)`, not `connect("signal", self, "method")` or `emit_signal("signal", args)` with the old three-argument connect. Anonymous functions are fine: `hitbox.hit.connect(func(hurtbox, info): ...)`.
- `await some_signal` or `await get_tree().physics_frame`, not `yield(...)`.
- `CharacterBody2D` with `velocity` and `move_and_slide()` (no arguments), not `KinematicBody2D` and `move_and_slide(velocity)`.
- `Node2D`, `Marker2D`, `TileMapLayer`, not `Position2D`; `PackedScene.instantiate()`, not `instance()`.
- `StringName` literals such as `&"player"` for teams. `Callable`, not `FuncRef`.
- `class_name` classes are global: do not `preload` or `load` the addon scripts to get the class. Use `KlvHitbox2D.new()` directly. If the editor reports an unknown `Klv` class, let it finish importing or reopen the project once.

## Run it
The Lite has no test suite. Open `project.godot` and press F5 for the demo, or run headless: `godot --headless --path . --import` once, then your own scene.

## API (from the source)

### KlvHitInfo  (extends RefCounted, `kelvarion_combat/hitbox_hurtbox/hit_info.gd`)
What one hit carries from a KlvHitbox2D to whatever it struck.

Public variables:
```gdscript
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
```
Methods (`_init` is the constructor):
```gdscript
func _init(p_damage: float = 1.0, p_knockback: Vector2 = Vector2.ZERO, p_team: StringName = &"", p_source: Node = null) -> void
```

### KlvHitbox2D  (extends Area2D, `kelvarion_combat/hitbox_hurtbox/hitbox_2d.gd`)
The part of an attacker that deals damage. Give it a CollisionShape2D, switch [member active] on for the frames that should hurt, and it strikes every KlvHurtbox2D it overlaps once per activation.
```gdscript
$Sword.swing(0.12)                    # on for 0.12 s
$Sword.hit.connect(func(hurtbox, info): print(info.damage))
```

Signals:
```gdscript
## The part of an attacker that deals damage. Give it a CollisionShape2D, switch [member active] on for the frames that should hurt, and it strikes every KlvHurtbox2D it overlaps once per activation.  $Sword.swing(0.12)                    # on for 0.12 s $Sword.hit.connect(func(hurtbox, info): print(info.damage)) Emitted for each hurtbox that accepted the hit.
signal hit(hurtbox: KlvHurtbox2D, info: KlvHitInfo)
```
Exported properties:
```gdscript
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
```
Public variables:
```gdscript
## Turn on for the frames that should hurt. Turning it on forgets earlier victims.
var active: bool = false:
```
Methods (`_init` is the constructor):
```gdscript
## Active for [param duration] seconds, then off. A newer swing replaces an older one.
func swing(duration: float = 0.12) -> void
## Forget who was already hit, so the next overlap counts again.
func reset_hits() -> void
## The hit this box would deliver to [param hurtbox] right now.
func make_info(hurtbox: Node2D) -> KlvHitInfo
```

### KlvHurtbox2D  (extends Area2D, `kelvarion_combat/hitbox_hurtbox/hurtbox_2d.gd`)
The part of a character that can be hurt. Give it a CollisionShape2D. Point [member health] at a KlvHealthComponent, or just listen to [signal hurt].

Signals:
```gdscript
## The part of a character that can be hurt. Give it a CollisionShape2D. Point [member health] at a KlvHealthComponent, or just listen to [signal hurt]. Emitted when a hit was accepted.
signal hurt(info: KlvHitInfo)
```
Exported properties:
```gdscript
@export var team: StringName = &"enemy"
## Turn off while rolling, talking, in a cutscene.
@export var enabled: bool = true
## Anything with apply_hit(info) -> bool, for example a KlvHealthComponent. Leave empty to react to [signal hurt] yourself.
@export var health: Node
```
Methods (`_init` is the constructor):
```gdscript
## Called by a KlvHitbox2D. False means the hit did not count.
func receive_hit(info: KlvHitInfo) -> bool
```

License: MIT, see LICENSE.txt in this folder.
