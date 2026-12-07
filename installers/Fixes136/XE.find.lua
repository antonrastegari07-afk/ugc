LP:GetAttributeChangedSignal(SETTING):Connect(function()
	layout = decode(LP:GetAttribute(SETTING)); relayoutAll()
end)
