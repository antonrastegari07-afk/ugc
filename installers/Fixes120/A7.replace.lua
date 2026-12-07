			if vm.dot then vm.dot.Transparency = 1 - math.clamp((self.aimAlpha - 0.55) / 0.4, 0, 1) end
		end
		-- [Fixes120] 🏃 3e personne (vue lock) : mêmes mouvements que les autres armes sur les épaules.
		--   Le tir vise toujours le curseur : ces petits mouvements des bras ne changent pas la précision.
		local mo = self.sh and (not ctx.fp()) and ctx.motion and ctx.motion() or nil
		-- optimisé : en 1re personne (mo = nil), on remet les épaules UNE fois puis plus rien
		if self.sh and (mo or not self.shIdle) then
			self.shIdle = (mo == nil)
			local torso = self.char and self.char:FindFirstChild("Torso")
			for side, s in pairs(self.sh) do
				local m = motionCF(torso, mo, side, 1)
				if mo and mo.slide and math.abs(mo.slide) > 1e-4 then
					m = m * CFrame.Angles(0, 0, mo.slide * 0.5)   -- slide : l'arme penche
				end
				applyMotion(s.m, s.base, m)
			end
		end
