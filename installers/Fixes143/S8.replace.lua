			active[input] = Vector2.new(input.Position.X, input.Position.Y)
			-- [Fixes143] lunette de sniper : on entre dans la lunette dès que le doigt se pose
			if Extra.holdScope() and not Extra.aimInput.mobile then Extra.toggleMobileAim() end
		end)
