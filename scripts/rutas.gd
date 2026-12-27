class_name Rutas
extends Node3D
## What happens between fights: the long climb to the key, the parkour to the boss, secret routes, chests, relics, jars and the hidden duck.
## A route is walked like a turtle: [piece, distance, turn in degrees, height gained, options], every step measured from the one before.
## Options: cp checkpoint · cae falls · mov/per moves (x ahead, z aside) · rit blinks (phase) · orb [radius, n, seconds] · barre sweeping arm · trampa pendulum
## dardos [phase] a volley crosses the step at knee height: jump it
## chorro [phase] lava jet through the step · boton [group, seconds] switches on the steps with g · rama index it branches from · abs forward/side/height in the starting frame · w point of the world · hito [model, ahead, aside, up, turn]
const PIEZA := {"s": 1.15, "m": 1.6, "l": 2.3, "xl": 3.5, "va": 2.2, "viga": 0.45, "bote": 1.2, "vuelta": 1.5, "cab": 1.5}      # walkable radius
const TEMA := ["isla", "cas", "fer", "min", "pir", "mar"]
const CAPA := 1 << 8      # solid only for a hero on a route
const RIT := 4.4          # blinking steps: seconds per cycle and share of it they are there
const HAY := 0.66
const LLAVE := [
	[["m", 3.6, 0, 0.5], ["s", 6.3, 14, 1.2], ["s", 6.6, -34, 1.1, {"mov": Vector3(0, 0, 2.2), "per": 4.6}], ["m", 6.6, 20, 0.9, {"cp": 1}], ["s", 6.5, 32, 1.0, {"cae": 1}], ["s", 6.5, -44, 1.0, {"cae": 1}],
	["viga", 7.4, 14, 0.5, {"trampa": 1}], ["viga", 7.6, 0, 0.5, {"trampa": 1}], ["m", 6.6, 24, 0.6, {"cp": 1}], ["s", 10.6, -18, 0.6, {"orb": [4.2, 3, 9.0]}], ["m", 10.6, 0, 0.8, {"cp": 1}], ["bote", 6.0, -24, 0.2],
	["l", 6.2, 12, 4.6, {"cp": 1}],
	["s", 5.5, 0, 1.6, {"hito": ["arbol", -2.75, 8.46, -1.6, 0]}], ["s", 5.5, 36, 1.6, {"cae": 1}], ["s", 5.5, 36, 1.6], ["s", 5.5, 36, 1.6, {"mov": Vector3(0, 0.8, 0), "per": 3.6}], ["m", 5.5, 36, 1.6, {"cp": 1}], ["s", 5.5, 36, 1.6, {"rit": 0.0}], ["s", 5.5, 36, 1.6, {"rit": 0.5}], ["s", 5.5, 36, 1.6, {"rit": 0.0}],
	["m", 5.5, 36, 1.6, {"cp": 1}], ["s", 5.5, 36, 1.6, {"cae": 1}], ["s", 5.5, 36, 1.6, {"cae": 1}], ["s", 5.5, 36, 1.6, {"cae": 1}], ["l", 5.8, 36, 1.5, {"llave": 1, "cp": 1}],
	["s", 7.4, -95, 0.8, {"rama": 21}], ["s", 7.6, 20, 0.8, {"mov": Vector3(0, 0, 2.4), "per": 4.2}], ["m", 7.4, -20, 0.6, {"cp": 1, "boton": [1, 8.5]}], ["s", 7.4, 40, 0.9, {"g": 1}], ["s", 7.4, -50, 0.9, {"g": 1}], ["s", 7.4, -40, 0.9, {"g": 1}], ["s", 7.4, 45, 0.9, {"g": 1}], ["s", 7.4, 30, 0.8, {"cae": 1}], ["l", 7.6, 0, 0.6, {"cofre": 1, "cp": 1}]],
	[["s", -2.2, 2.6, 1.1, {"abs": 1}], ["s", -2.0, 6.2, 2.4, {"abs": 1}], ["m", -2.0, 10.2, 3.7, {"abs": 1, "cp": 1}], ["s", -1.4, 13.6, 5.3, {"abs": 1, "mov": Vector3(0, 0.5, 0), "per": 4.0}], ["m", 1.6, 10.6, 7.8, {"abs": 1, "cp": 1}],
	["s", 6.5, -20, 0.8, {"cae": 1}], ["viga", 7.4, 10, 0.4, {"trampa": 1}], ["viga", 7.6, 0, 0.4, {"trampa": 1}], ["m", 6.6, 25, 0.5, {"cp": 1}], ["s", 6.5, -45, 1.0, {"rit": 0.0}], ["s", 6.5, 0, 1.0, {"rit": 0.5}], ["s", 6.5, 45, 1.0, {"rit": 0.0}], ["l", 7.0, -20, 0.5, {"cp": 1}],
	["va", 14.6, 0, 0.5, {"mov": Vector3(8.0, 0, 0), "per": 9.5}], ["xl", 15.8, 0, 0.5, {"barre": 1.35}], ["l", 8.6, 0, 0.4, {"cp": 1}],
	["s", 5.5, 0, 1.6, {"hito": ["reloj", -2.75, 8.46, -1.6, 0]}], ["s", 5.5, 36, 1.6, {"cae": 1}], ["s", 5.5, 36, 1.6, {"cae": 1}], ["m", 5.5, 36, 1.6, {"cp": 1}], ["s", 5.5, 36, 1.6, {"mov": Vector3(1.0, 0, 0), "per": 3.6}], ["s", 5.5, 36, 1.6, {"rit": 0.0}], ["s", 5.5, 36, 1.6, {"rit": 0.5}], ["m", 5.5, 36, 1.6, {"cp": 1}],
	["s", 5.5, 36, 1.6, {"cae": 1}], ["s", 5.5, 36, 1.6, {"cae": 1}], ["s", 5.5, 36, 1.6, {"rit": 0.0}], ["s", 5.5, 36, 1.6, {"rit": 0.5}], ["s", 5.5, 36, 1.6, {"rit": 0.0}], ["m", 5.5, 36, 1.6, {"cp": 1}], ["s", 5.5, 36, 1.6, {"cae": 1}], ["l", 5.8, 36, 1.5, {"llave": 1, "cp": 1}],
	["s", 7.4, -95, 0.8, {"rama": 23}], ["s", 10.8, 10, 0.5, {"orb": [4.4, 2, 7.5]}], ["m", 10.8, -20, 0.8, {"cp": 1, "boton": [1, 8.5]}], ["s", 7.4, -45, 1.0, {"g": 1}], ["s", 7.4, 45, 1.0, {"g": 1}], ["s", 7.4, 45, 1.0, {"g": 1}], ["s", 7.4, -45, 1.0, {"g": 1}], ["viga", 8.0, 0, 0.6, {"trampa": 1}], ["l", 8.4, 0, 0.6, {"cofre": 1, "cp": 1}]],
	[["m", 3.6, 0, 1.3], ["s", 6.3, 26, 1.0], ["s", 6.6, -44, 1.0, {"cae": 1}], ["bote", 6.2, 0, 0.0], ["m", 6.4, 32, 4.4, {"cp": 1}], ["viga", 7.6, -26, 0.2, {"trampa": 1}], ["viga", 7.6, 0, 0.2, {"trampa": 1}], ["m", 6.8, 22, 0.3, {"cp": 1}],
	["s", 6.5, -40, 0.3, {"rit": 0.0}], ["s", 6.5, 0, 0.3, {"rit": 0.5}], ["s", 6.5, 40, 0.3, {"rit": 0.0}], ["xl", 8.4, 10, 0.2, {"barre": 1.4}], ["l", 8.6, -10, 0.2, {"cp": 1, "ancla": Vector3(-72.4, 8.4, -13.4)}],
	["cab", 0, 0, 0, {"cab": 0, "w": Vector3(-78, 8.0, -13.4)}], ["l", 0, 0, 0, {"w": Vector3(-72.0, 31.4, 0.0), "llave": 1, "cp": 1}],
	["s", 7.4, 0, -1.2, {"rama": 14, "rumbo": 75.0, "mov": Vector3(0, 0, 2.2), "per": 4.0}], ["s", 7.4, -25, -1.0, {"rit": 0.0}], ["s", 7.4, 0, -1.0, {"rit": 0.5}], ["m", 7.4, 40, -1.0, {"cp": 1, "boton": [1, 8.5]}], ["s", 7.4, -45, 0.6, {"g": 1}], ["s", 7.4, 50, 0.6, {"g": 1}], ["s", 7.4, 40, 0.6, {"g": 1}], ["s", 7.4, -40, 0.6, {"g": 1}], ["l", 7.8, 0, 0.5, {"cofre": 1, "cp": 1}]], [], [], []]
