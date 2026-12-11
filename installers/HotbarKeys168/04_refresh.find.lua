	for i, ui in ipairs(hotSlots) do
		paintSlot(ui, slotTools[i])
		ui.button.Visible = i <= shown and (inventoryOpen or slotTools[i] ~= nil)
	end