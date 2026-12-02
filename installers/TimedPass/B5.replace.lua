		-- ⏳ [TimedPass v1] si l'option 30 jours existe : fenêtre de choix (permanent / 30 jours)
		if _G.TimedPassChoice and _G.TimedPassChoice(GAMEPASS_ID) then return end
		MarketplaceService:PromptGamePassPurchase(player, GAMEPASS_ID)