const PARKOUR := [
	[["m", 3.6, 0, 0.4], ["s", 6.5, 38, 1.0], ["s", 6.5, -62, 1.0, {"rit": 0.0}], ["s", 6.5, -8, 0.8, {"rit": 0.5}], ["l", 7.0, 58, 0.8, {"cp": 1}], ["viga", 7.8, 14, 0.5, {"trampa": 1}], ["viga", 7.8, 0, 0.5, {"trampa": 1}], ["m", 6.8, -60, 0.8, {"cp": 1}],
	["va", 15.4, 10, 0.6, {"mov": Vector3(8.5, 0, 0), "per": 9.5}], ["l", 15.4, 0, 1.0, {"cp": 1}], ["s", 7.0, 62, 1.3, {"cae": 1}], ["s", 6.5, -50, 1.3, {"cae": 1}], ["m", 6.8, -50, 1.3, {"cp": 1}], ["xl", 8.6, 50, 0.8, {"barre": 1.4, "hito": ["aro_isla", -3.0, 0, 2.6, 0]}], ["m", 8.0, 20, 0.9, {"cp": 1}],
	["s", 10.6, -40, 0.6, {"orb": [4.2, 3, 8.0]}], ["m", 10.6, 0, 0.9, {"cp": 1}], ["bote", 6.0, 46, 0.2], ["s", 5.8, -46, 5.0], ["s", 6.6, -46, 1.0, {"mov": Vector3(0, 0, 2.4), "per": 4.2}], ["s", 6.6, 44, 1.0, {"mov": Vector3(0, 0, 2.4), "per": 3.6}], ["viga", 7.4, 0, 0.4, {"trampa": 1}], ["m", 7.0, 0, 0.5, {"cp": 1}],
	["s", 6.5, 48, 1.0, {"rit": 0.0}], ["s", 6.5, -60, 1.0, {"rit": 0.5}], ["s", 6.5, -30, 1.0, {"rit": 0.0}], ["l", 7.0, 42, 0.5, {"cp": 1, "fin": 1}],
	["s", 7.4, 85, 0.9, {"rama": 14}], ["s", 7.4, -30, 0.9, {"mov": Vector3(1.6, 0, 0), "per": 3.8}], ["m", 7.4, 0, 0.6, {"cp": 1, "boton": [2, 9.0]}], ["s", 7.4, 50, 1.1, {"g": 2}], ["s", 7.4, -50, 1.1, {"g": 2}], ["s", 7.4, -50, 1.1, {"g": 2}], ["s", 7.4, 50, 1.1, {"g": 2}], ["s", 7.4, 0, 1.0, {"cae": 1}], ["l", 7.8, 0, 0.6, {"cofre": 3, "cp": 1}],
	["s", 6.4, 165, -3.4, {"rama": 9}], ["m", 6.6, -50, -2.2, {"pato": 1}]],
	[["m", 3.6, 0, 0.3], ["s", 6.3, 36, 1.2], ["s", 6.5, -68, 1.2, {"rit": 0.0}], ["s", 6.5, 0, 1.2, {"rit": 0.5}], ["l", 7.0, 66, 0.8, {"cp": 1}], ["viga", 7.8, 14, 0.5, {"trampa": 1}], ["viga", 7.8, 0, 0.5, {"trampa": 1}], ["m", 6.8, -96, 0.8, {"cp": 1}],
	["s", 10.6, 0, 0.8, {"orb": [4.2, 3, 8.0]}], ["m", 10.6, 0, 1.0, {"cp": 1}], ["bote", 6.0, 90, 0.2], ["s", 5.8, 0, 5.0], ["s", 6.5, -30, 1.1, {"cae": 1}], ["m", 6.8, -50, 1.1, {"cp": 1}], ["xl", 8.6, 30, 0.6, {"barre": 1.5, "hito": ["aro_cas", 0, 0, -1.0, 0]}], ["m", 8.0, 0, 0.6, {"cp": 1}],
	["va", 15.4, 0, 0.8, {"mov": Vector3(8.5, 0, 0), "per": 9.0}], ["m", 14.8, 0, 0.8, {"cp": 1}], ["s", 6.6, 56, 1.2, {"mov": Vector3(0, 0, 2.2), "per": 3.8}], ["s", 6.6, -100, 1.2, {"cae": 1}], ["s", 6.6, 0, 1.2, {"rit": 0.0}], ["s", 6.6, 90, 1.2, {"rit": 0.5}], ["l", 7.0, -46, 0.5, {"cp": 1, "fin": 1}],
	["s", 7.4, -85, 0.9, {"rama": 9}], ["viga", 8.0, 20, 0.6, {"trampa": 1}], ["m", 8.0, 0, 0.6, {"cp": 1, "boton": [2, 9.0]}], ["s", 7.4, -50, 1.1, {"g": 2}], ["s", 7.4, 50, 1.1, {"g": 2}], ["s", 7.4, 50, 1.1, {"g": 2}], ["s", 7.4, -50, 1.1, {"g": 2}], ["s", 7.4, 0, 0.8, {"mov": Vector3(0, 1.2, 0), "per": 3.4}], ["l", 7.8, 0, 0.6, {"cofre": 3, "cp": 1}],
	["s", 6.6, 110, -3.2, {"rama": 15}], ["m", 6.6, 20, -2.2, {"pato": 1}]],
	[["m", 3.6, 0, 1.4], ["s", 6.4, 0, 1.2], ["s", 6.5, -30, 1.2, {"cae": 1}], ["s", 6.5, 34, 1.2, {"cae": 1}], ["l", 7.0, 0, 0.9, {"cp": 1}], ["xl", 9.2, 26, 0.6, {"barre": 1.4}], ["m", 8.2, -20, 0.5, {"cp": 1}], ["viga", 7.4, -40, 0.6, {"trampa": 1}], ["viga", 7.8, 0, 0.6, {"trampa": 1}], ["m", 6.8, 30, 0.5, {"cp": 1}],
	["bote", 6.2, 40, -0.6], ["bote", 8.4, -40, 1.0], ["l", 6.8, 0, 3.6, {"cp": 1, "hito": ["aro_fer", -3.4, 0, 1.5, 0]}], ["s", 10.8, 0, 0.0, {"orb": [4.4, 3, 7.5]}], ["m", 10.8, 0, -0.4, {"cp": 1}],
	["s", 6.6, 40, -1.0, {"rit": 0.0}], ["s", 6.6, -70, -1.2, {"rit": 0.5}], ["m", 6.8, 30, -0.6, {"cp": 1}], ["va", 15.4, 10, -1.4, {"mov": Vector3(8.5, 0, 0), "per": 8.5}], ["xl", 16.2, 0, -1.4, {"barre": -1.6}], ["s", 8.0, 30, -1.8, {"cae": 1}], ["s", 6.5, -50, -1.8, {"cae": 1}], ["l", 7.0, 20, -1.6, {"cp": 1, "fin": 1}],
	["s", 7.4, 85, 0.9, {"rama": 12}], ["s", 7.4, -30, 0.9, {"mov": Vector3(0, 1.4, 0), "per": 3.4}], ["m", 7.4, 0, 0.6, {"cp": 1, "boton": [2, 9.0]}], ["s", 7.4, 50, 1.1, {"g": 2}], ["s", 7.4, -50, 1.1, {"g": 2}], ["s", 7.4, -50, 1.1, {"g": 2}], ["s", 7.4, 50, 1.1, {"g": 2}], ["s", 7.4, 0, 1.0, {"cae": 1}], ["l", 7.8, 0, 0.6, {"cofre": 3, "cp": 1}],
	["s", 6.4, 165, -3.0, {"rama": 9}], ["m", 6.6, -50, -1.4, {"pato": 1}]],
	[["m", 3.6, 0, 0.2], ["s", 6.4, 30, 0.9], ["s", 6.5, -56, 0.9, {"cae": 1}], ["l", 7.0, 26, 0.6, {"cp": 1}], ["va", 15.4, 0, 0.5, {"mov": Vector3(8.5, 0, 0), "per": 9.0}], ["l", 15.4, 0, 0.6, {"cp": 1, "hito": ["aro_min", -3.2, 0, 1.6, 0]}],
	["m", 7.0, 44, 0.7, {"chorro": 0.0}], ["m", 7.0, -66, 0.7, {"chorro": 0.5}], ["m", 7.0, 40, 0.7, {"chorro": 0.0}], ["l", 7.2, -18, 0.6, {"cp": 1}], ["s", 10.8, 0, 0.4, {"orb": [4.2, 3, 8.0]}], ["m", 10.8, 0, 0.6, {"cp": 1}], ["viga", 7.6, -34, 0.5, {"trampa": 1}], ["viga", 7.8, 0, 0.5, {"trampa": 1}], ["m", 6.8, 40, 0.5, {"cp": 1}],
	["va", 15.4, 0, 0.8, {"mov": Vector3(8.5, 0, 0), "per": 8.0}], ["xl", 15.8, 0, 0.6, {"barre": 1.35, "cp": 1}], ["m", 8.0, 0, 0.5, {"cp": 1}], ["s", 6.5, -46, 0.9, {"rit": 0.0}], ["s", 6.5, 56, 0.9, {"rit": 0.5}], ["m", 6.6, 20, 0.8, {"chorro": 0.3}], ["s", 6.5, -40, 0.9, {"cae": 1}], ["l", 7.0, 20, 0.5, {"cp": 1, "fin": 1}],
	["m", 0, 0, 0, {"rama": 11, "rumbo": 90.0, "w": Vector3(83.4, -5.8, -217.3), "chorro": 0.5}], ["m", 0, 0, 0, {"w": Vector3(89.0, -5.2, -223.3), "cp": 1, "boton": [2, 8.5]}], ["s", 0, 0, 0, {"w": Vector3(93.6, -4.8, -229.0), "g": 2}], ["s", 0, 0, 0, {"w": Vector3(98.0, -4.4, -223.5), "g": 2}], ["l", 0, 0, 0, {"w": Vector3(112.0, -4.14, -223.5), "cofre": 3, "cp": 1}],
	["s", 6.4, -125, -3.2, {"rama": 5}], ["m", 6.6, -30, -2.0, {"pato": 1}]],
	[["m", 3.6, 0, 0.2], ["m", 6.6, -34, 0.6, {"dardos": 0.0}], ["m", 6.8, 60, 0.6, {"dardos": 0.5}], ["l", 7.0, -28, 0.5, {"cp": 1}], ["va", 15.4, 0, 0.7, {"mov": Vector3(8.5, 0, 0), "per": 9.0}], ["l", 15.4, 0, 0.5, {"cp": 1, "hito": ["aro_pir", -3.4, 0, 1.2, 0]}],
	["s", 6.6, 50, 0.9, {"cae": 1}], ["s", 6.5, -50, 0.9, {"cae": 1}], ["s", 6.5, -50, 0.9, {"cae": 1}], ["m", 6.8, 50, 0.6, {"cp": 1}], ["xl", 8.8, 0, 0.3, {"barre": 1.5, "dardos": 0.2}], ["m", 8.2, 0, 0.4, {"cp": 1}], ["viga", 7.6, 36, 0.4, {"trampa": 1}], ["viga", 7.8, 0, 0.4, {"trampa": 1}], ["m", 6.8, -40, 0.4, {"cp": 1}],
	["s", 10.8, 0, 0.5, {"orb": [4.2, 3, 7.5]}], ["m", 10.8, 0, 0.5, {"cp": 1}], ["bote", 6.2, 40, -0.4], ["s", 6.0, -40, 4.6, {"mov": Vector3(0, 0, 2.2), "per": 4.0}], ["m", 6.8, -36, 0.3, {"dardos": 0.0}], ["m", 6.8, 50, 0.3, {"dardos": 0.4}], ["m", 6.8, -30, 0.3, {"cp": 1}],
	["s", 6.5, 46, 0.6, {"rit": 0.0}], ["s", 6.5, -56, 0.6, {"rit": 0.5}], ["s", 6.5, 0, 0.6, {"rit": 0.0}], ["l", 7.0, 40, 0.4, {"cp": 1, "fin": 1}],
	["s", 7.4, -90, 0.9, {"rama": 9}], ["s", 7.4, 30, 0.9, {"mov": Vector3(0, 1.2, 0), "per": 3.4}], ["m", 7.4, 0, 0.6, {"cp": 1, "boton": [2, 9.0]}], ["s", 7.4, -50, 1.0, {"g": 2}], ["s", 7.4, 50, 1.0, {"g": 2}], ["s", 7.4, 50, 1.0, {"g": 2}], ["s", 7.4, -50, 1.0, {"g": 2}], ["l", 7.8, 0, 0.6, {"cofre": 3, "cp": 1}],
	["va", 14.6, 95, -0.6, {"rama": 16, "mov": Vector3(7.6, 0, 0), "per": 8.0}], ["m", 14.6, 0, 0.6, {"cp": 1}], ["m", 6.8, -40, 0.7, {"dardos": 0.0}], ["m", 6.8, 40, 0.7, {"dardos": 0.5}], ["s", 6.6, 40, 1.0, {"cae": 1}], ["s", 6.6, -40, 1.0, {"cae": 1}], ["l", 7.6, 0, 0.6, {"cofre": 2, "cp": 1}],
	["s", 6.4, -115, -3.2, {"rama": 5}], ["m", 6.6, -20, -2.0, {"pato": 1}]],
	# Out in the open sea a jump lasts almost twice as long.
	[["m", 4.4, 0, 0.6], ["s", 9.6, -30, 1.6], ["s", 10.0, 54, 1.6, {"cae": 1}], ["l", 10.0, -28, 1.2, {"cp": 1}], ["bote", 9.0, 30, 0.4], ["m", 9.6, 0, 9.0, {"cp": 1}], ["va", 18.0, -20, 0.4, {"mov": Vector3(9.0, 0, 0), "per": 9.5}], ["l", 18.6, 0, 0.6, {"cp": 1, "hito": ["aro_mar", -4.4, 0, 2.4, 0]}],
	["s", 10.2, 44, 1.4, {"rit": 0.0}], ["s", 10.2, -60, 1.4, {"rit": 0.5}], ["s", 10.2, 0, 1.4, {"rit": 0.0}], ["m", 10.0, 44, 1.0, {"cp": 1}], ["viga", 9.6, -30, 0.4, {"trampa": 1}], ["viga", 9.6, 0, 0.4, {"trampa": 1}], ["m", 9.0, 20, 0.4, {"cp": 1}], ["s", 12.6, 0, 0.6, {"orb": [4.6, 3, 9.0]}], ["m", 12.6, 0, 0.6, {"cp": 1}],
	["bote", 9.0, -36, -0.6], ["bote", 11.0, 60, 4.0], ["l", 10.0, -24, 7.0, {"cp": 1}], ["xl", 12.0, 0, -0.6, {"barre": 1.3}], ["m", 11.0, 0, 0.6, {"cp": 1}], ["s", 10.4, 46, 1.6, {"mov": Vector3(0, 0, 2.6), "per": 4.6}], ["s", 10.4, -46, 1.6, {"mov": Vector3(0, 0, 2.6), "per": 4.0}], ["l", 10.6, 0, 1.0, {"cp": 1, "fin": 1}],
	["s", 10.4, 92, 1.6, {"rama": 11}], ["s", 10.4, -30, 1.6, {"mov": Vector3(0, 1.6, 0), "per": 3.8}], ["m", 10.4, 0, 0.8, {"cp": 1, "boton": [2, 11.0]}], ["s", 10.4, 50, 1.8, {"g": 2}], ["s", 10.4, -50, 1.8, {"g": 2}], ["s", 10.4, -50, 1.8, {"g": 2}], ["s", 10.4, 50, 1.8, {"g": 2}], ["l", 11.0, 0, 0.8, {"cofre": 3, "cp": 1}],
	["va", 17.6, -95, -1.0, {"rama": 16, "mov": Vector3(8.4, 0, 0), "per": 9.0}], ["m", 17.6, 0, 0.6, {"cp": 1}], ["bote", 9.4, 40, -0.4], ["s", 9.6, -40, 8.0, {"cae": 1}], ["s", 10.4, -40, 1.6, {"cae": 1}], ["s", 10.4, 40, 1.6, {"rit": 0.0}], ["l", 10.8, 0, 0.8, {"cofre": 2, "cp": 1}],
	["s", 9.4, 125, -4.4, {"rama": 5}], ["m", 9.6, 30, -3.0, {"pato": 1}]]]
