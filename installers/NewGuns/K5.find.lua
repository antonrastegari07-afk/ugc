			granted = game:GetService("ServerStorage"):FindFirstChild(reward.toolName) ~= nil
			if not granted then errCode = "missing_tool" end
