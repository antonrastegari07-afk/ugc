			if Extra.holdScope() then
				-- [Fixes144] glisser le doigt depuis le bouton = tourner la vue (comme le bouton de tir)
				Extra.aimDragInput, Extra.aimDragLast = input, active[input]
				if not Extra.aimInput.mobile then Extra.toggleMobileAim() end
			end
