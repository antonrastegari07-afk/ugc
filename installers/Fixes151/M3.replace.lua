		table.insert(conns, Players.LocalPlayer.CharacterRemoving:Connect(function()
			HardResetVisualState()
			CleanupAllMobileUI()
			Extra.detach()   -- [Fixes151] plus aucune écoute ni aucun effacement venant de l'ancienne vie
