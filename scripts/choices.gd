class_name Choices
## The Santas and guns the player can choose from. Change or add entries here.

## "style" is one of the looks that santa.gd can build.
const HEROES: Array[Dictionary] = [
	{"name": "Neon Nick", "about": "Red velvet, wild curls and glowing goggles", "style": "neon"},
	{"name": "Silver Klaus", "about": "Silver silk, with a teddy bear in the sack", "style": "silver"},
	{"name": "King Noel", "about": "Midnight velvet and a royal crown", "style": "royal"},
	{"name": "Forest Nils", "about": "Deep green wool, braids and an old lantern", "style": "forest"},
]

## "speed" is in metres per second, "reach" in metres, and "size" is how close
## the wind must pass to blow a snowman away. "node" is under Model/Gun in hero.tscn,
## "length" is how far the front end is from the hand, and "sound" is in sounds.gd.
const GUNS: Array[Dictionary] = [
	{"name": "Classic", "about": "Good at everything", "node": "Classic", "sound": "blow_classic", "length": 0.88, "speed": 34.0, "reach": 42.0, "size": 1.25},
	{"name": "Long Pipe", "about": "Very fast and far, but you must aim well", "node": "LongPipe", "sound": "blow_long_pipe", "length": 1.24, "speed": 62.0, "reach": 65.0, "size": 0.85},
	{"name": "Wide Horn", "about": "Hard to miss, but only works up close", "node": "WideHorn", "sound": "blow_wide_horn", "length": 0.82, "speed": 26.0, "reach": 15.0, "size": 2.1},
]
