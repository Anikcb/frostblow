# Frostblow

A simple 3D survival game made in [Godot](https://godotengine.org). You are alone in a frozen forest, and snowmen keep rising out of the snow. If one touches you, you freeze.

![The hero blowing away a snowman in the snowy forest](docs/screenshot.png)

## Choose your hero and gun

Before you play, pick one of four people (Mika, Bruno, Suri or Leo) and one of three blow guns. The hero stands on a rotating stage, and you can drag to turn the view by hand. The people only look different, but each gun blows differently and has its own sound.

![The selection screen, with a hero holding a blow gun](docs/choose.png)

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

## Run the game

You need Godot 4.8 or newer.

1. Download or clone this repository.
2. Open Godot, choose **Import**, and select `project.godot`.
3. Press **F5** (**Cmd+B** on a Mac) to play.

## Change the game

- **Difficulty:** open `scenes/main.tscn` and click **Main**. Level times, recharge time, and snowman speed and numbers are in the Inspector.
- **Heroes and guns:** edit the lists in `scripts/choices.gd`. The 3D shapes are in `scenes/hero.tscn` and `scenes/guns`.
- **Forest:** click **World** in the same scene to change the number of trees, the hills or the forest layout.
- **Sounds:** replace a file in `sounds`, or edit `tools/make_sounds.py` and run `python3 tools/make_sounds.py`.