const SECRETO := [
	[["m", 3.6, 0, 0.8], ["s", 7.0, 24, 1.2], ["s", 7.2, -40, 1.2, {"cae": 1}], ["bote", 6.6, 0, 0.2], ["m", 6.4, 40, 4.8, {"cp": 1}], ["s", 7.2, -50, 1.0, {"mov": Vector3(0, 0, 2.6), "per": 4.0}], ["viga", 8.0, 20, 0.4, {"trampa": 1}], ["m", 7.4, 30, 0.5, {"cp": 1, "boton": [3, 9.0]}], ["s", 7.2, -40, 1.1, {"g": 3}], ["s", 7.2, 40, 1.1, {"g": 3}], ["s", 7.2, 40, 1.1, {"g": 3}], ["s", 7.2, -40, 1.1, {"g": 3}], ["l", 7.6, 0, 0.6, {"cp": 1}],
	["s", 10.8, -10, 0.8, {"orb": [4.4, 2, 7.0]}], ["xl", 12.4, 0, 0.8, {"barre": 1.7}], ["s", 8.2, 20, 1.0, {"cae": 1}], ["s", 7.2, 40, 1.0, {"cae": 1}], ["l", 7.6, -40, 0.8, {"cofre": 2, "cp": 1}]],
	[["s", -11.2, -0.4, 1.3, {"abs": 1}], ["s", -11.0, -4.0, 2.6, {"abs": 1}], ["s", -11.0, -7.6, 3.9, {"abs": 1}], ["s", -10.8, -11.2, 5.3, {"abs": 1}], ["s", -9.6, -14.6, 6.7, {"abs": 1}], ["s", -6.0, -13.2, 7.7, {"abs": 1}], ["m", -2.6, -11.0, 8.1, {"abs": 1, "cp": 1}], ["s", 2.9, -11.6, 8.6, {"abs": 1, "mov": Vector3(1.0, 0, 0), "per": 4.2}], ["m", 7.6, -12.0, 9.2, {"abs": 1, "cp": 1}], ["s", 11.4, -7.6, 10.2, {"abs": 1}], ["m", 15.4, -3.6, 11.0, {"abs": 1, "cp": 1}],
	["s", 7.2, 20, 1.1, {"cae": 1}], ["s", 7.2, -40, 1.1, {"cae": 1}], ["s", 7.2, 10, 1.0, {"mov": Vector3(0, 0, 2.4), "per": 3.8}], ["m", 7.4, 10, 0.6, {"cp": 1, "boton": [3, 9.0]}], ["s", 7.2, 40, 1.1, {"g": 3}], ["s", 7.2, -40, 1.1, {"g": 3}], ["s", 7.2, -40, 1.1, {"g": 3}], ["s", 7.2, 40, 1.1, {"g": 3}], ["l", 7.6, 0, 0.6, {"cp": 1}],
	["viga", 8.0, 30, 0.4, {"trampa": 1}], ["viga", 7.8, 0, 0.4, {"trampa": 1}], ["s", 10.8, -20, 0.8, {"orb": [4.2, 2, 6.5]}], ["l", 11.4, 0, 1.0, {"cofre": 2, "cp": 1}]],
	[["m", 3.6, 0, 1.4], ["s", 7.0, -26, 1.2], ["s", 7.2, 44, 1.2, {"rit": 0.0}], ["s", 7.2, 10, 1.0, {"rit": 0.5}], ["m", 7.4, -40, 0.8, {"cp": 1}], ["bote", 6.6, 20, 0.2], ["bote", 8.4, -20, 1.0], ["l", 7.0, 20, 4.4, {"cp": 1, "boton": [3, 9.0]}], ["s", 7.2, 40, 0.8, {"g": 3}], ["s", 7.2, -40, 0.8, {"g": 3}], ["s", 7.2, -40, 0.8, {"g": 3}], ["s", 7.2, 40, 0.8, {"g": 3}], ["m", 7.4, 0, 0.5, {"cp": 1}],
	["xl", 9.6, 0, 0.4, {"barre": 1.8}], ["s", 11.8, 0, 0.5, {"orb": [4.4, 2, 6.5]}], ["s", 10.8, 20, 0.8, {"mov": Vector3(0, 1.2, 0), "per": 3.2}], ["l", 7.6, 0, 0.8, {"cofre": 2, "cp": 1}]], [], [], []]
const RELIQUIAS := {"1_1": "Cloud in a Jar", "1_2": "Star Compass", "1_3": "Sunbeetle", "1_4": "Captain Quack", "2_1": "Dragon Egg", "2_2": "King's Goblet", "2_3": "Grandma's Croquette", "2_4": "Sir Quackalot", "3_1": "Golden Ticket", "3_2": "Haunted Music Box", "3_3": "Admiral Teddy", "3_4": "Party Quack", "4_1": "Golden Pickaxe", "4_2": "Purple Geode", "4_3": "Lucky Boot", "4_4": "Digger Quack", "5_1": "Purrfect Idol", "5_2": "Third Eye", "5_3": "Royal Sleep Mask", "5_4": "Quackhamun", "6_1": "Pocket Trident", "6_2": "Ship in a Bottle", "6_3": "Pearl of Wisdom", "6_4": "Snorkel Quack"}
const PISTAS := {"1": "Lejos: una rama arriba del todo, camino de la llave", "2": "Una subida secreta sale de la segunda zona", "3": "Un desvío difícil en el camino del jefe", "4": "Camino del jefe, mira hacia abajo: hace cuac"}
const PISTAS4 := {"1": "Glimmer Gallery: hay una pared que suena a hueco", "2": "Lo guardan dos hermanas de ocho patas", "3": "Una de las cascadas de lava tapa algo", "4": "Lago de lava, mira hacia abajo: hace cuac"}
const PISTAS5 := {"1": "La guarda una gata con siete vidas", "2": "Pasada la gran rueda, coge la otra alfombra", "3": "Un desvío a la izquierda, a mitad del pozo", "4": "Corazón de la pirámide, mira hacia abajo: hace cuac"}
const PISTAS6 := {"1": "La esconde un cangrejo pirata", "2": "Pasadas las perlas que giran, sube a la otra tortuga", "3": "Un desvío a mitad de camino, donde las conchas parpadean", "4": "Mar abierto, mira hacia abajo: hace cuac"}
static func pista(m: int, k: int) -> String: return [PISTAS, PISTAS, PISTAS, PISTAS4, PISTAS5, PISTAS6][m][str(k)]
var juego
var mapa := 0
var plats: Array[Dictionary] = []
var botin: Array[Dictionary] = []      # coins, key, chests, jars, duck
var cp := Vector3.ZERO
var cp_i := -1
var en_ruta := false
var con_llave: Node3D
var candado: Node3D
var pozo := -999.0
var t := 0.0
var fuera := 0.0
var ruta_bot: Array[int] = []
var grupos := {}               # timed steps: group -> seconds left
var bajo := INF                # lowest step near the hero: how deep a fall may go
var plano := {}                # laid-out routes
var tic := 0.0
var cps := 0
var hueco := 0.0             # how far the lava curtain is open

func _ready() -> void: mapa = int(Partida.d.mundo)

# --- Building ---------------------------------------------------------------------------------------
const SALE := [{"llave": 160.0, "secreto": 320.0}, {}, {"llave": 180.0, "secreto": 185.0}, {}, {}, {}]     # direction each route leaves its zone

