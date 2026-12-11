	for i, ui in ipairs(hotSlots) do
		paintSlot(ui, slotTools[i])
		ui.button.Visible = i <= shown and (inventoryOpen or slotTools[i] ~= nil)
	end
	HK.update()   -- [HotbarKeys168] badges LB / RB seulement si la barre montre au moins une case