				local target = Aiming and 1 or 0
				ScopeAlpha += (target - ScopeAlpha) * math.clamp(dt * cfg.ADS.ScopeSpeed, 0, 1)
				if math.abs(ScopeAlpha - target) < 0.01 then ScopeAlpha = target end
				if ScopeGui then
					ScopeGui.Enabled = (ScopeAlpha > 0.001)
					if ScopeCanvas then ScopeCanvas.GroupTransparency = 1 - ScopeAlpha end
					if ScopeScale then ScopeScale.Scale = 1 + (1 - ScopeAlpha) * 0.12 end  -- "pose à l'œil"
				end