func traza(cual: String, z: int) -> Array:
	## Works out where every step goes. The boss route is stretched to end exactly at the lair.
	if plano.has(cual): return plano[cual]
	if mapa >= Partida.HISTORIA: return []
	var c: Vector3 = juego.mundo.islas[z].c; var o: Vector3; var a: Vector3; var lista: Array = {"llave": LLAVE, "parkour": PARKOUR, "secreto": SECRETO}[cual][mapa]; var pu: Dictionary = juego.mundo.puentes[juego.mundo.pk]; if lista.is_empty(): plano[cual] = []; return []
	if cual == "parkour": o = pu.a; a = pu.d
	elif mapa == 1: o = c + Vector3(0, 0, 17) if cual == "llave" else c; a = Vector3(0, 0, 1) if cual == "llave" else Vector3(1, 0, 0)
	else: var g := deg_to_rad(SALE[mapa][cual]); a = Vector3(cos(g), 0, sin(g)); o = c + a * float(juego.mundo.radio(z, a)); o.y = c.y
	var b := Vector3(-a.z, 0, a.x) if not (mapa == 1 and cual == "llave") else Vector3(1, 0, 0); if mapa == 1 and cual == "secreto": b = Vector3(0, 0, 1)
	var fin := -1; var meta := Vector3.ZERO
	for i in lista.size(): var op: Dictionary = lista[i][4] if lista[i].size() > 4 else {}; if op.has("fin"): fin = i; meta = pu.llega
	for i in lista.size(): var op: Dictionary = lista[i][4] if lista[i].size() > 4 else {}; if op.has("ancla"): fin = i; meta = op.ancla
	var r := _camina(lista, o, a, b, fin, 0.0, 0.0)
	if fin >= 0:
		# Bend the way into a wide arc until it is exactly long enough, then swing it onto the target.
		var pie: Vector3 = r[1].p; var L := Vector2(meta.x - pie.x, meta.z - pie.z).length(); var lo := 0.0; var hi := 118.0; var s: float = CURVA[mapa][cual]; var de0 := Vector2(r[fin].p.x - pie.x, r[fin].p.z - pie.z).length()
		for k in 24: var m := (lo + hi) / 2.0; r = _camina(lista, o, a, b, fin, m * s, 0.0); var largo: bool = Vector2(r[fin].p.x - pie.x, r[fin].p.z - pie.z).length() > L; lo = m if largo else lo; hi = hi if largo else m
		var v: Vector3 = r[fin].p - pie; var w := meta - pie; var g := rad_to_deg(wrapf(atan2(w.dot(b), w.dot(a)) - atan2(v.dot(b), v.dot(a)), -PI, PI)); r = _camina(lista, o, a, b, fin, lo * s, g); var sube: float = (meta.y - r[fin].p.y) / fin
		for i in r.size():
			var q: Dictionary = r[i]; if q.op.has("w") or cual == "llave" and i > fin: continue
			var k := i
			while r[k].op.has("rama") or k > fin: k = int(r[k].op.rama) if r[k].op.has("rama") else k - 1
			q.p.y += sube * k
		if juego.args.has("rutas"): print("[bot] %s: recto %.0f m, hueco %.0f m, curva %.0f, giro %.0f, sube %.2f, error %s" % [cual, de0, L, lo * s, g, sube, r[fin].p - meta])
	plano[cual] = r; return r

const CURVA := [{"parkour": 1.0}, {"parkour": 1.0}, {"parkour": -1.0, "llave": 1.0}, {"parkour": 1.0}, {"parkour": 1.0}, {"parkour": 1.0}]      # side each long way bends to

func _camina(lista: Array, o: Vector3, a: Vector3, b: Vector3, fin: int, arco: float, gira: float) -> Array:
	var r: Array = []; var cur := o; var h := 0.0
	for i in lista.size():
		var q: Array = lista[i]; var op: Dictionary = q[4] if q.size() > 4 else {}; var de := i - 1; var x := 0.0
		if op.has("rama"): de = int(op.rama); cur = r[de].p; h = r[de].h
		if op.has("rumbo"): h = float(op.rumbo)
		if fin >= 0 and i >= 2 and i <= fin: x = arco * (1.0 + 2.0 / (fin - 2)) + gira if i == 2 else -2.0 * arco / (fin - 2)
		if op.has("abs"): cur = o + a * float(q[1]) + b * float(q[2]) + Vector3(0, q[3], 0); h = 0.0
		elif op.has("w"): cur = op.w
		else: h += float(q[2]) + x; cur += (a * cos(deg_to_rad(h)) + b * sin(deg_to_rad(h))) * float(q[1]) + Vector3(0, q[3], 0)
		var f := a * cos(deg_to_rad(h)) + b * sin(deg_to_rad(h)); r.append({"p": cur, "h": h, "f": f, "l": b * cos(deg_to_rad(h)) - a * sin(deg_to_rad(h)), "tipo": q[0], "op": op, "de": de})
	return r

func paisaje() -> void:
	## The far landmarks stand there from the start: something to look at, and to wonder how to reach.
	if mapa >= Partida.HISTORIA: return
	for q in [["llave", 0], ["parkour", juego.mundo.pk]]:
		for s in traza(q[0], q[1]):
			if not s.op.has("hito"): continue
			var x: Array = s.op.hito; var m := Modelos.pieza(x[0]); add_child(m); m.position = s.p + s.f * float(x[1]) + s.l * float(x[2]) + Vector3(0, x[3], 0); m.rotation.y = atan2(-s.f.z, s.f.x) + (PI / 2 if String(x[0]).begins_with("aro") else 0.0); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if mapa == 2:
		for x in [["pato_g", Vector3(-50, -0.4, -4), 0.6], ["anillas", Vector3(34, -0.6, -128), 0.0], ["pato_g", Vector3(24, -0.4, -166), 2.6]]: var m := Modelos.pieza(x[0]); add_child(m); m.position = x[1]; m.rotation.y = x[2]; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_solidos()
	if juego.args.has("rutas"): _revisa()

func _revisa() -> void:
	## --rutas: every jump measured, so nothing is impossible or trivial.
	for x in [["llave", 0], ["parkour", juego.mundo.pk], ["secreto", 1]]:
		var r := traza(x[0], x[1]); var s := ""
		for i in r.size():
			var q: Dictionary = r[i]; if q.de < 0 or q.op.has("w"): continue
			var p: Dictionary = r[q.de]; var v: Vector3 = q.p - p.p; var g := Vector2(v.x, v.z).length() - _borde(q) - _borde(p); s += " %d%s:%.1f/%+.1f%s" % [i, q.tipo, g, v.y, "!!" if mapa != 5 and (g > 6.0 or v.y > 3.4 and p.tipo != "bote" or v.y > 1.9 and g > 5.0) or mapa == 5 and (g > 9.0 or v.y > 5.0 and p.tipo != "bote") else ""]
			for k in juego.mundo.islas.size():
				var z: Dictionary = juego.mundo.islas[k]; var e := Vector2(q.p.x - z.c.x, q.p.z - z.c.z).length() - float(z.R) - 2.0; if e < 5.0 and not q.op.has("fin") and i > 1 and not q.op.has("abs") and absf(q.p.y - z.c.y) < 9.0: s += "(ATAJO zona %d a %.1f)" % [k + 1, e]
			for k in i: if k != q.de and r[k].p.distance_to(q.p) < 3.6 and not q.op.has("w"): s += "(choca %d)" % k
		print("[bot] %s %s" % [x[0], s])
		var xs := ""; for q in r: xs += "%.0f,%.0f,%.0f " % [q.p.x, q.p.y, q.p.z]
		print("[pos] %s %s" % [x[0], xs])

func _borde(q: Dictionary) -> float:
	if q.op.has("orb"): return float(q.op.orb[0]) + 1.15
	return (2.6 if q.tipo == "viga" else float(PIEZA[q.tipo])) + (absf(q.op.mov.x) if q.op.has("mov") else 0.0)

func abrir(cual: String, z: int, ya := false) -> void:
	if mapa >= Partida.HISTORIA: return
	var r := traza(cual, z); var idx: Array[int] = []; pozo = juego.mundo.islas[z].c.y - ([9.0, 5.3, 0.12, 15.0, 15.0, 22.0][mapa] as float); var o: Vector3 = juego.mundo.puentes[juego.mundo.pk].a if cual == "parkour" else juego.mundo.islas[z].c; var pilas: Array[Vector3] = []; if cual != "secreto": cps = 0
	for i in r.size():
		var q: Dictionary = r[i]; var op: Dictionary = q.op; var de: int = idx[q.de] if q.de >= 0 else -1; var previo: Vector3 = plats[de].casa if de >= 0 else o; var esp := minf(i * 0.07, 2.4) if not ya else -1.0; idx.append(plats.size())
		if op.has("orb"):
			for k in int(op.orb[1]): _plataforma("s", q.p, op, q, cual, de, esp, previo, k)
			var e := Modelos.pieza(TEMA[mapa] + "_eje"); add_child(e); e.position = q.p; plats[idx[i]].eje = e
		elif op.has("cab"):
			for k in 12: _plataforma("cab", q.p, {"cab": k}, q, cual, de, -1.0, previo)
		else: _plataforma(q.tipo, q.p, op, q, cual, de, esp, previo)
		if op.has("cp") and not op.has("rama") and cual != "secreto": cps += 1
		if mapa > 0 and q.tipo in ["m", "l", "xl"] and not op.has("abs") and not op.has("w") and not op.has("g") and not _estorba(q.p): pilas.append(q.p); plats[idx[i]].columna = [0.0, -7.0, -0.8, -36.0, -36.0, -36.0][mapa]
		if not ya and q.de >= 0 and not op.has("pato") and not op.has("w") and i % 2 == 1:
			for k in 2: var f := (k + 1.0) / 3.0; _moneda(previo.lerp(q.p, f) + Vector3(0, 1.4 + sin(f * PI) * 1.3, 0), maxf(0.0, esp))
	# No dead ends: past a timed stretch the only way back is gone, so a spring offers one.
	for i in r.size():
		var q: Dictionary = r[i]; if not q.op.has("cp") or not (cual == "secreto" or q.op.has("cofre")): continue
		var k := i; var sin_vuelta: bool = q.op.has("cofre")
		while k >= 0:
			if r[k].op.has("g"): sin_vuelta = true
			if r[k].op.has("rama"): k = int(r[k].op.rama); break
			k = int(r[k].de)
		if sin_vuelta: _resorte(plats[idx[i]], q.f if q.op.has("cofre") else q.l, idx[k] if k >= 0 else -1, "Volver", minf(i * 0.07, 2.4) if not ya else -1.0)
	if not pilas.is_empty(): _pilares(pilas)
	if cual == "parkour": for x in get_tree().get_nodes_in_group("bolas_"): x.queue_free()
	if mapa == 2: _bolas(r, o)

func _solidos() -> void:
	## Towers, trees, tents and rocks along the way are solid, but only for a hero on a route (layer 9): arenas keep their own walls.
	for x in juego.mundo.find_children("*", "MeshInstance3D", true, false) + get_children():
		if not x is MeshInstance3D or x.mesh == null: continue
		var nombre := ""; for k in ["arbol", "reloj", "aro_isla", "aro_cas", "aro_fer", "aro_min", "aro_pir", "aro_mar", "pato_g", "anillas"]: if x.mesh == Fx.piezas.get(k): nombre = k
		if nombre == "" and not x.has_meta("solido"): continue
		_cuerpo(x, x.mesh.create_trimesh_shape())

func _cuerpo(n: Node3D, forma: Shape3D, p := Vector3.ZERO) -> void:
	var cu := StaticBody3D.new(); cu.collision_layer = CAPA; cu.collision_mask = 0; cu.position = p; n.add_child(cu); var cs := CollisionShape3D.new(); cs.shape = forma; cu.add_child(cs)

