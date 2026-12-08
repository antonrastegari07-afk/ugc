		if MyPlayer and not otherOn then   -- [Fixes151]
			local pg = MyPlayer:FindFirstChild("PlayerGui")
			if pg then
				for _, ch in ipairs(pg:GetChildren()) do
					if ch.Name=="MobileFireGui"