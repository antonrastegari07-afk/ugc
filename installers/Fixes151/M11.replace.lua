		if ScopeGui then ScopeGui:Destroy(); ScopeGui=nil; ScopeCanvas=nil; ScopeScale=nil end
		ScopeAlpha = 0
		scopeEls, scopeKey, scopeMaskKey = nil, nil, nil                    -- [Fixes151]
		Extra.aimDragInput, Extra.aimDragLast, Extra.btnLook = nil, nil, nil
