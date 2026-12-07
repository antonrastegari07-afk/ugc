			if ok then
				g.Enabled = false
				-- [Fixes121] 🪧 un autre script (billboards de tête) le RÉAFFICHAIT à chaque mise à jour
				--   → il clignotait. On le recache AUSSITÔT (même image, avant l'affichage) : 0 clignotement.
				hidden[g] = g:GetPropertyChangedSignal("Enabled"):Connect(function()
					if g.Enabled and Extra.lockAimOn and hidden[g] then g.Enabled = false end
				end)
			end
