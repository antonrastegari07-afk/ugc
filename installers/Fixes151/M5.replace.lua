	tool.Destroying:Connect(function()
		-- [Fixes151] arme d'une vie précédente, ou redonnée par le serveur pendant qu'une autre est en main :
		--   on ne range que NOS objets (avant : la lunette et les boutons de l'arme tenue étaient effacés)
		if Extra.detached or Extra.otherActive() then
			Extra.detach(); Extra.ownCleanup()
			return
		end
		HardResetVisualState()
		CleanupAllMobileUI()
