			if Extra.aimDragInput == input then Extra.aimDragInput, Extra.aimDragLast = nil, nil end   -- [Fixes144]
			if Extra.holdScope() then
				local scoped = Aiming or Extra.lockAimOn
