			-- Téléporter
			local checkpoint = checkpointMap[savedName]
			if checkpoint then
				moveCharacter(character, checkpoint)
