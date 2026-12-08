		SCOPE.hideUI(false)   -- [Fixes145] interfaces remises comme avant
		if Extra.freeScope then Extra.freeScope(false) end
		if Extra.scopeEyeOn then Extra.scopeEyeOn = false; SetWholeCharacterHidden(false) end
		if ScopeGui then ScopeGui:Destroy(); ScopeGui=nil; ScopeCanvas=nil; ScopeScale=nil; ScopeAlpha=0 end
