				if typeof(io) == "Instance" then okSlide[io] = nil end
				if typeof(io) == "Instance" and slideJumpUsed[io] then return end   -- [Fixes137] c'était un saut
				WeaponMechanics._tryStartSlide()
