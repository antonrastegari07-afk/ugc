			folder:Destroy()
			pcall(function()   -- [BanReplay v4] on rend le point de chargement
				local fe = ReplicatedStorage:FindFirstChild("AdminBanReplayFocus")
				if fe then fe:FireServer(nil) end
			end)
