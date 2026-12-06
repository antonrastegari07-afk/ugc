			for _, e in ipairs(s.emitters) do e.Enabled = near end
			if s.hl then s.hl.Enabled = near end   -- [Fixes119] contour seulement de près (économie GPU, surtout mobile)