func _estorba(p: Vector3) -> bool:
	## Would a column under this step cut through the way of another one, or a village roof or a hill? Then the step just floats.
	for q in [Vector2(76, -51), Vector2(-129, -77)]: if Vector2(p.x, p.z).distance_to(q) < 2.0: return true
	for cual in ["llave", "parkour", "secreto"]:
		var r := traza(cual, {"llave": 0, "parkour": juego.mundo.pk, "secreto": 1}[cual])
		for q in r:
			if q.p.distance_to(p) < 0.5: continue
			var ancho := 1.4 + (absf(q.op.mov.x) + absf(q.op.mov.z) if q.op.has("mov") else 0.0) + (float(q.op.orb[0]) if q.op.has("orb") else 0.0); if q.p.y < p.y - 0.4 and Vector2(q.p.x - p.x, q.p.z - p.z).length() < ancho + float(PIEZA[q.tipo]): return true
			if q.de < 0 or r[q.de].p.distance_to(p) < 0.5: continue
			var a: Vector3 = r[q.de].p; var cerca := Geometry3D.get_closest_point_to_segment(Vector3(p.x, 0, p.z), Vector3(a.x, 0, a.z), Vector3(q.p.x, 0, q.p.z)); if cerca.distance_to(Vector3(p.x, 0, p.z)) < 1.9 and minf(a.y, q.p.y) < p.y - 0.4: return true
	return false

