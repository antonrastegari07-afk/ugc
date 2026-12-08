local function fit()
	local cam = workspace.CurrentCamera
	local vp = (cam and cam.ViewportSize.Y > 1) and cam.ViewportSize or Vector2.new(1280, 720)
	local top = 36
	pcall(function() top = math.max(game:GetService("GuiService"):GetGuiInset().Y, 36) end)
	if IS_MOBILE or vp.Y < 560 then
		-- [Fixes140] 📱 MOBILE, COMME SETTINGS (v139) ET LE PANNEAU STREAK : toute la hauteur de l'écran
		--   (12 px en haut et en bas), centré. La LARGEUR ne grandit PAS avec la hauteur : elle reste
		--   limitée pour ne pas passer sur les boutons noirs de Roblox (en haut à gauche).
		--   Toute la place en plus rallonge le fil des publications. PC : inchangé.
		local M = 12
		local leftUsed = top * 2.6 + 12   -- menu + chat Roblox (estimation si Roblox ne dit rien)
		pcall(function()
			local bar = game:GetService("GuiService").TopbarInset
			if typeof(bar) == "Rect" and bar.Min.X > 0 then leftUsed = bar.Min.X end
		end)
		local maxW = (vp.X * 0.92) / PW
		local sBefore = math.min(math.max(120, vp.Y - top - 20) / PH, maxW, 1.1)   -- largeur d'avant
		local sClear = (vp.X / 2 - leftUsed - 8) * 2 / PW                           -- sans toucher les boutons
		local s = math.min((vp.Y - 2 * M) / PH, maxW, 1.1, math.max(sClear, sBefore * 0.9))
		s = math.clamp(s, 0.35, 1.1)
		scale.Scale = s
		panel.Size = UDim2.new(0, PW, 0, math.floor(math.clamp((vp.Y - 2 * M) / s, PH * 0.6, PH * 2.2)))
		TOP_OFF = 0
		if ST.open then panel.Position = centerPos() end
		return
	end
	local availH = math.max(120, vp.Y - top - 20)
	local s = math.clamp(math.min(availH / PH, (vp.X * 0.92) / PW, 1.1), 0.35, 1.1)
	local h = math.clamp(availH / s, PH * 0.6, PH * 1.5)
	scale.Scale = s
	panel.Size = UDim2.new(0, PW, 0, math.floor(h))
	TOP_OFF = math.floor(top / 2)
	if ST.open then panel.Position = centerPos() end
end
