	-- [ServerPanel152] « FIND MATCH » : on ouvre le panel PUIS on vérifie qu'il est vraiment à l'écran.
	--   Pas encore là (menu en cours de chargement, autre fenêtre devant…) → 2e essai ; la popup ne se
	--   ferme qu'une fois le panel ouvert. Le bouton affiche « OPENING... » pendant l'attente.
	local function browserShown()
		local sg = playerGui:FindFirstChild("Servers")
		local f = sg and sg:IsA("ScreenGui") and sg.Enabled and sg:FindFirstChild("ShopFrame", true)
		return f ~= nil and f:IsA("GuiObject") and f.Visible
	end
	local opening = false
	goBtn.Activated:Connect(function()
		if opening then return end
		opening = true
		local lbl = goBtn:FindFirstChildWhichIsA("TextLabel")
		if lbl then lbl.Text = "OPENING..." end
		openServerBrowser()
		task.delay(0.4, function()
			if my ~= closeToken then return end
			if browserShown() then close() return end
			openServerBrowser()   -- 2e essai
			task.delay(0.8, function()
				if my ~= closeToken then return end
				close()
				if not browserShown() then openServerBrowser() end   -- dernier essai, popup fermée
			end)
		end)
	end)
