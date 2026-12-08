		if MyPlayer then
			local pg = MyPlayer:FindFirstChild("PlayerGui")
			if pg then
				for _, ch in ipairs(pg:GetChildren()) do
					if ch.Name=="MobileFireGui"