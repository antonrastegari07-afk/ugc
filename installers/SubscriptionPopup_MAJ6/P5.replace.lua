		buyAction = function()
			pcall(function() Prompt:PromptProductPurchase(player, id) end)
		end
	end
	-- [SubPopup v6] fiche « MY SUBSCRIPTION » ouverte → remise à jour (ex. après un +1 mois)
	if detMult == mult and st.active then showDetails(mult) elseif detMult then hideDetails() end
end
