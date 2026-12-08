		table.insert(conns, Players.LocalPlayer.CharacterRemoving:Connect(function()
			HardResetVisualState()
			CleanupAllMobileUI()
