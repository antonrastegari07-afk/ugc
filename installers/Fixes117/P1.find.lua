		-- Téléportation / respawn : on remplit le nouveau volume tout de suite
		if S.last and (center - S.last).Magnitude > 80 and S.em.Enabled then
			S.em:Emit(math.floor(S.rate * 4))
		end
		S.last = center
