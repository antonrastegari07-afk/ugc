	OnStroke     = Color3.fromRGB(70, 150, 245),  -- anneau BLEU quand c'est ACTIVÉ (sprint, ADS)
}
-- [Fixes136] 🎨 LOOK réglable dans l'éditeur (Settings ▸ PVP BUTTONS ▸ EDIT ▸ Look)
--   appuyé / activé (ADS, sprint) = disque de couleur PLEIN + icône BLANCHE opaque (comme la référence)
local SWATCH = {   -- couleur du disque quand on appuie / quand c'est activé
	Color3.fromRGB(80, 200, 255),   -- 1 bleu ciel (défaut)
	Color3.fromRGB(60, 130, 245),   -- 2 bleu
	Color3.fromRGB(70, 215, 120),   -- 3 vert
	Color3.fromRGB(255, 205, 60),   -- 4 jaune
	Color3.fromRGB(255, 140, 50),   -- 5 orange
	Color3.fromRGB(245, 75, 80),    -- 6 rouge
	Color3.fromRGB(240, 110, 200),  -- 7 rose
	Color3.fromRGB(150, 100, 245),  -- 8 violet
	Color3.fromRGB(240, 242, 247),  -- 9 blanc
}
local ICONCOL = {  -- couleur de l'icône (le trou) quand on appuie
	Color3.fromRGB(255, 255, 255),  -- 1 blanc (défaut)
	Color3.fromRGB(20, 22, 28),     -- 2 noir
	Color3.fromRGB(255, 205, 60),   -- 3 jaune
	Color3.fromRGB(80, 200, 255),   -- 4 bleu ciel
}
local OUTLINE_COL = Color3.fromRGB(245, 247, 252)   -- contour (option « Outline »)
local LOOK_DEF = { alpha = 30, outline = 0, press = 1, active = 1, icon = 1 }   -- alpha = transparence au repos (%)
local skin = {}
for k, v in pairs(LOOK_DEF) do skin[k] = v end
