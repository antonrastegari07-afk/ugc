		local joining = false
		local originalText = joinBtn:IsA("TextButton") and joinBtn.Text
		local joinAttempt = 0
		local function resetJoin()
			joining = false
			joinAttempt += 1
			if joinBtn.Parent and originalText then joinBtn.Text = originalText end
		end
		table.insert(joinResets, resetJoin)
		joinBtn.Activated:Connect(function()
			if joining then return end
			if data.fake then return end   -- carte de démonstration (le bouton s'enfonce déjà en 3D)
			joinServerEvent = ReplicatedStorage:FindFirstChild("JoinArenaServer")
			if not joinServerEvent or not joinServerEvent:IsA("RemoteEvent") then
				warn("[ServerBrowser] JoinArenaServer indisponible (serveur non installé ?)")
				return
			end
			joining = true
			if joinBtn:IsA("TextButton") then joinBtn.Text = "..." end
			joinAttempt += 1
			local attempt = joinAttempt
			local ok, err = pcall(function() joinServerEvent:FireServer(data.jobId) end)
			if not ok then resetJoin(); warn("[ServerBrowser] Join : " .. tostring(err)); return end
			task.delay(15, function()
				if joining and attempt == joinAttempt then resetJoin() end
			end)
		end)
