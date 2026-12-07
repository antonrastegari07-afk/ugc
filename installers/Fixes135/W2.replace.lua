-- [Fixes135] 🧱 TOUJOURS DANS L'ÉCRAN : w, h = taille de l'objet. Il reste ENTIER dans la zone sûre
--   (+ petite marge), sur n'importe quel écran (téléphone, tablette, Studio). Même calcul dans l'éditeur.
local EDGE = 4
local function inside(x, y, w, h)
	local W, H = viewport()
	local hw, hh = (w or 0) / 2 + EDGE, (h or w or 0) / 2 + EDGE
	if W > hw * 2 then x = math.clamp(x, hw, W - hw) else x = W / 2 end
	if H > hh * 2 then y = math.clamp(y, hh, H - hh) else y = H / 2 end
	return x, y
end
-- ScreenGui créées ici avec EXACTEMENT le même repère que refGui (saut, VIEW) : rien à mesurer
local SAME_AS_REF = setmetatable({}, { __mode = "k" })
local function toScreen(e, w, h)
	local W, H = viewport(); local k = H / REF_H
	local x, y
	if e.anchor == "tr" then x, y = W - e.a * k, e.b * k
	elseif e.anchor == "bc" then x, y = W / 2 + e.a * k, H - e.b * k
	else x, y = W - e.a * k, H - e.b * k end
	if w then x, y = inside(x, y, w, h) end
	return x, y
end