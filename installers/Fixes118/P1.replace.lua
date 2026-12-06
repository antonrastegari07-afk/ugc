		-- [Fixes118] ❄️ le volume NE SUIT PLUS la caméra : il est centré sur toi, toujours dans le même sens.
		-- Avant, il était devant toi et tournait avec la caméra : en tournant sur toi-même, il balayait
		-- tout autour et les flocons s'empilaient près de toi (de plus en plus).
		-- Maintenant, tourner sur soi-même ne change RIEN. Il n'avance que quand tu COURS (et en douceur).
		local want = Vector3.zero
		if flat.Magnitude > 4 then
			local lead = flat * CFG.LEAD
			if lead.Magnitude > CFG.LEAD_MAX then lead = lead.Unit * CFG.LEAD_MAX end
			want = flat.Unit * (CFG.AHEAD * S.scale) + lead
		end
		S.off = (S.off or Vector3.zero):Lerp(want, S.lite and 0.3 or 0.15)   -- ~1 s pour suivre un demi-tour
		local center = root.Position + S.off + Vector3.new(CFG.UPWIND, CFG.UP * S.scale, 0)
		S.part.CFrame = CFrame.new(center)
