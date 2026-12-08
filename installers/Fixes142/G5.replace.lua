local button = frame:WaitForChild("TextButton")

-- [Fixes142] 🟢 « X Active Players » : lu sur l'attribut ReplicatedStorage.ActivePvPPlayers (posé par
--   le serveur), repeint à chaque changement ET quand l'interface du bouton est recréée (respawn).
--   Vert s'il y a des joueurs, blanc sinon. Aucune boucle.
do
	local function paint()
		local n = tonumber(ReplicatedStorage:GetAttribute("ActivePvPPlayers"))
		if not n or not updateLabel or not updateLabel.Parent then return end
		local txt = n .. " Active Players"
		local col = n == 0 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(0, 255, 0)
		if updateLabel.Text ~= txt then updateLabel.Text = txt end
		if updateLabel.TextColor3 ~= col then updateLabel.TextColor3 = col end
	end
	playerGui.ChildAdded:Connect(function(g)
		if g.Name ~= "1v1button" then return end
		task.spawn(function()
			local f = g:WaitForChild("Frame", 10)
			local l = f and f:WaitForChild("updatenbplayers", 10)
			if l then
				updateLabel = l   -- la nouvelle interface (sert aussi à placer les notifs)
				paint()
			end
		end)
	end)
	ReplicatedStorage:GetAttributeChangedSignal("ActivePvPPlayers"):Connect(paint)
	paint()
end
