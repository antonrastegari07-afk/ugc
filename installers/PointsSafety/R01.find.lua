		task.spawn(function()
			local totalPoints = d.tempsJoueurs[userId].base + d.tempsJoueurs[userId].future
			pcall(function() d.secureSave(userId, totalPoints) end)
		end)
