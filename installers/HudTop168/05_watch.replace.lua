	gui:GetPropertyChangedSignal("Enabled"):Connect(relayout)
	gui.DescendantAdded:Connect(relayout)
	-- [HudTop168] les boutons du haut ont changé de forme → on refait la mise en page
	gui.AttributeChanged:Connect(function(n)
		if n == "HudCompactApplied" or n == "HudCompactReady" then relayout() end
	end)