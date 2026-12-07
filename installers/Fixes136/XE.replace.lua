-- [Fixes136] repeint tous les boutons avec le look choisi
local function repaintAll()
	for btn in pairs(managed) do
		if btn == jumpBtn then discLook(jumpImg, jumpInput and "press" or "idle")
		elseif btn == viewBtn then discLook(viewImg, viewInput and "press" or "idle")
		elseif btn.Parent then paintState(btn) end
	end
end
LP:GetAttributeChangedSignal(SETTING):Connect(function()
	layout = decode(LP:GetAttribute(SETTING)); relayoutAll(); repaintAll()   -- [Fixes136]
end)
