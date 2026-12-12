			local upAllow     = jumpV * CONFIG.Fly.MaxUpSpeedMultiplier + CONFIG.Fly.MaxUpSpeedFlat
			if ham and ham.active then upAllow = math.max(upAllow, ham.up) end   -- [Noel179] 🔨 montée d'un rebond
