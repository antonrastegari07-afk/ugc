local SHOTS = {
	{ t = 5, from = { a = -0.45, h = 0.5,  d = 16,  y = 0.4, fov = 31 },   -- plan large : perso entier
		to   = { a = -0.36, h = 0.5,  d = 14.5, y = 0.6, fov = 30 } },
	{ t = 5, from = { a = 0.50,  h = -2.2, d = 11,  y = 1.0, fov = 34 },   -- contre-plongée héroïque
		to   = { a = 0.38,  h = -2.0, d = 10,  y = 1.2, fov = 33 } },
	{ t = 4, from = { a = -0.90, h = 0.4,  d = 7,   y = 1.8, fov = 28 },   -- gros plan visage + arme
		to   = { a = -0.72, h = 0.5,  d = 6.3, y = 1.9, fov = 27 } },
	{ t = 6, from = { a = 0.90,  h = 1.0,  d = 15,  y = 0.6, fov = 30 },   -- travelling tournant
		to   = { a = -0.20, h = 1.0,  d = 15,  y = 0.6, fov = 30 } },
}
