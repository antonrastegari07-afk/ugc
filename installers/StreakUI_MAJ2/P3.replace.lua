		elseif reward.type == "perm" then
			-- [StreakUI v2] permanent : le jour réclamé suffit (gardé tant que la streak ≥ ce jour)
			granted = game:GetService("ServerStorage"):FindFirstChild(reward.toolName) ~= nil
			if not granted then errCode = "missing_tool" end

		elseif reward.type == "tool" then
