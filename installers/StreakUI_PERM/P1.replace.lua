-- [StreakUI v5] installeur unique : récompenses permanentes + mot PERMANENT + OK vert + jours dorés
-- ♾️ [StreakUI v2] RÉCOMPENSES PERMANENTES (type "perm" dans StreakRewardsConfig)
--    Possédées TANT QUE LA STREAK TIENT : rien de plus n'est sauvegardé, on regarde
--    « jour réclamé » + « streak actuelle ≥ ce jour ». Pendant la fenêtre de recover
--    (streak perdue mais récupérable aujourd'hui), on garde l'ancienne streak.
local function permEffStreak(rec)
	local s = rec.streak or 0
	if rec.recoverDeadline and rec.recoverDeadline > os.time() then s = math.max(s, rec.prevStreak or 0) end
	return s
end
local function permActive(rec, kind)
	local out, s = {}, permEffStreak(rec)
	for day, r in pairs(Config.Rewards) do
		if r.type == "perm" and r.kind == kind and rec.claimedSet[day] and s >= day then out[r.toolName] = true end
	end
	return out
end
-- objets du sac (Slap Hand, coils) actifs · nil = données pas encore chargées
_G.GetStreakPermGear = function(userId)
	local rec = flameData[userId]
	return rec and permActive(rec, "gear") or nil
end
-- donne / retire les objets permanents du sac (copies marquées StreakPerm, jamais celles d'un gamepass)
_G.StreakPermSync = function(player)
	if not player or not player.Parent then return end
	local rec = flameData[player.UserId]
	if not rec then return end
	local want = permActive(rec, "gear")
	local function hasTool(c, name)
		if not c then return false end
		for _, t in ipairs(c:GetChildren()) do
			if t:IsA("Tool") and t.Name == name then return true end
		end
		return false
	end
	local removed = false
	for _, h in ipairs({ player:FindFirstChildOfClass("Backpack"), player.Character, player:FindFirstChild("StarterGear") }) do
		for _, c in ipairs(h and h:GetChildren() or {}) do
			if c:IsA("Tool") and c:GetAttribute("StreakPerm") == true and not want[c.Name] then
				if h == player.Character then
					local hum = h:FindFirstChildOfClass("Humanoid")
					if hum then pcall(function() hum:UnequipTools() end) end
				end
				c:Destroy()
				removed = true
			end
		end
	end
	-- s'il a AUSSI le gamepass de cet objet : GamepassTools le lui redonne tout de suite
	if removed and _G.GamepassToolsSync then task.defer(_G.GamepassToolsSync, player) end
	local pa = _G.PlayersInArena
	if player:GetAttribute("InArena") == true or (type(pa) == "table" and pa[player.UserId]) then return end
	local SS = game:GetService("ServerStorage")
	for name in pairs(want) do
		local tpl = SS:FindFirstChild(name)
		if tpl and tpl:IsA("Tool") then
			local sg = player:FindFirstChild("StarterGear")
			if sg and not hasTool(sg, name) then
				local t = tpl:Clone() ; t:SetAttribute("StreakPerm", true) ; t.Parent = sg
			end
			local bp = player:FindFirstChildOfClass("Backpack")
			if bp and not hasTool(bp, name) and not hasTool(player.Character, name) then
				local t = tpl:Clone() ; t:SetAttribute("StreakPerm", true) ; t.Parent = bp
			end
		elseif not tpl then
			warn("[Streak] Outil permanent introuvable dans ServerStorage : " .. tostring(name))
		end
	end
end

-- ✅ API pour le système 1v1 : set des armes temporaires ACTIVES (non expirées)
