				-- [Fixes149] la caméra passe à l'œil / revient à l'épaule pile au milieu de l'entrée / sortie,
				--   quand le verre est NOIR (voir le « clignement » de la lunette) → aucun saut de vue visible
				local eye = cfg.ADS.Scope and Extra.lockAimCfg().ScopeOverlay ~= false and ScopeAlpha >= 0.42
