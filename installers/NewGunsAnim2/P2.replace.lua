			-- [NewGunsAnim v2] les 3 armes animées sont rangées dans ServerStorage ▸ NewGuns
			local SSg = game:GetService("ServerStorage")
			granted = SSg:FindFirstChild(reward.toolName) ~= nil
				or (SSg:FindFirstChild("NewGuns") ~= nil and SSg.NewGuns:FindFirstChild(reward.toolName) ~= nil)
