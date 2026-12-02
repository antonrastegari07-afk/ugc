-- 🛡️ [CPFix v1] checkpoint à utiliser pour un nom sauvegardé : le bon, sinon le plus proche
--    EXISTANT en dessous (checkpoint renommé / supprimé / autre map) au lieu de rien du tout.
function CPFix.resolve(name)
	if not name then return nil end
	local part = checkpointMap[name]
	if part and part.Parent then return part end
	local num = getCheckpointNumber(name)
	if not num then return nil end
	for n = num, 1, -1 do
		local p = checkpointCache[n]
		if p and p.Parent then return p end
	end
	return nil
end

-- Le joueur est-il VRAIMENT sur ce checkpoint (ou à cette position) ?
function CPFix.isNear(character, target)
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not hrp or not target then return false end
	local M = CPFix.MARGIN
	if typeof(target) == "CFrame" then
		return (hrp.Position - target.Position).Magnitude <= M
	end
	if not target.Parent then return false end
	local rel = target.CFrame:PointToObjectSpace(hrp.Position)
	return math.abs(rel.X) <= target.Size.X / 2 + M and math.abs(rel.Y) <= target.Size.Y / 2 + M
		and math.abs(rel.Z) <= target.Size.Z / 2 + M
end

-- Téléporte puis VÉRIFIE (3 essais max). Confirme la position seulement si c'est bon.
-- Appelée depuis un thread de spawn : annulée automatiquement si le perso change.
function CPFix.moveAndConfirm(player, character, target)
	local userId = player.UserId
	for attempt = 1, 3 do
		if not player.Parent or player.Character ~= character or _G.PlayersInArena[userId] then return false end
		if typeof(target) == "CFrame" then
			teleportAfterReload(player, character, target)
		else
			if not target.Parent then return false end
			moveCharacter(character, target)
		end
		task.wait(attempt == 1 and 0.4 or 1)
		if player.Parent and player.Character == character and CPFix.isNear(character, target) then
			CPFix.confirmed[userId] = true
			return true
		end
	end
	warn(string.format("⚠️ [CPFix] %s : téléportation vers sa progression non confirmée après 3 essais "
		.. "(nouvel essai au prochain respawn, sauvegarde protégée)", player.Name))
	return false
end

local function handleCharacterSpawn(player, character)
