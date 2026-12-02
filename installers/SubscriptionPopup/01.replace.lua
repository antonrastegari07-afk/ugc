_G.TimedPassChoice = function(passId)
	-- ⏳ [SubPopup v1] les boutons « Subsciption » ont leur propre fenêtre : le bouton permanent achète en direct
	if _G.SubscriptionPopupActive then return false end
	local mult = PASS_TO_MULT[tonumber(passId) or 0]
