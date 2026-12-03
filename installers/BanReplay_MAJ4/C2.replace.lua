		--  [BanReplay v4] le point de chargement serveur suit le joueur du replay
		--  (4 envois / s max, et un « je suis toujours là » toutes les 5 s en pause).
		local focusEv2 = ReplicatedStorage:FindFirstChild("AdminBanReplayFocus")
		local streamAt, streamPos = 0, nil
		local function streamAround(pos)
			if not focusEv2 or not pos then return end
			local now = os.clock()
			if now - streamAt < 0.25 then return end
			if streamPos and (pos - streamPos).Magnitude < 8 and now - streamAt < 5 then return end
			streamAt, streamPos = now, pos
			focusEv2:FireServer(pos)
		end
