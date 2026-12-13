local OpenBE   = folder:WaitForChild("Open")
-- [Lag187] event fini ou réservé aux testeurs : même règle que le serveur, vérifiée AVANT de
-- construire la fenêtre. Si l'event n'est pas pour ce joueur, on n'en construit rien
-- (avant : ~700 éléments d'interface créés pour rien à chaque arrivée).
-- Marge de 2 jours sur la date : en cas de doute, l'ancien comportement reste.
do
	local uid187 = player.UserId
	local TM187 = C.TestMode or {}
	local tester187 = TM187.Enabled ~= false and (C.IsTester(uid187) or SVC.RunService:IsStudio())
	local allowed187 = (C.Enabled ~= false) or C.IsTester(uid187)
	local visible187 = true
	local e187 = C.EndUTC
	if type(e187) == "table" and not tester187 then
		local ok187, t187 = pcall(function()
			return DateTime.fromUniversalTime(e187.Year, e187.Month, e187.Day, e187.Hour or 0, e187.Minute or 0, 0).UnixTimestamp
		end)
		if ok187 and type(t187) == "number" then
			visible187 = DateTime.now().UnixTimestamp < t187 + (C.ShowAfterEndDays or 3) * 86400 + 2 * 86400
		end
	end
	if not allowed187 or not visible187 then
		local function off187(d)
			if d:IsA("ProximityPrompt") and d.Name == "HalloweenEventPrompt" then d.Enabled = false end
		end
		for _, d in ipairs(workspace:GetDescendants()) do off187(d) end
		workspace.DescendantAdded:Connect(off187)
		PushRE.OnClientEvent:Connect(function() end)   -- les messages du serveur ne s'empilent pas
		return
	end
end
