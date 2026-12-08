		Extra.mobileAimTouches = nil
		-- [Fixes144] bouton recréé pendant qu'on tient la lunette : on en sort proprement (pas de visée bloquée)
		if Extra.aimDragInput then
			Extra.aimDragInput, Extra.aimDragLast = nil, nil
			if Extra.aimInput and Extra.aimInput.mobile then Extra.requestAim("mobile", false) end
		end
		if Extra.mobileAimGui then Extra.mobileAimGui:Destroy() end
