				-- [Fixes150] arme à LUNETTE : la caméra ne bouge PAS (ni rapprochement ni épaule) → la lunette vise
				--   EXACTEMENT le même rayon que le curseur juste avant de viser. Seul le zoom (FOV) change.
				if la > 0 and not (cfg.ADS.Scope and Extra.lockAimCfg().ScopeOverlay ~= false) then
					local LA = Extra.lockAimCfg()
