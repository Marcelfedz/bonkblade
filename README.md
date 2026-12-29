<p align="center">
  <img src="docs/img/cover.jpg" alt="Bonkblade: a small knight with a molten sword on a floating island" width="100%">
</p>

<p align="center">
  <b>Forge your weapon. Bonk everything. Find the secrets.</b><br>
  A third-person action adventure made with Godot 4.8, where every map is a different world.
</p>

<p align="center">
  <img src="docs/img/combat.gif" alt="Fighting skeletons on an autumn island" width="49%">
  <img src="docs/img/toys.gif" alt="Fighting cursed toys at a night funfair" width="49%">
</p>

## Six worlds, six bosses

| | |
|:---:|:---:|
| <img src="docs/img/skyshards.jpg" alt="Jumping between floating islands"> | <img src="docs/img/gloomhold.jpg" alt="Fighting a red dragon on a castle tower"> |
| **Skyshards** | **Gloomhold** |
| Floating islands that change season every lap. | A cursed castle with shield-bearing guards and gargoyles. |
| Mini boss: **King Rattlebone** · Boss: **Magmaw** | Mini boss: **Sir Clankalot** · Boss: **Scorchwing** |
| <img src="docs/img/funfear.jpg" alt="Fighting a giant jack-in-the-box clown in a circus"> | <img src="docs/img/underbonk.jpg" alt="A giant worm rising from the floor of a cave"> |
| **Funfear** | **Underbonk** |
| The funfair closed. The toys did not. | A six-room mine. Every room asks for something different. |
| Mini boss: **Big Cuddles** · Boss: **Mister Boing** | Mini bosses: **Foreman Drillbert**, **Itsy & Bitsy** · Boss: **Gulpworm** |
| <img src="docs/img/sandsnooze.jpg" alt="A giant golden pharaoh head in a nightcap with two floating hands"> | <img src="docs/img/glubhaven.jpg" alt="A pink kraken in a bowler hat inside a glass dome under the sea"> |
| **Sandsnooze** | **Glubhaven** |
| A pyramid nobody should have woken up. | A sunken city under glass domes. Outside them, jumps last twice as long. |
| Mini boss: **Cleocatra** · Boss: **Napkhamun** | Mini boss: **Old Pinchbeard** · Boss: **Krakabloop** |

## What you do in it

- **Fight.** Sword, hammer, crossbow and flamethrower, each with five forms that change how it looks and what it does: ice waves, burning enemies, chain lightning.
- **Go big.** Hits fill your power bar. Press **F** to charge up and the next blow is your special.
- **Outsmart.** Every mini boss has a trick: break the king's guard, make the knight run into a wall, watch the teddy split in two, find the cat that rings.
- **Forge.** Spend the souls of your enemies with Grumbolt the smith. Upgrades survive defeat, and they never run out.
- **Explore.** Climb for the key that opens the gate, then jump your way to the boss across moving platforms and traps.
- **Find the secret rooms.** Every map hides a cracked wall. Behind it there is a small game, from a memory path to an off-beat duck, and a hat that no shop sells.
- **Collect.** Three relics are hidden on every map, plus one golden duck. The menu shows which ones you are missing.
- **Build your hero.** Every level gives a point for a map of 32 skills in four paths: warrior, tank, archer and sorcerer. Points can be taken back for free.
- **Survive.** Easy, hard or extreme, each with its own record: one huge moor, waves that never stop, whole waves of a single enemy, champions with powers of their own, the bosses of the adventure every ten, crates falling from the sky, and a smith who stops time while you shop.
- **Start again.** Up to six named saves, each beginning with the weapon you choose.
- **Dress up.** Horns, wings, crowns, a rocket, a solid gold suit. Coins buy style, never power.

| | | |
|:---:|:---:|:---:|
| <img src="docs/img/parkour.jpg" alt="Parkour over a lake of lava"> | <img src="docs/img/forge.jpg" alt="Upgrading a sword at the forge"> | <img src="docs/img/wardrobe.jpg" alt="Choosing clothes for the hero"> |
| Parkour | Forge | Wardrobe |

| | |
|:---:|:---:|
| <img src="docs/img/open_sea.jpg" alt="Shells and turtles leading across the open sea to a glass dome"> | <img src="docs/img/secret.jpg" alt="The hero wearing a pharaoh headdress in a secret room"> |
| Open sea | Secret room |

| | |
|:---:|:---:|
| <img src="docs/img/survival.jpg" alt="A dragon falling on a moor at night"> | <img src="docs/img/skills.jpg" alt="The skill map with its four paths"> |
| Survival | Skill map |

## Play

There is no packaged build yet, so you need [Godot 4.8](https://godotengine.org/download).

```bash
git clone https://github.com/Marcelfedz/bonkblade.git
cd bonkblade
godot --headless --import   # first time only
godot --path .
```

The interface is in Spanish for now. A tutorial teaches the controls on your first game.

| Action | Keyboard and mouse | Gamepad (untested) |
|---|---|---|
| Move / look | WASD / mouse | Sticks |
| Attack | Left click | X |
| Jump, double jump | Space | A |
| Dodge | Shift, or double-tap a direction | B |
| Charge the special | F or right click | Y |
| Skill | R | Stick click |
| Skill map | H | |
| Change weapon | 1, 2, 3, 4 or Q | LB / RB |
| Forge and bell | E | D-pad up |
| Pause | Esc | Start |

## How it is made

Almost everything is generated by code. Islands, castle, funfair, mine, weapons and bosses are Python scripts driving Blender; every sound and all the music are synthesised with NumPy. The sword trail is measured from the attack animation itself, so it always matches the blade.

A bot plays the game to check that it can be finished: it fights the bosses, climbs to every chest and completes the tutorial.

What changed in each version: [changelog](CHANGELOG.md).

Developer notes (in Spanish): [guide](docs/DESARROLLO.md) and [roadmap](docs/ROADMAP.md).

## Credits

- Hero and skeleton characters: [KayKit](https://kaylousberg.com) Adventurers and Skeletons by Kay Lousberg (CC0).
- Fonts: Bowlby One and Karla (SIL Open Font License, texts in [`ui/`](ui)).
- Engine: [Godot](https://godotengine.org) (MIT).
- Everything else is original.

© 2026 [Marcelfedz](https://github.com/Marcelfedz). The code is public to read and learn from; no licence to reuse or redistribute it is granted.
