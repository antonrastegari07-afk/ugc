		local joining = false
		local originalText = joinBtn:IsA("TextButton") and joinBtn.Text
		local joinAttempt = 0
		-- [ServerPanel152] le texte « Join » est dans un TextLabel ENFANT (le « ... » d'avant était invisible)
		local joinLbl = joinBtn:FindFirstChild("TextLabel")
		local joinBase = joinLbl and joinLbl:IsA("TextLabel") and joinLbl.Text or nil
		local isFull = total >= Players.MaxPlayers
		local function setLbl(t)
			if joinLbl and joinLbl.Parent and joinBase then joinLbl.Text = t end
		end
		if isFull then setLbl("Full") end
		local function resetJoin()
			joining = false
			joinAttempt += 1
			if joinBtn.Parent and originalText then joinBtn.Text = originalText end
			setLbl(isFull and "Full" or joinBase)
			if JoinUI.current and JoinUI.current.btn == joinBtn then JoinUI.current = nil end
		end
		table.insert(joinResets, resetJoin)
		-- échec renvoyé par le serveur : message 2,5 s sur CE bouton, puis retour à « Join »
		local function showFail(reason)
			joinAttempt += 1
			local a = joinAttempt
			joining = true   -- bloque un double appui pendant le message
			setLbl(JoinUI.TEXT[reason] or JoinUI.TEXT.failed)
			task.delay(2.5, function() if a == joinAttempt then resetJoin() end end)
		end
		joinBtn.Activated:Connect(function()
			JoinUI.play(JoinUI.CLICK)   -- [ServerPanel152] le son de clic, même si on attend déjà
			if joining then return end
			if data.fake then return end   -- carte de démonstration (le bouton s'enfonce déjà en 3D)
			joinServerEvent = ReplicatedStorage:FindFirstChild("JoinArenaServer")
			if not joinServerEvent or not joinServerEvent:IsA("RemoteEvent") then
				warn("[ServerBrowser] JoinArenaServer indisponible (serveur non installé ?)")
				return
			end
			joining = true
			if joinBtn:IsA("TextButton") and joinBtn.Text ~= "" then joinBtn.Text = "..." end
			setLbl(JoinUI.TEXT.joining)
			joinAttempt += 1
			local attempt = joinAttempt
			JoinUI.current = { btn = joinBtn, fail = showFail,
				teleport = function() if attempt == joinAttempt then setLbl(JoinUI.TEXT.teleport) end end }
			local ok, err = pcall(function() joinServerEvent:FireServer(data.jobId) end)
			if not ok then resetJoin(); warn("[ServerBrowser] Join : " .. tostring(err)); return end
			task.delay(15, function()
				if joining and attempt == joinAttempt then showFail("failed") end
			end)
		end)
