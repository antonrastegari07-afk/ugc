		badges[ps.badge].Visible = owned[ps.id] == true or set[ps.label:sub(2)] == true
	end
	for _, m in ipairs({ 5, 10 }) do   -- [SubPopup v6] attribut posé par TimedPasses (fin de l'abonnement)
		local exp = tonumber(p:GetAttribute("TimedPassX" .. m))
		badges["sub" .. m].Visible = exp ~= nil and exp > os.time() and not badges["boost" .. m].Visible
	end
