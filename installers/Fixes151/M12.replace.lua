	Extra.refreshMobileAim = function()
		local b = Extra.mobileAimButton
		if not b then return end
		-- [Fixes151] bouton effacé de l'extérieur → recréé UNE fois (au calme), seulement si l'arme est en main
		if not b:IsDescendantOf(game) then
			Extra.mobileAimButton = nil
			if not Extra.aimHeal and not Extra.detached and MyCharacter and tool.Parent == MyCharacter then
				Extra.aimHeal = true
				task.defer(function()
					Extra.aimHeal = nil
					if not Extra.detached and MyCharacter and tool.Parent == MyCharacter then pcall(Extra.createMobileAim) end
				end)
			end
			return
		end
