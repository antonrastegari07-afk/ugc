				local eye = cfg.ADS.Scope and Extra.lockAimCfg().ScopeOverlay ~= false
					and (Extra.lockAimOn or (Extra.scopeEyeOn == true and ScopeAlpha > 0.02))
