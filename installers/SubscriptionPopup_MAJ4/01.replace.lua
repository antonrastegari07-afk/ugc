-- 🖼️ [SubPopup v4] icônes DU JEU (mêmes images que tes menus) à la place des emojis.
--    Pour en changer une : remplace son rbxassetid ci-dessous.
local GAME_ICONS = {
	owned  = "rbxassetid://73934869622371",   -- coche verte (Daily Reward ▸ GreenCheck)
	active = "rbxassetid://102533199783284",  -- icône Playtime Reward (Daily tool ▸ PlaytimeReward)
	afk    = "rbxassetid://100954340388528",  -- pièce de points (PointsShop / cadeaux « points »)
	ugc    = "rbxassetid://97856521976790",   -- icône du bouton UGC shop
	stack  = "rbxassetid://77796745547590",   -- icône boost x2 (menu cadeaux)
	lock   = "rbxassetid://132134277075459",  -- cadenas (Daily Reward ▸ Lock)
	boost  = { [5] = "rbxassetid://76885721001015", [10] = "rbxassetid://111717758049355" },  -- icônes x5 / x10 (menu cadeaux)
}
pcall(function()   -- mêmes icônes que GIFT_CONFIG si elles y ont changé
	local gc = require(game:GetService("ReplicatedStorage"):WaitForChild("GIFT_CONFIG", 5))
	if gc and gc.ICONS then
		GAME_ICONS.boost[5] = gc.ICONS.boost5 or GAME_ICONS.boost[5]
		GAME_ICONS.boost[10] = gc.ICONS.boost10 or GAME_ICONS.boost[10]
		GAME_ICONS.afk = gc.ICONS.points or GAME_ICONS.afk
		GAME_ICONS.stack = gc.ICONS.boost2 or GAME_ICONS.stack
	end
end)
local function boostIcon(x)
	local m = tonumber(string.match(tostring(x), "%d+"))
	return GAME_ICONS.boost[m] or GAME_ICONS.boost[5]
end
local ROBUX_GLYPH = utf8.char(0xE002)   -- l'icône Robux de la police Roblox (pas un emoji)
local function infoRow(icon, main, sub, order, color)
