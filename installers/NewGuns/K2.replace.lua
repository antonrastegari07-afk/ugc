		-- [NewGuns v1] objets débloqués POUR TOUJOURS ({ nom = "gun" / "gear" }) : jamais retirés,
		-- même si la streak retombe à 0. Ancien joueur sans cette donnée → liste vide (rien de perdu).
		if type(d.unlocked) == "table" then
			for name, kind in pairs(d.unlocked) do
				if type(name) == "string" and (kind == "gun" or kind == "gear") then rec.unlocked[name] = kind end
			end
		end
		if type(d.tempTools) == "table" then
