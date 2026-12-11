		ui.number.Visible = keyboard and i <= 10 and HK.isKeys()   -- [HotbarKeys168]
		hotSlots[i] = ui
	end
	HK.build(hotbarFrame, slotSize)   -- [HotbarKeys168] LB / RB à gauche / à droite (manette)