		if tool.Parent ~= char and tool.Parent ~= bp then return end

		local data = {...}
		-- [Fixes136] 🫧 BULLE DE SPAWN : elle casse dès que SON porteur tire. La balle fait ses dégâts
		--   normalement (on ne touche pas au calcul des dégâts). « sheild respawn » enlève le ForceField.
		if char and tool.Parent == char and (action == "Rocket" or action == "Damage" or (action == "Flash" and data[1]))
			and char:GetAttribute("SpawnShielded") == true then
			char:SetAttribute("SpawnShielded", false)
		end
