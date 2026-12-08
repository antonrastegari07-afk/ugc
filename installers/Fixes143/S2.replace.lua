				-- [Fixes143] la lunette s'affiche aussi en visée épaule (mode lock), pas seulement en 1re personne
				local target = (Aiming or (Extra.lockAimOn and Extra.lockAimCfg().ScopeOverlay ~= false)) and 1 or 0
				ScopeAlpha += (target - ScopeAlpha) * math.clamp(dt * cfg.ADS.ScopeSpeed, 0, 1)
				if math.abs(ScopeAlpha - target) < 0.01 then ScopeAlpha = target end
				if ScopeAlpha > 0.001 and not ScopeGui then CreateScope() end
				if ScopeGui then
					local on = ScopeAlpha > 0.001
					if ScopeGui.Enabled ~= on then ScopeGui.Enabled = on end
					if on then LayoutScope(dt) elseif scopeEls then scopeEls.prevLook = nil end   -- n'écrit que si quelque chose a changé
				end
