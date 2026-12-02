		if n % 8 == 0 then   -- toutes les 16 s : on revérifie qu'aucun bouton n'a été oublié
			for _, d in ipairs(playerGui:GetDescendants()) do
				if not known[d] then track(d) end
			end
		end
