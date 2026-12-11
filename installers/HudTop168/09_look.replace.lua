	-- [HudTop168] contenu des boutons selon le compactage : « ? » blanc / icône de série seule.
	--   (les textes de la série sont rendus transparents, pas cachés : le mode « Lost » garde la main)
	local function compactLook()
		local cp = tonumber(topBarGui:GetAttribute("HudCompact")) or 0
		bouton.Text = (cp >= 1) and "?" or "How To Play"
		bouton.TextSize = (cp >= 1) and math.floor(SET_H * 0.55) or (isMobile and 13 or 16)
		bouton.TextColor3 = Color3.fromRGB(255, 255, 255)
		local round = cp >= 2
		streakLabel.TextTransparency = round and 1 or 0
		subLabel.TextTransparency = round and 1 or 0
		if bi then
			if round then
				local s = math.floor(SET_H * 0.62)
				bi.AnchorPoint = Vector2.new(0.5, 0.5)
				bi.Size = UDim2.new(0, s, 0, s)
				bi.Position = UDim2.new(0.5, 0, 0.5, 0)
			else
				bi.AnchorPoint = Vector2.new(0, 0.5)
				bi.Size = UDim2.new(0, ICO, 0, ICO)
				bi.Position = UDim2.new(0, ICO_X, 0.5, 0)
			end
		end
	end
	topBarGui:GetAttributeChangedSignal("HudCompact"):Connect(function()
		place()
		compactLook()
		topBarGui:SetAttribute("HudCompactApplied", tonumber(topBarGui:GetAttribute("HudCompact")) or 0)
	end)
	compactLook()
	if (tonumber(topBarGui:GetAttribute("HudCompact")) or 0) > 0 then place() end
	topBarGui:SetAttribute("HudCompactReady", true)

	local si = math.floor(SET_H * 0.52)
	settingsIcon.AnchorPoint = Vector2.new(0.5, 0.5)