func _pilares(ps: Array[Vector3]) -> void:
	## Castle and fair: the solid steps stand on something.
	var f := [0.0, -7.0, -0.8, -36.0, -36.0, -36.0][mapa] as float; var ts: Array[Transform3D] = []; var cs := [Color("ff5a7a"), Color("ffd23a"), Color("4fb0e0"), Color("7fd08a"), Color("a070e0")]
	for p in ps:
		var y := p.y - (0.75 if mapa in [1, 3, 4, 5] else 1.5); var k := 0
		if y - f > 1.0: var cy := CylinderShape3D.new(); cy.radius = 0.92; cy.height = y - f; _cuerpo(self, cy, Vector3(p.x, (y + f) / 2.0 - 0.15, p.z))
		while y > f: ts.append(Transform3D(Basis(Vector3.UP, (0.25 if mapa == 2 else 0.5) * sin(k * 2.3 + p.x)), Vector3(p.x, y, p.z))); y -= 2.0; k += 1
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = mapa == 2; mm.mesh = Fx.piezas[TEMA[mapa] + "_pila"]; mm.instance_count = ts.size()
	for i in ts.size(): mm.set_instance_transform(i, ts[i]); if mapa == 2: mm.set_instance_color(i, cs[(i * 3 + int(ts[i].origin.y)) % 5].srgb_to_linear())
	var x := MultiMeshInstance3D.new(); x.multimesh = mm; x.name = "pilares"; add_child(x); x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; x.position.y = -30.0; create_tween().tween_property(x, "position:y", 0.0, 1.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _plataforma(pieza: String, p: Vector3, op: Dictionary, q: Dictionary, cual: String, de: int, espera: float, previo: Vector3, orden := 0) -> void:
	var n := AnimatableBody3D.new(); n.sync_to_physics = false; n.collision_layer = 1; n.collision_mask = 0; add_child(n); var m: MeshInstance3D = Modelos.pieza(TEMA[mapa] + "_" + ("bote" if pieza == "vuelta" else pieza)) if pieza != "cab" else MeshInstance3D.new(); n.add_child(m); if pieza == "vuelta": m.scale = Vector3.ONE * 1.35
	if mapa == 0 and Partida.tema() > 0: for i in m.mesh.get_surface_count(): var o: Material = m.mesh.surface_get_material(i); if o is StandardMaterial3D and o.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED: var t2: StandardMaterial3D = o.duplicate(); t2.albedo_color = [Color.WHITE, Color(1.15, 1.2, 1.7), Color(1.0, 0.75, 1.5)][Partida.tema()]; m.set_surface_override_material(i, t2)
	var cs := CollisionShape3D.new(); var r: float = PIEZA[pieza]
	if pieza == "viga": var bx := BoxShape3D.new(); bx.size = Vector3(5.2, 0.5, 0.95); cs.shape = bx
	elif mapa == 0 or pieza in ["bote", "xl", "cab", "vuelta"] or (mapa == 2 and pieza == "l"): var cy := CylinderShape3D.new(); cy.radius = r + 0.1; cy.height = 0.5; cs.shape = cy
	elif pieza == "va": var bx := BoxShape3D.new(); bx.size = Vector3(4.6, 0.5, 4.4 if mapa == 1 else 3.6); cs.shape = bx
	else: var bx := BoxShape3D.new(); bx.size = Vector3(r * 1.95, 0.5, r * 1.9); cs.shape = bx
	cs.position.y = -0.25; n.add_child(cs); var v := p - previo; v.y = 0
	n.rotation.y = atan2(-q.f.z, q.f.x) if pieza in ["viga", "va"] else (atan2(v.x, v.z) if mapa > 0 else p.x)
	var d := {"n": n, "m": m, "casa": p, "r": r, "op": op, "tipo": pieza, "cual": cual, "de": de, "cs": cs, "fase": plats.size() * 1.3, "cae": -1.0, "mov": Vector3.ZERO, "lista": espera < 0.0, "vigas": q.f, "orden": orden, "hay": true, "tw": null}
	if op.has("mov"): var x: Vector3 = op.mov; d.mov = q.f * x.x + q.l * x.z + Vector3(0, x.y, 0)
	plats.append(d); n.position = p
	if espera >= 0.0:
		# Rises from below, like the stones of the first bridge.
		n.position = p - Vector3(0, 22, 0); var tw := create_tween(); tw.tween_interval(espera); tw.tween_property(n, "position", p, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_callback(func(): d.lista = true; Sfx.en("piedra%d" % (plats.size() % 3), p, -2.0, randf_range(0.9, 1.4), 0.0); Fx.particulas("polvo", p))
	if orden > 0: return
	if op.has("cp"): _bandera(d)
	if op.has("trampa"): _trampa(d)
	if op.has("cofre"): _cofre(d, int(op.cofre))
	if op.has("llave"): _pon_llave(d)
	if op.has("chorro"): _chorro(d)
	if op.has("dardos"): _pon_dardos(d)
	if op.has("barre"): var x := Modelos.pieza(TEMA[mapa] + "_barre"); add_child(x); x.position = p; d.brazo = x
	if op.has("boton"): d.n.add_child(Modelos.pieza("boton_base")); var x := Modelos.pieza("boton"); d.n.add_child(x); d.boton = x
	if op.has("pato"): var x := Modelos.pieza("rel_%d_4" % (mapa + 1)); d.n.add_child(x); x.position = Vector3(0, 0.55, 0); botin.append({"q": "pato", "n": x, "id": "%d_4" % (mapa + 1), "t": 3.0})

func _bandera(d: Dictionary) -> void:
	var g := Node3D.new(); d.n.add_child(g); g.position = Vector3(d.r * 0.65, 0, 0); g.add_child(Modelos.pieza("banderin_palo")); var t2 := Modelos.pieza("banderin"); t2.position = Vector3(0, 2.0, 0); g.add_child(t2); d.tela = t2

func _trampa(d: Dictionary) -> void:
	var x := Modelos.pieza("mar_trampa" if mapa == 5 else "cas_trampa" if mapa in [1, 3, 4] else "fer_trampa"); add_child(x); x.position = d.casa + Vector3(0, 5.15, 0); x.rotation.y = d.n.rotation.y; d.trampa = x
	if mapa == 0: x.mesh = Fx.piezas["fer_trampa"]; var mt := StandardMaterial3D.new(); mt.albedo_color = Color("8a8494"); mt.roughness = 0.9; x.material_override = mt

func _chorro(d: Dictionary) -> void:
	d.n.add_child(Modelos.pieza("rejilla")); var f := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 0.75; cm.bottom_radius = 0.5; cm.height = 5.0; cm.radial_segments = 14; cm.rings = 8; cm.cap_top = false; f.mesh = cm; var fm := ShaderMaterial.new(); fm.shader = load("res://shaders/lava_cae.gdshader"); fm.set_shader_parameter("ruido", Fx.ruido); fm.set_shader_parameter("ancho", 5.0); fm.set_shader_parameter("tubo", 1.0); f.material_override = fm; f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; d.n.add_child(f); f.position.y = 2.5; f.visible = false; d.fuego = f; var l := OmniLight3D.new(); l.light_color = Color("ff8a3a"); l.omni_range = 7.0; l.light_energy = 0.0; l.position.y = 1.0; d.n.add_child(l); d.brillo = l

const DARDOS := 2.8         # seconds between volleys
func _pon_dardos(d: Dictionary) -> void:
	## Two jackal mouths, one each side of the step, and three darts that fly between them.
	d.flechas = []; for s in [-1.0, 1.0]: var c := MeshInstance3D.new(); c.mesh = Fx._caja(Vector3(0.7, 0.7, 0.7)); c.material_override = Fx._solido(Color("3a3048"), 0.6); add_child(c); c.position = d.casa + d.vigas.cross(Vector3.UP) * s * (float(d.r) + 3.2) + Vector3(0, 0.62, 0); c.rotation.y = atan2(-d.vigas.z, d.vigas.x); var o := MeshInstance3D.new(); o.mesh = Fx._bola(0.24); o.material_override = Fx._solido(Color("ff7a3a"), 0.4); c.add_child(o); o.position.z = -0.3 * s; d["boca%d" % int(s)] = o
	for i in 3: var f := MeshInstance3D.new(); f.mesh = Fx._caja(Vector3(0.12, 0.12, 1.5)); f.material_override = Fx._solido(Color("ffd87a"), 1.6); f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; f.visible = false; add_child(f); d.flechas.append(f)

func dardo(d: Dictionary) -> float: return fposmod(t / DARDOS + float(d.op.dardos), 1.0) * DARDOS if d.op.has("dardos") else 9.0      # 0..0.55 flying, the rest quiet
func _vuelan(d: Dictionary, j: Jugador) -> void:
	var x := dardo(d); var l: Vector3 = d.vigas.cross(Vector3.UP); var R := float(d.r) + 3.2; var va := x < 0.55; if va and not d.flechas[0].visible: Sfx.en("disparo", d.casa, 0.0, 1.6); Fx.particulas("chispa", d.casa - l * R + Vector3(0, 0.6, 0), l, Color("ffc87a"), 0.8)
	var br := 2.4 if x > DARDOS - 0.7 and fmod(x, 0.16) < 0.09 else 0.35; d["boca-1"].material_override.albedo_color = Color(1.0 * br, 0.45 * br, 0.2 * br)
	for i in 3:
		var f: Node3D = d.flechas[i]; f.visible = va; if not va: continue
		var p: Vector3 = d.casa + l * lerpf(-R, R, clampf(x / 0.42 - 0.12 * i, 0.0, 1.0)) + d.vigas * (i - 1) * float(d.r) * 0.62 + Vector3(0, 0.62, 0); f.position = p; f.rotation.y = atan2(l.x, l.z); var v: Vector3 = j.global_position - p
		if j.invul <= 0.0 and j.estado != "muerto" and v.y < 0.35 and v.y > -1.9 and Vector2(v.x, v.z).length() < 1.0 + float(i) * 0.0: j.empellon((l + d.vigas * -0.3).normalized() * 10.0, Partida.vida_max() * 0.06)

const CHORRO := 3.6          # seconds between jets, and how long each one burns
func calma(d: Dictionary) -> float:
	## Seconds until the next jet. 0 while it burns.
	if not d.has("fuego"): return 99.0
	var x := fposmod(t / CHORRO + float(d.op.chorro), 1.0) * CHORRO; return CHORRO - x if x > 1.0 else 0.0

func _quema(d: Dictionary, j: Jugador) -> void:
	var c := calma(d); var f: MeshInstance3D = d.fuego; var arde := c <= 0.0
	if arde and not f.visible: Sfx.en("fuego", d.casa, 0.0, 1.5); Fx.particulas("fuego", d.casa, Vector3.UP, Color("ff8a2e"), 2.0)
	f.visible = arde; f.scale = Vector3(1.0 + 0.12 * sin(t * 40.0), 1.0 + 0.08 * sin(t * 31.0), 1.0 + 0.12 * cos(t * 37.0)); d.brillo.light_energy = 5.0 if arde else maxf(0.0, 2.5 - 3.0 * c)
	if not arde and c < 0.8 and fmod(t, 0.12) < 0.017: Fx.particulas("chispa", d.casa, Vector3.UP, Color("ffb84a"), 0.7)
	var v: Vector3 = j.global_position - d.casa; if arde and j.invul <= 0.0 and j.estado != "muerto" and Vector2(v.x, v.z).length() < 1.05 and v.y > -0.6 and v.y < 4.6: v.y = 0; j.empellon((v.normalized() if v.length() > 0.2 else -j.mira) * 9.0, Partida.vida_max() * 0.07)

func cofre_suelo(p: Vector3, mira: Vector3, k: int) -> void:
	## A chest standing in a room instead of on a step.
	var n := Node3D.new(); add_child(n); n.position = p; _cofre({"n": n, "casa": p, "de": -1, "mira": mira}, k); n.scale = Vector3.ONE * 0.05; create_tween().tween_property(n, "scale", Vector3.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Fx.particulas("magia", p, Vector3.UP, Color("ffd25a"), 2.0); Fx.anillo(p, 5.0, Color("ffd25a"), 0.7); Sfx.en("tesoro", p, -4.0, 1.2)

func _cofre(d: Dictionary, k: int) -> void:
	var g := Node3D.new(); d.n.add_child(g); g.position = Vector3(0, 0, -0.35); var de: Vector3 = plats[d.de].casa - d.casa if d.de >= 0 else d.get("mira", Vector3(0, 0, 1)); g.rotation.y = atan2(de.x, de.z) - d.n.rotation.y; g.add_child(Modelos.pieza("cofre_base")); var tapa := Modelos.pieza("cofre_tapa"); tapa.position = Vector3(0, 0.74, -0.5); g.add_child(tapa); var id := "%d_%d" % [mapa + 1, k]
	var l := OmniLight3D.new(); l.light_color = Color("ffd87a"); l.omni_range = 5.0; l.light_energy = 1.4; l.position.y = 1.3; g.add_child(l); botin.append({"q": "cofre", "n": g, "tapa": tapa, "id": id, "ya": id in Partida.d.tesoros, "abierto": false})

func _pon_llave(d: Dictionary) -> void:
	var p := Modelos.pieza("pedestal"); d.n.add_child(p); var k := Modelos.pieza("llave_oro"); k.position = Vector3(0, 2.0, 0); k.scale = Vector3.ONE * 1.25; d.n.add_child(k); var h := _haz(Color("ffd25a"), 26.0, 0.9); d.n.add_child(h); botin.append({"q": "llave", "n": k, "haz": h, "plat": d})

func _haz(col: Color, alto: float, r: float) -> MeshInstance3D:
	var h := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = r * 0.8; cm.bottom_radius = r; cm.height = alto; cm.cap_top = false; cm.cap_bottom = false; h.mesh = cm; h.position.y = alto / 2; h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var s := ShaderMaterial.new(); s.shader = load("res://shaders/haz.gdshader"); s.set_shader_parameter("color", col); h.material_override = s; return h

func _moneda(p: Vector3, espera: float) -> void:
	var m := Modelos.pieza("moneda"); m.scale = Vector3.ONE * 0.01; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); m.position = p; botin.append({"q": "moneda", "n": m}); var tw := create_tween(); tw.tween_interval(espera + 0.7); tw.tween_property(m, "scale", Vector3.ONE * 0.9, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _bolas(r: Array, o: Vector3) -> void:
	## Funfear catches you in a ball pit, as long as the route above it.
	var s := SphereMesh.new(); s.radius = 0.64; s.height = 1.28; s.radial_segments = 8; s.rings = 3; var hay := {}; var ps: Array[Vector3] = []; var rd := RandomNumberGenerator.new(); rd.seed = 3; var paso := 1.12
	for q in r:
		var a: Vector3 = r[q.de].p if q.de >= 0 else o; var b: Vector3 = q.p; if q.op.has("w"): a = b
		var an := 5.6 + (2.8 if q.op.has("orb") or q.op.has("w") else 0.0); var n := maxi(1, int(Vector2(b.x - a.x, b.z - a.z).length() / 2.5))
		for i in n + 1:
			var c := a.lerp(b, float(i) / n); var k := int(an / paso)
			for x in range(-k, k + 1):
				for y in range(-k, k + 1): var cx := int(roundf(c.x / paso)) + x; var cz := int(roundf(c.z / (paso * 0.87))) + y; var w := Vector2((cx + 0.5 * (cz & 1)) * paso, cz * paso * 0.87); if not hay.has(Vector2i(cx, cz)) and w.distance_to(Vector2(c.x, c.z)) < an: hay[Vector2i(cx, cz)] = w
	for w in hay.values():
		var libre := true
		for z in 3: var c: Vector3 = juego.mundo.islas[z].c; if w.distance_to(Vector2(c.x, c.z)) < float(juego.mundo.islas[z].R) + (1.4 if z < 2 else 14.6): libre = false
		if libre: ps.append(Vector3(w.x, rd.randf_range(-0.35, 0.12), w.y)); if rd.randf() < 0.22: ps.append(Vector3(w.x + 0.5, rd.randf_range(0.5, 0.8), w.y + 0.3))
	var cs := [Color("ff5a7a"), Color("ffd23a"), Color("5ac8ff"), Color("8aff8a"), Color("c08aff")]; var mt := StandardMaterial3D.new(); mt.vertex_color_use_as_albedo = true; mt.roughness = 0.4; mt.emission_enabled = true; mt.emission = Color(0.05, 0.04, 0.07)
	# In squares, so what is behind the camera costs nothing.
	var trozos := {}; for p in ps: var k := Vector2i(int(floorf(p.x / 24.0)), int(floorf(p.z / 24.0))); if not trozos.has(k): trozos[k] = []; 
	for p in ps: trozos[Vector2i(int(floorf(p.x / 24.0)), int(floorf(p.z / 24.0)))].append(p)
	for k in trozos:
		var tr: Array = trozos[k]; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = s; mm.instance_count = tr.size(); for i in tr.size(): mm.set_instance_transform(i, Transform3D(Basis(), tr[i])); mm.set_instance_color(i, cs[rd.randi() % 5].srgb_to_linear())
		var x := MultiMeshInstance3D.new(); x.multimesh = mm; x.material_override = mt; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; x.add_to_group("bolas_" + String(r[0].get("cual", ""))); add_child(x)
	if juego.bot: print("[bot] piscina: %d bolas" % ps.size())

func cerrojo(si: bool) -> void:
	## Padlock floating at the first gate until the key turns up.
	if si and candado == null: var pu: Dictionary = juego.mundo.puentes[0]; candado = Modelos.pieza("candado"); candado.scale = Vector3.ONE * 1.7; add_child(candado); candado.position = pu.a - pu.d * 0.5 + Vector3(0, 2.2, 0); candado.rotation.y = atan2(-pu.d.x, -pu.d.z)
	elif not si and candado: candado.queue_free(); candado = null

func adornar(z: int) -> void:
	## Jars to smash round the edge.
	for q in botin.duplicate(): if q.q == "jarra": botin.erase(q); q.n.queue_free()
	var isl: Dictionary = juego.mundo.islas[z]; var c: Vector3 = isl.c; var r := RandomNumberGenerator.new(); r.randomize(); var pr: Array = []
	for i in 240:
		if pr.size() >= (10 if mapa < Partida.HISTORIA else 34): break
		var ang := r.randf() * TAU; var a := Vector3(cos(ang), 0, sin(ang)); var p: Vector3 = c + a * (float(juego.mundo.radio(z, a)) * 0.975 - (r.randf_range(1.1, 3.2) if mapa < Partida.HISTORIA else r.randf_range(2.0, 46.0))); var ok := true
		for o in isl.obst: if Vector2(p.x - o.x, p.z - o.z).length() < o.r + 0.7: ok = false
		for k in juego.mundo.puentes.size(): var pu: Dictionary = juego.mundo.puentes[k]; if Vector2(p.x - pu.a.x, p.z - pu.a.z).length() < 4.5 or Vector2(p.x - pu.b.x, p.z - pu.b.z).length() < 4.5: ok = false
		for o in pr: if o.distance_to(p) < 1.1: ok = false
		if p.distance_to(isl.forja) < 4.2 or p.distance_to(isl.campana) < 3.0: ok = false
		if ok: p.y = juego.mundo.suelo(p); pr.append(p)
	for p in pr: var m := Modelos.pieza("rompe%d" % (mapa + 1 if mapa < Partida.HISTORIA else 2)); add_child(m); m.position = p; m.rotation.y = r.randf() * TAU; m.scale = Vector3.ONE * r.randf_range(0.95, 1.2); botin.append({"q": "jarra", "n": m})
	if mapa == 3 and z == 1: _pared_hueca(isl)
	juego.salas.pon(z)

func hueco_en(z: int) -> Dictionary:
	## Room for a cracked wall at the rim of a zone, always the same spot.
	var isl: Dictionary = juego.mundo.islas[z]
	for i in 72:
		var a := Vector3(cos(i * TAU / 72 + 2.1), 0, sin(i * TAU / 72 + 2.1)); var p: Vector3 = isl.c + a * (float(juego.mundo.radio(z, a)) - 1.6); var ok: bool = p.distance_to(isl.forja) > 5.5 and p.distance_to(isl.campana) > 4.5
		for o in isl.obst: if Vector2(p.x - o.x, p.z - o.z).length() < o.r + 2.1: ok = false
		for pu in juego.mundo.puentes: if p.distance_to(pu.a) < 7.0 or p.distance_to(pu.b) < 7.0: ok = false
		if not ok: continue
		for q in botin.duplicate(): if q.q == "jarra" and q.n.position.distance_to(p) < 3.0: botin.erase(q); q.n.queue_free()
		p.y = juego.mundo.suelo(p); return {"p": p, "mira": -a}
	return {}

func _pared_hueca(isl: Dictionary) -> void:
	## Underbonk's first relic is behind a wall that gives way.
	for q in botin: if q.q in ["grieta", "cofre"]: return
	var c: Vector3 = isl.c
	for i in 72:
		var a := Vector3(cos(i * TAU / 72 + 0.3), 0, sin(i * TAU / 72 + 0.3)); var p: Vector3 = c + a * (float(juego.mundo.radio(1, a)) - 1.5); var ok: bool = p.distance_to(isl.forja) > 5.0 and p.distance_to(isl.campana) > 4.5
		for o in isl.obst: if Vector2(p.x - o.x, p.z - o.z).length() < o.r + 2.3: ok = false
		for pu in juego.mundo.puentes: if p.distance_to(pu.a) < 7.0 or p.distance_to(pu.b) < 7.0: ok = false
		if not ok: continue
		for q in botin.duplicate(): if q.q == "jarra" and q.n.position.distance_to(p) < 2.6: botin.erase(q); q.n.queue_free()
		p.y = juego.mundo.suelo(p); var m := Modelos.pieza("grieta"); add_child(m); m.position = p; m.rotation.y = atan2(-a.x, -a.z); botin.append({"q": "grieta", "n": m, "v": 5, "mira": -a}); return

func hundir() -> void:
	## The way back falls apart.
	for i in plats.size():
		var d := plats[i]; d.lista = false; d.cs.disabled = true; var tw := create_tween(); tw.tween_interval(0.025 * (plats.size() - i)); tw.tween_callback(func(): if i % 4 == 0: Sfx.en("piedra%d" % (i % 3), d.n.global_position, 0.0, 0.7, 0.1)); tw.tween_callback(func(): Fx.particulas("polvo", d.n.global_position)); tw.tween_property(d.n, "position:y", d.n.position.y - 45.0, 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); tw.tween_callback(d.n.hide)
		for k in ["trampa", "brazo", "eje"]: if d.has(k): d[k].hide()
		if d.has("flechas"): d.flechas.map(func(f): f.hide()); d["boca-1"].get_parent().hide(); d.boca1.get_parent().hide(); d.erase("flechas")
	for x in get_children(): if String(x.name).begins_with("pilares"): x.hide()
	for x in get_children(): if x is StaticBody3D and x.collision_layer == CAPA: x.queue_free()      # the steps are bodies too: leave them to sink

# --- Every frame -------------------------------------------------------------------------------------
func _pos(d: Dictionary) -> Vector3:
	var op: Dictionary = d.op
	if op.has("cab"): return juego.mundo.cabina(int(op.cab)) + Vector3(0, 0.5, 0)
	if op.has("orb"): var w := t * TAU / float(op.orb[2]) + TAU * int(d.orden) / int(op.orb[1]); return d.casa + Vector3(cos(w), 0, sin(w)) * float(op.orb[0])
	return d.casa + d.mov * sin(t * TAU / float(op.get("per", 4.0)) + d.fase)

func resta(d: Dictionary) -> float:
	## Seconds a step will still be there. 0 = not there now.
	if d.op.has("rit"): var x := fposmod(t / RIT + float(d.op.rit), 1.0); return (HAY - x) * RIT if x < HAY else 0.0
	if d.op.has("g"): return float(grupos.get(int(d.op.g), 0.0))
	return 99.0

func _aparece(d: Dictionary, queda: float) -> void:
	var si := queda > 0.0
	if si != d.hay:
		d.hay = si; if d.tw: d.tw.kill()
		d.tw = create_tween(); d.tw.tween_property(d.m, "scale", Vector3.ONE if si else Vector3(0.55, 0.3, 0.55), 0.16).set_trans(Tween.TRANS_BACK if si else Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		if d.n.position.distance_to(juego.jugador.global_position) < 20.0: Sfx.en("piedra%d" % (int(d.casa.x) & 1), d.n.position, -5.0, 1.7 if si else 1.0)
	d.m.transparency = 0.0 if si and (queda > 0.7 or fmod(queda, 0.2) > 0.1) else (0.35 if si else 0.86)

func _physics_process(dt: float) -> void:
	t += dt; var j: Jugador = juego.jugador; j.collision_mask = 1 | (CAPA if en_ruta and juego.modo == "libre" else 0); var h := j.global_position; var sobre := -1; bajo = INF
	for g in grupos.keys():
		var antes: float = grupos[g]; grupos[g] = maxf(0.0, antes - dt)
		if antes > 0.0 and int(antes * (4.0 if antes < 2.5 else 2.0)) != int(grupos[g] * (4.0 if antes < 2.5 else 2.0)): Sfx.ui("ui_no", -14.0, 2.2 if antes > 2.5 else 2.8)
	for i in plats.size():
		var d := plats[i]; if not d.lista: continue
		var n: AnimatableBody3D = d.n; var pos := _pos(d); var queda := resta(d)
		if d.cae >= 0.0:
			d.cae += dt
			if d.cae < 0.65: pos += Vector3(sin(t * 60.0), 0, cos(t * 53.0)) * 0.05
			elif d.cae < 3.2: pos.y -= pow(d.cae - 0.65, 2.0) * 14.0
			else: d.cae = -1.0; d.m.scale = Vector3.ONE * 0.05; create_tween().tween_property(d.m, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if d.op.has("rit") or d.op.has("g"): _aparece(d, queda)
		# One way: solid only from above, so nobody bumps their head.
		d.cs.disabled = h.y < pos.y - 0.4 or d.cae > 1.0 or queda <= 0.0
		n.position = pos; if d.tipo == "bote" or d.tipo == "vuelta": d.m.scale.y = lerpf(d.m.scale.y, 1.0 if d.tipo == "bote" else 1.35, 1.0 - exp(-10.0 * dt))
		var v := h - pos; var ll := Vector2(v.x, v.z).length(); if ll < 13.0: bajo = minf(bajo, d.casa.y if not d.op.has("cab") else pos.y)
		if ll > 24.0: continue
		if absf(v.y) < 0.35 and ll < (float(d.r) + 0.45 if d.tipo != "viga" else 2.9) and j.is_on_floor(): sobre = i
		if d.has("trampa"): _golpea_trampa(d, j)
		if d.has("tela"): d.tela.rotation.y = 0.35 * sin(t * 3.0 + d.fase)
		if d.has("brazo"): _barre(d, j, dt)
		if d.has("fuego"): _quema(d, j)
		if d.has("flechas"): _vuelan(d, j)
	if sobre >= 0: _pisa(sobre, j)
	# Standing on a roof or a rock that is not a step: nowhere to go from there.
	var gr: Array = juego.mundo.cav.get("gruta", []); fuera = fuera + dt if en_ruta and juego.modo == "libre" and sobre < 0 and j.is_on_floor() and (gr.is_empty() or h.x < float(gr[0]) - 2.0) else 0.0
	if fuera > 1.1: fuera = 0.0; caer(); return
	_mira_botin(dt, j)
	if mapa == 3 and juego.mundo.cortina.size() > 0: _cortina(dt, j)
	if con_llave: var q := h + Vector3(0, 2.6, 0) - j.mira * 1.1 + Vector3(0, 0.15 * sin(t * 3.0), 0); con_llave.global_position = con_llave.global_position.lerp(q, 1.0 - exp(-7.0 * dt)); con_llave.rotation.y += dt * 2.0
	if candado: candado.position.y += sin(t * 2.0) * 0.002
	if en_ruta and juego.modo == "libre" and h.y < maxf(pozo, bajo - 10.0 if bajo < INF else -INF): caer()

func _cortina(dt: float, j: Jugador) -> void:
	## The button parts the lava in front of the grotto; the way out opens it too.
	var g: Array = juego.mundo.cav.gruta; var h := j.global_position; var abre: bool = float(grupos.get(2, 0.0)) > 0.0; var antes := hueco; hueco = move_toward(hueco, 1.0 if abre else 0.0, dt * (1.6 if abre else 2.2)); juego.mundo.descorre(smoothstep(0.0, 1.0, hueco))
	if antes == 0.0 and hueco > 0.0: Sfx.en("fuego", Vector3(g[0], g[1] + 3.0, g[2]), 8.0, 0.6); Sfx.en("temblor", Vector3(g[0], g[1], g[2]), 4.0, 1.2); Fx.sacudir(0.4)
	if hueco < 0.55 and h.x > float(g[0]) - 3.4 and h.x < float(g[0]) - 0.7 and absf(h.z - float(g[2])) < 6.0 and h.y > float(g[1]) - 4.0 and h.y < float(g[1]) + 9.0 and j.invul <= 0.0 and juego.modo == "libre": Fx.particulas("fuego", h + Vector3(0, 1, 0), Vector3.LEFT, Color("ff8a2e"), 2.0); j.empellon(Vector3(-13.0 if h.x < float(g[0]) - 1.6 else 13.0, 0, 0), Partida.vida_max() * 0.08)

func giro_brazo(d: Dictionary) -> float: return t * float(d.op.barre)

func _barre(d: Dictionary, j: Jugador, _dt: float) -> void:
	## Sweeping arm: jump over it or it takes you off the edge.
	var a := giro_brazo(d); d.brazo.rotation.y = a; var v: Vector3 = j.global_position - d.casa; if v.y > 0.85 or v.y < -0.6 or j.invul > 0.0: return
	var eje := Vector3(cos(a), 0, -sin(a)); var l := v.dot(eje); v.y = 0; var lado := v - eje * l
	if absf(l) < 3.5 and lado.length() < 0.42: var w := signf(float(d.op.barre)); var dir := Vector3(-sin(a), 0, -cos(a)) * w * signf(l); j.empellon((dir + eje * signf(l) * 0.6).normalized() * 14.0, Partida.vida_max() * 0.06)

func _pisa(i: int, j: Jugador) -> void:
	var d := plats[i]
	if d.tipo == "vuelta" and juego.modo == "libre": d.m.scale.y = 0.4; Sfx.en("trampolin", d.n.global_position, 6.0, 0.7); _vuela_a(d); return
	if d.has("boton") and Vector2(j.global_position.x - d.casa.x, j.global_position.z - d.casa.z).length() < 1.25:
		var g := int(d.op.boton[0]); if float(grupos.get(g, 0.0)) <= 0.0: Sfx.en("control", d.casa, 4.0, 1.5); Fx.anillo(d.casa, 5.0, Color("ff7a5a"), 0.5); Fx.texto(d.casa + Vector3(0, 3.0, 0), "¡Corre!", 40, Color("ffb09a"), 1.0)
		grupos[g] = float(d.op.boton[1]); d.boton.position.y = -0.14; create_tween().tween_property(d.boton, "position:y", 0.0, 0.5).set_delay(0.6)
	if d.tipo == "bote" and j.velocity.y <= 0.5: j.rebotar(17.2 if mapa != 5 else 17.8); d.m.scale.y = 0.45; Sfx.en("trampolin", d.n.global_position, 3.0); Fx.anillo(d.n.global_position, 2.2, Color.WHITE, 0.35); Fx.particulas("confeti" if mapa == 2 else "polvo", d.n.global_position); return
	if d.op.has("cae") and d.cae < 0.0: d.cae = 0.0; Sfx.en("piedra1", d.n.global_position, -2.0, 1.5)
	if d.op.has("cp") and cp_i != i:
		cp_i = i; cp = d.casa + Vector3(0, 0.3, 0); d.tela.material_override = Fx._solido(Color("ffd23a"), 1.0); Sfx.en("control", d.casa, 2.0, 1.0, 0.0); Fx.anillo(d.casa, 3.4, Color("ffd23a"), 0.6); Fx.texto(d.casa + Vector3(0, 3.0, 0), _nombre_cp(i), 34, Color("ffe08a"), 1.1)

func _nombre_cp(i: int) -> String:
	## Checkpoints on the main way are counted; the detours are not.
	var k := 0
	for x in plats.size():
		if plats[x].op.has("rama"): break
		if plats[x].cual == plats[i].cual and plats[x].op.has("cp"): k += 1
		if x == i: return "Punto de control %d de %d" % [k, cps]
	return "Punto de control"

func vuelve_a() -> Vector3: var pu: Dictionary = juego.mundo.puentes[0]; var p: Vector3 = pu.a - pu.d * 6.0; p.y = juego.mundo.suelo(p) + 0.05; return p

func abre_vuelta() -> void:
	## Key in hand: a big spring next to it flies you home.
	for d in plats:
		if not d.op.has("llave"): continue
		var v: Vector3 = vuelve_a() - d.casa; v.y = 0; _resorte(d, v.normalized(), -2, "A la puerta", 0.3); return

func _resorte(d: Dictionary, v: Vector3, a: int, texto: String, espera: float) -> void:
	## Big spring beside a step. a: step it flies to, -1 the arena, -2 the locked gate.
	_plataforma("vuelta", d.casa + v * 4.4, {}, {"f": v, "l": Vector3(-v.z, 0, v.x)}, d.cual, plats.find(d), espera, d.casa); var x: Dictionary = plats[-1]; x.a = a
	var l := Label3D.new(); l.text = texto; l.font = Fx.fuente; l.font_size = 64; l.pixel_size = 0.009; l.outline_size = 16; l.modulate = Color("ffe08a"); l.outline_modulate = Color("241d33"); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.position.y = 2.3; x.n.add_child(l)

func _vuela_a(d: Dictionary) -> void:
	if d.a >= 0: juego.volar(plats[d.a].casa + Vector3(0, 0.1, 0), d.a); return
	if d.a == -2: juego.volar(vuelve_a()); return
	var p: Vector3 = juego.mundo.islas[juego.isla].c + Vector3(0, 0, 2.5); p.y = juego.mundo.suelo(p) + 0.05; juego.volar(p)

func a_la_isla() -> void:
	## From the pause menu: give up the climb and start it again from the zone.
	en_ruta = false; cp_i = -1; juego.jugador.reaparecer(_inicio(), 0.0)

func _golpea_trampa(d: Dictionary, j: Jugador) -> void:
	# Swings across the beam; a clear gap opens twice per cycle.
	var x: MeshInstance3D = d.trampa; var g := sin(t * 1.9 + d.fase) * 1.15; var eje: Vector3 = d.vigas; x.basis = Basis(eje, g) * Basis(Vector3.UP, d.n.rotation.y + PI / 2); var punta: Vector3 = x.position + Vector3(0, -4.3, 0).rotated(eje, g)
	if fmod(t * 1.9 + d.fase, PI) < 0.035: Sfx.en("tajo_pesado", punta, -6.0, 0.8)
	if punta.distance_to(j.global_position + Vector3(0, 0.9, 0)) < 1.45 and j.invul <= 0.0 and j.estado != "muerto": var dir := Vector3(0, -4.3, 0).rotated(eje, g + 0.1 * signf(cos(t * 1.9 + d.fase))) - Vector3(0, -4.3, 0).rotated(eje, g); dir.y = 0; j.empellon(dir.normalized() * 15.0, Partida.vida_max() * 0.06)

func _mira_botin(dt: float, j: Jugador) -> void:
	var h := j.global_position + Vector3(0, 1.0, 0); if j.estado == "muerto": return
	for q in botin.duplicate():
		var n: Node3D = q.n; var p := n.global_position
		match q.q:
			"moneda":
				n.rotation.y += dt * 3.0
				if p.distance_to(h) < 1.5: botin.erase(q); n.queue_free(); juego.gana_monedas(1); Fx.particulas("magia", p, Vector3.UP, Color("ffd25a"), 0.5)
			"llave":
				n.rotation.y += dt * 1.6; n.position.y = 2.0 + 0.15 * sin(t * 2.4)
				if p.distance_to(h) < 2.0: botin.erase(q); q.haz.queue_free(); n.reparent(self); con_llave = n; n.scale = Vector3.ONE * 0.9; juego.coge_llave()
			"cofre": if not q.abierto and Vector2(p.x - h.x, p.z - h.z).length() < 1.75 and absf(p.y + 1.0 - h.y) < 0.8 and juego.modo == "libre": q.abierto = true; _abre_cofre(q)
			"pato":
				q.t -= dt; n.rotation.y = atan2(h.x - p.x, h.z - p.z)
				if q.t <= 0.0: q.t = randf_range(3.5, 6.5); Sfx.en("pato", p, 3.0, 1.15); create_tween().tween_property(n, "scale", Vector3.ONE, 0.25).from(Vector3(1.25, 0.7, 1.25)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				if p.distance_to(h) < 1.9 and juego.modo == "libre": botin.erase(q); juego.halla_tesoro(q.id, n)

func _abre_cofre(q: Dictionary) -> void:
	var p: Vector3 = q.n.global_position; Sfx.en("cofre", p, 4.0, 1.0, 0.0); create_tween().tween_property(q.tapa, "rotation:x", -1.9, 0.6).set_delay(0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if q.ya: await get_tree().create_timer(0.6).timeout; juego.soltar_monedas(p + Vector3(0, 1, 0), 25); Fx.texto(p + Vector3(0, 2.2, 0), "Ya tenías esta reliquia", 30, Color("ffe08a"), 1.4); return
	var r := Modelos.pieza("rel_" + q.id); r.scale = Vector3.ONE * 0.05; add_child(r); r.global_position = p + Vector3(0, 0.7, 0); juego.halla_tesoro(q.id, r)

func romper(p: Vector3, r: float, mira := Vector3.ZERO, arco := PI) -> bool:
	var dio := false
	for q in botin.duplicate():
		if not q.q in ["jarra", "pato", "grieta", "enigma"]: continue
		var v: Vector3 = q.n.global_position - p; if absf(v.y) > 9.0: continue
		v.y = 0; if v.length() > r or v.length() > 0.8 and mira != Vector3.ZERO and mira.angle_to(v.normalized()) > arco: continue
		if q.q == "pato": q.t = 0.0; continue
		if q.q == "enigma": if not dio: dio = true; q.e.golpeado(q.i)
		if q.q == "enigma": continue
		if q.q == "grieta":
			dio = true; q.v -= 1; var g: Vector3 = q.n.global_position + Vector3(0, 1.2, 0); Sfx.en("piedra%d" % (q.v % 3), g, 4.0, 0.8); Fx.particulas("cascote", g, q.mira + Vector3.UP, Color.WHITE, 1.2); Fx.particulas("polvo", g, Vector3.UP, Color(0.8, 0.75, 0.85), 1.5); Fx.sacudir(0.25); q.n.scale = Vector3.ONE * 0.94; create_tween().tween_property(q.n, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			if q.v <= 0: botin.erase(q); var s: Vector3 = q.n.position; q.n.queue_free(); Sfx.en("explosion", g, 2.0, 1.1); Fx.particulas("cascote", g, Vector3.UP, Color.WHITE, 2.0); Fx.sacudir(0.6); (juego.salas.descubre.bind(s, q.mira) if q.has("sala") else cofre_suelo.bind(s, q.mira, 1)).call()
			continue
		dio = true; botin.erase(q); var x: Vector3 = q.n.global_position + Vector3(0, 0.5, 0); q.n.queue_free(); Sfx.en("rompe", x, 0.0, randf_range(0.9, 1.2)); Fx.particulas("confeti" if mapa == 2 else "cascote", x, Vector3.UP, Color.WHITE, 0.6); Fx.particulas("polvo", x); Fx.sacudir(0.1)
		if randf() < 0.75: juego.soltar_monedas(x, randi_range(1, 3 + mapa))
		else: juego.soltar_almas(x, randi_range(2, 5))
	return dio

# --- Where the hero may go ------------------------------------------------------------------------------
func libre(p: Vector3, en_suelo: bool) -> bool:
	## True while the hero is on a route: no invisible walls, and falling is possible.
	if plats.is_empty(): return false
	if juego.modo in ["cine", "forja"]: return en_ruta      # cutscenes happen wherever the hero stands
	if juego.modo != "libre": en_ruta = false; return false
	for z in [juego.isla, juego.isla + 1]:
		if z >= juego.mundo.islas.size() or (z != juego.isla and juego.interludio != "parkour"): continue
		var c: Vector3 = juego.mundo.islas[z].c; var v := Vector3(p.x - c.x, 0, p.z - c.z)
		if v.length() < float(juego.mundo.radio(z, v)) * 0.975 - 0.72:
			if en_suelo and p.y < c.y + 1.0: en_ruta = false
			return en_ruta or mapa == 1 and p.y > c.y + 1.0
	if en_ruta: return true
	for d in plats: if d.lista and Vector2(p.x - d.n.position.x, p.z - d.n.position.z).length() < 5.8: en_ruta = true; return true
	return false

func pasillo(p: Vector3) -> Vector3:
	## The castle gate is narrow.
	if mapa == 3: p = juego.mundo.roca_libre(p)
	if not mapa in [1, 3, 4, 5] or juego.interludio != "parkour": return p
	var pu: Dictionary = juego.mundo.puentes[juego.mundo.pk]; var v: Vector3 = p - pu.a; var s := v.dot(pu.d); var b := Vector3(-pu.d.z, 0, pu.d.x); var l := v.dot(b); return p - b * (l - clampf(l, -1.9, 1.9)) if s > -0.4 and s < 1.7 and absf(l) < 4.5 else p

func caer() -> void:
	var j: Jugador = juego.jugador; var p := j.global_position; Sfx.en("chapuzon" if mapa in [1, 5] else "fuego" if mapa == 3 else "deshincha" if mapa == 4 else "trampolin" if mapa == 2 else "tajo_pesado", p, 2.0, 0.9); Fx.particulas("confeti" if mapa == 2 else "magia", p + Vector3(0, 1, 0), Vector3.UP, Color("ff8a3a") if mapa == 3 else Color("ffd98a") if mapa == 4 else Color("8fd8ff"), 1.8); var q := cp if cp_i >= 0 else _inicio(); en_ruta = cp_i >= 0; juego.caidas += 1; _traza(p); juego.br_k = maxi(0, juego.br.find(cp_i)) if cp_i >= 0 else 0; j.reaparecer(q, Partida.vida_max() * 0.05)
func _inicio() -> Vector3:
	var c: Vector3 = juego.mundo.islas[juego.isla].c; var d: Vector3 = plats[0].casa - c
	for x in plats:
		if x.cual == "parkour": d = x.casa - c; break
	d.y = 0; return c + d.normalized() * (float(juego.mundo.radio(juego.isla, d)) * 0.975 - 2.2) + Vector3(0, 0.6, 0)
func _traza(p: Vector3) -> void: if juego.bot: print("[bot] cae #%d yendo a %d desde %s" % [juego.caidas, juego.br_k, p.snapped(Vector3.ONE * 0.1)])
