		-- Téléportation / respawn : on remplit le nouveau volume tout de suite
		-- [Fixes117] on regarde si TOI tu as sauté de plus de 80 studs (et plus le volume, qui est
		-- devant toi et passait derrière à chaque demi-tour → fausse « téléportation » → rafale).
		local rp = root.Position
		if S.lastRoot and (rp - S.lastRoot).Magnitude > 80 and S.em.Enabled then
			burst()
		end
		S.lastRoot = rp
		S.last = center
