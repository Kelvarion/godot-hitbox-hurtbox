# Hitbox and Hurtbox for Godot 4

Drop-in 2D hit detection in pure GDScript: a hitbox that deals damage and a hurtbox that takes it, with
teams, one hit per swing, aimed knockback and critical hits, plus a small playable demo.

Tested on Godot 4.3, 4.7.2 and 4.8 (standard build, Windows). Web, mobile and C# projects have not been tested.

## Try it

Open `project.godot` and press F5. Move with WASD or the arrow keys, attack with Space, J or a click.

## Add it to your game

Copy `addons/kelvarion_combat/` into your project.

```
Player
    Hitbox      (KlvHitbox2D,  team "player", damage 10)
Dummy
    Hurtbox     (KlvHurtbox2D, team "enemy")
```

```gdscript
$Hitbox.position = facing * 34.0
$Hitbox.swing(0.14)         # on for 0.14 s, then off

$Hurtbox.hurt.connect(func(info: KlvHitInfo) -> void:
    print(info.damage, info.knockback))
```

A hitbox strikes each hurtbox once per swing. Teams stop allies hurting each other. Knockback in the hit
points away from the attacker. Critical hits and re-hits for spikes are built in.

## How it was made

Made with AI tools: the code is written by AI and checked by automated tests.

## License

[MIT](LICENSE).

## More

- Tutorial for the full kit: <https://kelvarionworks.com/assets/docs/combat-ai/tutorial/>
- Documentation: <https://kelvarionworks.com/assets/docs/combat-ai/>
- This sample on itch.io: <https://kelvarion.itch.io/godot-hitbox-hurtbox>
- Top-Down Combat, Hitbox and Enemy AI Kit (separate paid kit, not in this repository; the current price is on its itch page): health with invincibility frames, damage numbers and an enemy brain. Buy on itch: <https://kelvarion.itch.io/godot-hitbox-hurtbox>
