class_name Choices
## The people and guns the player can choose from. Change or add entries here.

## "hat" is a node under Model/Hats in hero.tscn, and "extra" one under Model/Extras.
const HEROES: Array[Dictionary] = [
	{
		"name": "Mika", "about": "Always the first one out in the snow",
		"hat": "Pom", "extra": "", "width": 1.0,
		"coat": Color(0.78, 0.16, 0.13), "hat_color": Color(0.78, 0.16, 0.13), "scarf": Color(0.95, 0.66, 0.2),
		"skin": Color(0.93, 0.72, 0.58), "hair": Color(0.36, 0.2, 0.11), "trousers": Color(0.13, 0.16, 0.24),
	},
	{
		"name": "Bruno", "about": "A woodcutter who knows every tree",
		"hat": "EarFlaps", "extra": "Beard", "width": 1.14,
		"coat": Color(0.13, 0.36, 0.24), "hat_color": Color(0.4, 0.25, 0.15), "scarf": Color(0.8, 0.22, 0.16),
		"skin": Color(0.87, 0.64, 0.5), "hair": Color(0.5, 0.24, 0.1), "trousers": Color(0.27, 0.19, 0.14),
	},
	{
		"name": "Suri", "about": "An explorer from the far mountains",
		"hat": "Hood", "extra": "", "width": 0.96,
		"coat": Color(0.45, 0.2, 0.56), "hat_color": Color(0.45, 0.2, 0.56), "scarf": Color(0.98, 0.52, 0.62),
		"skin": Color(0.6, 0.39, 0.27), "hair": Color(0.07, 0.05, 0.05), "trousers": Color(0.18, 0.15, 0.28),
	},
	{
		"name": "Leo", "about": "A snowboarder who took a wrong turn",
		"hat": "Beanie", "extra": "Goggles", "width": 0.94,
		"coat": Color(0.95, 0.5, 0.1), "hat_color": Color(0.1, 0.42, 0.46), "scarf": Color(0.1, 0.42, 0.46),
		"skin": Color(0.36, 0.22, 0.15), "hair": Color(0.05, 0.04, 0.04), "trousers": Color(0.2, 0.22, 0.25),
	},
]

## "speed" is in metres per second, "reach" in metres, and "size" is how close
## the wind must pass to blow a snowman away. "node" is under Model/Gun in hero.tscn,
## "length" is how far the front end is from the hand, and "sound" is in sounds.gd.
const GUNS: Array[Dictionary] = [
	{"name": "Classic", "about": "Good at everything", "node": "Classic", "sound": "blow_classic", "length": 0.88, "speed": 34.0, "reach": 42.0, "size": 1.25},
	{"name": "Long Pipe", "about": "Very fast and far, but you must aim well", "node": "LongPipe", "sound": "blow_long_pipe", "length": 1.24, "speed": 62.0, "reach": 65.0, "size": 0.85},
	{"name": "Wide Horn", "about": "Hard to miss, but only works up close", "node": "WideHorn", "sound": "blow_wide_horn", "length": 0.82, "speed": 26.0, "reach": 15.0, "size": 2.1},
]
