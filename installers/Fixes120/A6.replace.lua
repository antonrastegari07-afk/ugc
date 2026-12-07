		pcall(function() RunService:UnbindFromRenderStep(self.stepName) end)
		-- [Fixes120] épaules remises exactement comme avant
		for _, s in pairs(self.sh or {}) do
			if s.m.Parent then s.m.C0 = s.base end
		end
		self.sh = nil
