		badges[ps.badge].Visible = owned[ps.id] == true or num("b" .. ps.label:sub(2)) == 1
	end
	for _, m in ipairs({ 5, 10 }) do   -- [SubPopup v6] fin d'abonnement lue par PUBLIC PROFILE (s5 / s10)
		local exp = num("s" .. m)
		badges["sub" .. m].Visible = exp ~= nil and exp > os.time() and not badges["boost" .. m].Visible
	end
