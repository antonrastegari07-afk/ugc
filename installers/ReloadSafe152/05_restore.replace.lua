local function teleportAfterReload(player, character, cf)
	-- [ReloadSafe152] 1) on revérifie l'endroit SUR CE SERVEUR (sol fixe + place pour le corps)
	--   → endroit pas sûr : false = le joueur va sur son checkpoint à la place
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return false end
	local stand = ReloadSafe.stand(hum, hrp)
	local floorY = ReloadSafe.floorAt(cf.Position - Vector3.new(0, stand, 0), ReloadSafe.params())
	if not floorY then
		warn("💤 [ReloadSafe152] " .. player.Name .. " : position AFK pas sûre → retour au checkpoint")
		return false
	end
	cf = CFrame.new(cf.Position.X, floorY + stand, cf.Position.Z) * cf.Rotation
	-- 2) on fait charger la zone chez le client AVANT de le déplacer (4 s max)
	pcall(function() player:RequestStreamAroundAsync(cf.Position, 4) end)
	if not player.Parent or player.Character ~= character or _G.PlayersInArena[player.UserId] then return false end
	local ac = _G.AntiFlyTP
	if type(ac) == "table" and type(ac.AddGrace) == "function" then
		pcall(ac.AddGrace, player, 8, "afk_reload")
	end
	-- 3) téléport sûr en mode « sol obligatoire » : le client attend d'avoir le sol sous les pieds
	safeTeleport(character, cf, true)
	return true
end