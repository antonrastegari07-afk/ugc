			local SSx = game:GetService("ServerStorage")
			local ngx = SSx:FindFirstChild("NewGuns")   -- [NewGuns v1] les nouvelles armes sont rangées là
			granted = SSx:FindFirstChild(reward.toolName) ~= nil
				or (ngx ~= nil and ngx:FindFirstChild(reward.toolName) ~= nil)
			if not granted then errCode = "missing_tool" end
			if granted and reward.forever == true then   -- [NewGuns v1] débloqué POUR TOUJOURS (déjà à lui → rien ne change)
				rec.unlocked = rec.unlocked or {}
				rec.unlocked[reward.toolName] = reward.kind
			end
