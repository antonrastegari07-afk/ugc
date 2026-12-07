workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	table.clear(tries); table.clear(corr); table.clear(tf)   -- écran tourné / redimensionné : on remesure [Fixes129]
	relayoutAll()
end)