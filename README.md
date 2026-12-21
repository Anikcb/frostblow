# Frostblow

A simple 3D survival game made in [Godot](https://godotengine.org). You are alone in a frozen forest, and snowmen keep rising out of the snow. If one touches you, you freeze.

![The hero blowing away a snowman in the snowy forest](docs/screenshot.png)

## Download and play

[![Total downloads](https://img.shields.io/github/downloads/Anikcb/frostblow/total?label=downloads&color=3aa0e8)](https://github.com/Anikcb/frostblow/releases)

| System | Download | How to install |
|---|---|---|
| Windows (64-bit) | [Frostblow-Windows.zip](https://github.com/Anikcb/frostblow/releases/latest/download/Frostblow-Windows.zip) | Unzip it and double-click `Frostblow.exe` |
| Mac (macOS 11 or newer) | [Frostblow-Mac.dmg](https://github.com/Anikcb/frostblow/releases/latest/download/Frostblow-Mac.dmg) | Open it and drag Frostblow to Applications |

You do not need Godot to play. The app is not signed with a paid certificate, so the first time you open it your computer shows a warning:

- **Windows:** click **More info**, then **Run anyway**.
- **Mac:** try to open Frostblow once, then go to **System Settings > Privacy & Security** and click **Open Anyway**.

The Windows version has not been tested on a real PC yet. If something does not work, please [open an issue](https://github.com/Anikcb/frostblow/issues).

### What's new in 1.1.0

- Four new heroes: Neon Nick, Silver Klaus, King Noel and Forest Nils, with fluffy fur, velvet coats and shiny details
- A new selection screen with picture cards for every Santa and gun

## Choose your hero and gun

Before you play, pick one of four Santas on the left and one of three blow guns on the right. Click a card, or use A / D for the Santa and W / S for the gun. Your Santa stands on a rotating stage, and you can drag to turn it by hand. The Santas only look different, but each gun blows differently and has its own sound.

![The four Santas in the snowy forest](docs/santas.png)

| Santa | Look |
|---|---|
| Neon Nick | Red velvet, wild curls and glowing goggles |
| Silver Klaus | Silver silk, with a teddy bear in the sack |
| King Noel | Midnight velvet and a royal crown |
| Forest Nils | Deep green wool, braids and an old lantern |

![The selection screen, with Santa cards on the left, gun cards on the right and the chosen Santa on a rotating stage](docs/choose.png)

| Gun | Best for |
|---|---|
| Classic | Good at everything |
| Long Pipe | Very fast and far, but you must aim well |
| Wide Horn | Hard to miss, but only works up close |

You can change both after you freeze or clear a level.

## How to play

- Your **blow gun** blows away one snowman per shot, then needs 2 to 3 seconds to recharge.
- Survive until the timer ends to get the **Ultimate Blow Gun**. It blows away every snowman at once and clears the level.
- Level 1 lasts 2 minutes, level 2 lasts 2.5 minutes, and later levels last 3. Each level brings more snowmen, and they get faster.
- Frost on the edges of the screen means a snowman is close. Listen for footsteps behind you.

| Action | Keys |
|---|---|
| Move | W A S D (up and down arrows also walk) |
| Look | Mouse, or left and right arrows |
| Blow | Left click or Space |
| Ultimate | Q or right-click |
| Pause and free the pointer | P or Esc |

## Run it from the source code

You need Godot 4.8 or newer.

1. Download or clone this repository.
2. Open Godot, choose **Import**, and select `project.godot`.
3. Press **F5** (**Cmd+B** on a Mac) to play.

To build the download files yourself on a Mac, install the export templates in Godot and run `zsh tools/build_downloads.sh`.

## Tech stack

| Part | Used for |
|---|---|
| [Godot 4.8](https://godotengine.org) | The game engine: 3D graphics, physics, sound, particles and menus |
| GDScript | All the game code, in 16 small scripts |
| Godot shading language | Four shaders: fluffy fur, velvet with woven patterns, snow on the branches, and frost on the screen edges |
| Python 3 | Creates the sound effects, using only the standard library |
| Git and GitHub | Version history, with a commit for each feature or fix |

The game uses Godot's Forward+ renderer. It has no plugins, and no downloaded models, textures or sounds.

## How it was built

Almost everything you see and hear is made from simple shapes, math or code:

- **Forest:** the hills come from a noise function. Each tree starts as a trunk that keeps splitting into smaller branches, which gives 7 tree shapes that are placed at random. A shader puts snow on every surface that faces the sky.
- **Santas:** their coats, beards, hats and boots are smooth shapes that the code draws from curves. The fur is the same shape drawn 32 times, each time a little bigger and with only small dots left, so the dots look like hairs.
- **Selection screen:** the pictures on the cards are taken from the real 3D models when the game starts, so they always match.
- **Snowmen and guns:** they are put together from spheres, cylinders, capsules, boxes and rings.
- **Snowmen:** they rise from the snow 12 to 26 metres away and walk straight at the hero. When a tree or another snowman blocks the way, they step to the side.
- **Blow gun:** each shot is a moving ring of wind. It stops at the first snowman, tree or bit of ground it meets. Speed, reach and width are different for each gun.
- **Ultimate Blow Gun:** a wall of wind grows out from the hero and blows away every snowman it passes.
- **Levels:** each level makes the snowmen faster, more frequent and more numerous, up to a limit so that high levels can still be won.
- **Sounds:** a Python script builds every sound from noise and pure tones, then adds a soft echo to the gun shots. Snowman sounds come from the snowman's direction.

### Project layout

| Path | What is inside |
|---|---|
| `scenes/` | The main scene, hero, snowman, guns and selection stage |
| `scripts/game.gd` | The rules: levels, timer, winning and freezing |
| `scripts/world.gd` | The ground and the trees |
| `scripts/hero.gd`, `scripts/snowman.gd` | How the hero and the snowmen move and act |
| `scripts/santa.gd`, `scripts/shape.gd` | The four Santas, and the tool that draws smooth shapes |
| `scripts/gust.gd`, `scripts/shockwave.gd` | The normal shot and the ultimate blast |
| `scripts/choices.gd` | The list of heroes and guns |
| `scripts/chooser.gd`, `scripts/portrait.gd` | The selection screen, and the pictures on its cards |
| `scripts/hud.gd` | The timer, menus and messages |
| `scripts/controls.gd` | All keys and mouse buttons |
| `shaders/` | Fur, velvet, snow on the trees and frost on the screen |
| `sounds/`, `tools/make_sounds.py` | The sound files and the script that creates them |

## Change the game

- **Difficulty:** open `scenes/main.tscn` and click **Main**. Level times, recharge time, and snowman speed and numbers are in the Inspector.
- **Heroes and guns:** edit the lists in `scripts/choices.gd`. The Santas are built in `scripts/santa.gd`, and the gun shapes are in `scenes/guns`.
- **Forest:** open `scenes/main.tscn` and click **World** to change the number of trees, the hills or the forest layout.
- **Sounds:** replace a file in `sounds`, or edit `tools/make_sounds.py` and run `python3 tools/make_sounds.py`.
