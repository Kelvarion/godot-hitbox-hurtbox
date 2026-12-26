# Hitbox and Hurtbox for Godot 4

2D hit detection in pure GDScript: a hitbox that deals damage and a hurtbox that takes it. Teams, one hit
per swing, aimed knockback, critical hits and lingering hazards are built in. About 150 lines, no
autoloads, no dependencies, no art. Includes a small playable demo.

- Godot 4.3 or newer (checked on 4.3, 4.7.2 and 4.8, standard build, Windows). Web, mobile and C# are untested.
- License: MIT.

## Install

Copy `addons/kelvarion_combat/` into your project's `addons/` folder. The classes `KlvHitbox2D`,
`KlvHurtbox2D` and `KlvHitInfo` then show up in the Add Node dialog. If Godot reports an unknown `Klv`
class, let the editor finish importing or reopen the project once. Enabling the plugin in Project
Settings is optional; the classes work either way.

## Use

```
Player
    Hitbox      (KlvHitbox2D,  team "player", damage 10) + a CollisionShape2D
Dummy
    Hurtbox     (KlvHurtbox2D, team "enemy")             + a CollisionShape2D
```

```gdscript
$Hitbox.position = facing * 34.0
$Hitbox.swing(0.14)            # active for 0.14 s, then off

$Hurtbox.hurt.connect(func(info: KlvHitInfo) -> void:
    print(info.damage, info.knockback))
```

## API

**KlvHitbox2D** (`Area2D`)
- Exports: `damage`, `knockback_force`, `team`, `friendly_fire`, `critical_chance`, `critical_multiplier`, `rehit_interval`, `source`
- `active: bool`: switch on for the frames that should hurt. Turning it on forgets earlier victims.
- `swing(duration := 0.12)`: active for that many seconds, then off.
- `reset_hits()`: forget who was already hit.
- `make_info(hurtbox) -> KlvHitInfo`: the hit this box would deliver now.
- Signal `hit(hurtbox, info)`: for each hurtbox that accepted the hit.

**KlvHurtbox2D** (`Area2D`)
- Exports: `team`, `enabled`, `health` (any node with `apply_hit(info) -> bool`)
- `receive_hit(info) -> bool`
- Signal `hurt(info)`

**KlvHitInfo** (`RefCounted`): `damage`, `knockback`, `team`, `critical`, `source`, `position`.

A hitbox strikes each hurtbox once per swing. Hurtboxes on the same team are ignored unless
`friendly_fire` is on. Knockback points away from the attacker.

## Try the demo

Open `project.godot` and press F5. Move with WASD or the arrow keys; attack with Space, J or a click.

## Tests

```
godot --headless --path . --import
godot --headless --path . -s res://tests/check_hitbox.gd
```

Exits 0 when every check passes.

## Tests and art

Checked by automated tests.
The demo uses pixel art by Kenney (CC0) and the font Jersey 15 (SIL OFL 1.1), see `demo/art/CREDITS.txt`.

## Also from Kelvarion Works

The Top-Down Combat, Hitbox and Enemy AI Kit is a separate paid kit that is not part of this repository.
It adds a health component with invincibility frames and floating damage numbers, an enemy brain that
patrols, chases, attacks and retreats, and a full arena demo. Find it on itch.io on the Kelvarion
page for Hitbox and Hurtbox: https://kelvarion.itch.io/godot-hitbox-hurtbox
