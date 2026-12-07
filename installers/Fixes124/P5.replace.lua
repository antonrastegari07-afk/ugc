-- [Fixes124] 🏆 caméra FIXE, perso entier de face : c'est le perso qui tourne lentement sur lui-même
--   (voir startIdle). Avant : 4 plans de caméra qui bougeaient + bras levés tordus.
local SHOTS = {
	{ t = 10, from = { a = 0, h = 0.6, d = 14, y = 0.2, fov = 30 },
		to   = { a = 0, h = 0.6, d = 14, y = 0.2, fov = 30 } },
}
