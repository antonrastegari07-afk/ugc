local announced = {}  -- [player] = true tant qu'il est "annoncé dans l'obby"

-- [PvPRestrict158] ⛔ un joueur restreint / banni du PvP qui ENTRE dans la zone PvP par un autre chemin que
--   le bouton (vol, saut, glitch…) est renvoyé à son checkpoint (téléport sûr du jeu : il garde ses outils)
--   + le message de restriction. Les joueurs en arène sont gérés par le système d'arène (pas touchés ici).
local pvpEjecting = {}
local function pvpEject(player)
	local char = player.Character
	local sp = player.RespawnLocation
	local spOk = sp and sp.Parent and sp:IsA("BasePart")
	if spOk then
		local p = sp.Position   -- un checkpoint DANS la zone (spawn d'arène) ne sert pas de sortie
		spOk = not (p.X >= minX and p.X <= maxX and p.Y >= minY and p.Y <= maxY and p.Z >= minZ and p.Z <= maxZ)
	end
	if char and spOk and _G.SafeTeleport then
		local ok, moved = pcall(_G.SafeTeleport, char, sp.CFrame * CFrame.new(0, 4, 0))
		if ok and moved ~= false then return end
	end
	if player.Parent then player:LoadCharacter() end
end
local function pvpBlockedInZone(player)
	if ADMIN_IDS[player.UserId] or not _G.PvPRestrict then return false end
	if player:GetAttribute("InArena") == true then return false end
	if pvpEjecting[player] then return true end
	if not _G.PvPRestrict.Blocked(player) then return false end
	pvpEjecting[player] = true
	task.delay(3, function()
		pvpEjecting[player] = nil
		-- filet : toujours dans la zone 3 s après (téléport raté) → il réapparaît à son checkpoint
		local c = player.Parent and player.Character
		if c and isInZone(c) and player:GetAttribute("InArena") ~= true and _G.PvPRestrict.Blocked(player) then
			player:LoadCharacter()
		end
	end)
	warn("⛔ [PvPRestrict158] " .. player.Name .. " (restreint PvP) est entré dans la zone PvP → renvoyé à son checkpoint")
	task.defer(function() if player.Parent then pvpEject(player) end end)
	return true
end

local function addToZone(player)
	if playersInZone[player] then return end
	if pvpBlockedInZone(player) then return end   -- [PvPRestrict158] pas d'armes, pas de compte, sorti de la zone
