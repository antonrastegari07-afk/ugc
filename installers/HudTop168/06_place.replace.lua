		local bell  = findBell()
		local shift = bell and (SET_H + GAP) or 0
		-- [HudTop168] place qui manque en haut (demandé par HudLayoutClient, attribut « HudCompact ») :
		--   1 = How To Play devient un rond « ? » · 2 = la série devient aussi un rond (icône seule)
		local cp = tonumber(topBarGui:GetAttribute("HudCompact")) or 0
		local htpW, htpY = (cp >= 1) and SET_H or WIDE, (cp >= 1) and yBig or ySmall
		local stW, stY = (cp >= 2) and SET_H or WIDE_S, (cp >= 2) and yBig or ySmall
		bouton.Size = UDim2.new(0, htpW, 0, (cp >= 1) and SET_H or BAR_H)
		badge.Size  = UDim2.new(0, stW, 0, (cp >= 2) and SET_H or BAR_H)

		if isMobile then