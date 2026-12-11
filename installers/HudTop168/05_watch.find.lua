	gui:GetPropertyChangedSignal("Enabled"):Connect(relayout)
	gui.DescendantAdded:Connect(relayout)