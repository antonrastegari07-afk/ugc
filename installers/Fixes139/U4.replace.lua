local FOOT_H, SAVE_H, BOT_M = 64, 64, 12   -- [Fixes139] hauteurs du bas (plus petites en mode compact)
local function layout()
	local inSub = sub.Visible
	local bottomH = inSub and 0 or FOOT_H
	local saveH = saveBar.Visible and SAVE_H or 0
	bottomRow.Visible = not inSub
	tabsRow.Visible = not inSub
	list.Visible = not inSub
	saveBar.Position = UDim2.new(0, 14, 1, -(BOT_M + bottomH))
	list.Size = UDim2.new(1, -28, 1, -(LIST_Y + BOT_M + bottomH + saveH))
	cover.Size = list.Size
	cover.Visible = (not loaded) and not inSub
	sub.Size = UDim2.new(1, 0, 1, -(58 + saveH))
end
layout()

-- [Fixes139] 📱 MOBILE SEULEMENT : on voit PLUS de la liste. Titre, bouton X et onglets plus petits
--   en haut (la liste commence 30 px plus haut), boutons PROFILE / FEEDBACK et SAVE / CANCEL moins
--   hauts en bas. PC / console : exactement comme avant.
do
	local function lblOf(b) return b and b:FindFirstChildOfClass("TextLabel") end
	applyCompact = function(on)
		titleLbl.TextSize = on and 22 or 26
		titleLbl.Position = on and UDim2.fromOffset(16, 3) or UDim2.fromOffset(18, 6)
		titleLbl.Size = on and UDim2.new(1, -80, 0, 36) or UDim2.new(1, -90, 0, 46)
		local cs = closeBtn.Parent
		cs.Size = on and UDim2.fromOffset(38, 36) or UDim2.fromOffset(44, 46)
		cs.Position = on and UDim2.new(1, -10, 0, 4) or UDim2.new(1, -12, 0, 8)
		local cl = lblOf(closeBtn)
		if cl then cl.TextSize = on and 18 or 22 end
		tabsRow.Position = on and UDim2.fromOffset(14, 44) or UDim2.fromOffset(14, 60)
		tabsRow.Size = on and UDim2.new(1, -28, 0, 38) or UDim2.new(1, -28, 0, 48)
		for _, t in pairs(tabs) do
			local slot = t.btn.Parent
			if slot then slot.Size = UDim2.new(1, 0, 0, on and 36 or 46) end
		end
		LIST_Y = on and 86 or 114
		list.Position = UDim2.fromOffset(14, LIST_Y)
		cover.Position = list.Position
		FOOT_H, SAVE_H, BOT_M = on and 48 or 64, on and 48 or 64, on and 8 or 12
		bottomRow.Size = UDim2.new(1, -28, 0, on and 40 or 54)
		bottomRow.Position = UDim2.new(0, 14, 1, -BOT_M)
		saveBar.Size = UDim2.new(1, -28, 0, on and 40 or 54)
		for _, b in ipairs({ statsBtn, feedbackBtn, saveBtn, cancelBtn }) do
			local l = lblOf(b)
			if l then l.TextSize = on and 16 or 18 end
		end
		layout()
		task.defer(updateSpacer)
	end
	if COMPACT then applyCompact(true) end
end
