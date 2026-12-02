--════════════════════════════════════════════════════════════════════════════
-- 🛡️ POINTS SAFETY — filet anti-perte de points   [PtsSafe v1]
--    📍 ModuleScript dans ServerScriptService (créé par l'installeur, chargé par « time »)
--
--  LE PROBLÈME : une sauvegarde de points peut échouer (budget DataStore épuisé,
--  fermeture de tous les serveurs, panne Roblox). Si le joueur part à ce moment,
--  ce qu'il avait gagné ou ACHETÉ depuis la dernière sauvegarde réussie était perdu.
--
--  LA SOLUTION : une copie de secours dans MemoryStore, qui a un quota SÉPARÉ des
--  DataStores (elle marche encore quand les DataStores saturent).
--    • écrite : achat de points en Robux, départ dont la sauvegarde échoue, fermeture serveur
--    • relue au chargement : utilisée SEULEMENT si elle est PLUS RÉCENTE que la sauvegarde
--      normale (comparaison des heures) → une copie ancienne ne peut jamais écraser du récent
--    • « réparation » : dès que possible, la valeur est réécrite dans PlayerData_v2, mais
--      seulement si la fiche n'a pas été sauvegardée depuis (écriture conditionnelle)
--  Tout ce qui est récupéré est noté dans PointLossIncidents_v1 (consultable).
--
--  🔎 DIAGNOSTIC d'un joueur (console serveur F9, ou barre de commande en Play) :
--        _G.PointsForensics(userId)
--════════════════════════════════════════════════════════════════════════════

local DSS = game:GetService("DataStoreService")
local MSS = game:GetService("MemoryStoreService")
local Players = game:GetService("Players")

local PtsSafe = {}
if _G.PtsSafe then return _G.PtsSafe end   -- déjà chargé
_G.PtsSafe = PtsSafe

local TTL       = 45 * 86400                       -- maximum autorisé par MemoryStore
local PENDING   = MSS:GetSortedMap("PendingPoints_v1")
local MAIN      = DSS:GetDataStore("PlayerData_v2")
local OLD_V1    = DSS:GetDataStore("PlayerData_v1")
local TOP       = DSS:GetOrderedDataStore("TopPoints_v1")
local INCIDENTS = DSS:GetDataStore("PointLossIncidents_v1")

-- ⚙️ Si tu es passé de PlayerData_v1 à PlayerData_v2 EXPRÈS pour remettre tout le
--    monde à zéro, mets false : sinon un joueur sans fiche v2 retrouve sa fiche v1.
PtsSafe.USE_V1_FALLBACK = true

local function valid(p)
	return type(p) == "number" and p == p and p >= 0 and p <= 1000000000000
end

function PtsSafe.log(userId, kind, info)
	task.spawn(function()
		pcall(function()
			INCIDENTS:SetAsync(string.format("ev_%d_%d_%s", userId, os.time(), kind), {
				userId = userId, kind = kind, info = info, timestamp = os.time(), job = game.JobId,
			})
		end)
	end)
end

-- Même règle que LossGuard (sans rien journaliser) : une valeur que LossGuard
-- bloquerait (chute brutale non expliquée) n'est JAMAIS mise de côté.
local function lossGuardWouldBlock(userId, value)
	local LG = _G.LossGuard
	if not LG or not LG.getLastSaved then return false end
	local prev = LG.getLastSaved(userId)
	if not prev or prev <= 1000 or value >= prev * 0.5 then return false end
	local ugc = (LG.getTotalRecentUGCSpend and LG.getTotalRecentUGCSpend(userId, 120)) or 0
	local tolerance = math.max(10000, ugc * 0.10)
	return not (ugc > 0 and (prev - value) <= ugc + tolerance)
end

-- Copie de secours (rapide, quota séparé). Renvoie true si écrite.
function PtsSafe.stash(userId, points, why)
	userId = tonumber(userId)
	if not userId or not valid(points) then return false end
	if lossGuardWouldBlock(userId, points) then
		warn(string.format("🛡️ [PtsSafe] copie de secours REFUSÉE pour %d (%s) : chute brutale non expliquée", userId, tostring(why)))
		return false
	end
	local rec = { p = math.floor(points * 100 + 0.5) / 100, t = os.time(), j = game.JobId, w = tostring(why or "?") }
	for attempt = 1, 2 do
		local ok = pcall(function() PENDING:SetAsync(tostring(userId), rec, TTL) end)
		if ok then return true end
		task.wait(0.5 * attempt)
	end
	warn(string.format("⚠️ [PtsSafe] copie de secours impossible pour %d (%s)", userId, tostring(why)))
	return false
end

function PtsSafe.peek(userId)
	local ok, v = pcall(function() return PENDING:GetAsync(tostring(userId)) end)
	if not ok then return nil, true end
	if type(v) == "table" and valid(v.p) and type(v.t) == "number" then return v, false end
	return nil, false
end

function PtsSafe.clear(userId)
	pcall(function() PENDING:RemoveAsync(tostring(userId)) end)
end

-- Au chargement : la copie de secours est-elle PLUS RÉCENTE que la sauvegarde lue ?
-- Renvoie la valeur à utiliser, ou nil (garder la sauvegarde normale).
function PtsSafe.newerThan(userId, savedAt, current)
	local v = PtsSafe.peek(userId)
	if not v or v.t <= (tonumber(savedAt) or 0) then return nil end
	warn(string.format("🚑 [PtsSafe] %d : copie de secours plus récente (%s, %d pts) que la sauvegarde (%d pts) → utilisée",
		userId, tostring(v.w), v.p, tonumber(current) or -1))
	PtsSafe.log(userId, "recovered_pending", { from = current, to = v.p, why = v.w, pendingAt = v.t, savedAt = savedAt })
	return v.p
end

-- Joueur SANS fiche PlayerData_v2 : avant de le traiter comme nouveau (0 point),
-- on cherche une trace fiable de ses points. Renvoie (points|nil, échecDeLecture)
function PtsSafe.recoverMissing(userId)
	local pend = PtsSafe.peek(userId)   -- MemoryStore indisponible → on continue sans (jamais bloquant)
	if pend then
		PtsSafe.log(userId, "recovered_missing_pending", { to = pend.p, why = pend.w })
		return pend.p, false
	end
	if PtsSafe.USE_V1_FALLBACK then
		local ok, v1 = pcall(function() return OLD_V1:GetAsync("p_" .. userId) end)
		if not ok then return nil, true end
		if type(v1) == "table" and valid(v1.points) and v1.points > 0 then
			PtsSafe.log(userId, "recovered_missing_v1", { to = v1.points })
			return v1.points, false
		end
	end
	local okT, top = pcall(function() return TOP:GetAsync(tostring(userId)) end)
	if not okT then return nil, true end
	if valid(top) and top > 0 then
		PtsSafe.log(userId, "recovered_missing_top", { to = top })
		return top, false
	end
	return nil, false
end

-- Réécrit la valeur dans la fiche principale DÈS QUE POSSIBLE, mais UNIQUEMENT si
-- personne n'a sauvegardé ce joueur depuis (sinon on écraserait du plus récent).
function PtsSafe.repairLater(userId, points, at)
	if not valid(points) then return end
	task.spawn(function()
		for attempt = 1, 8 do
			task.wait(math.min(5 * attempt, 30))
			local done = false
			local ok = pcall(function()
				MAIN:UpdateAsync("p_" .. userId, function(old)
					if type(old) ~= "table" then return nil end
					if (tonumber(old.lastSavedAt) or 0) >= at then done = true ; return nil end   -- plus récent déjà là
					old.points = points
					old.lastSavedAt = at
					done = true
					return old
				end)
			end)
			if ok and done then return end
		end
	end)
end

-- 🔎 Tout ce qu'on sait des points d'un joueur, source par source
_G.PointsForensics = function(userId)
	userId = tonumber(userId)
	if not userId then print("usage : _G.PointsForensics(userId)") return end
	task.spawn(function()
		local function line(k, v) print(string.format("   %-26s %s", k, v)) end
		print("🔎 POINTS — diagnostic de " .. userId .. " (" .. os.date("!%Y-%m-%d %H:%M UTC") .. ")")
		local ok, d = pcall(function() return MAIN:GetAsync("p_" .. userId) end)
		line("PlayerData_v2", ok and (type(d) == "table" and string.format("%s pts | sauvé %s | %s rebirths",
			tostring(d.points), d.lastSavedAt and os.date("!%Y-%m-%d %H:%M", d.lastSavedAt) or "?", tostring(d.rebirthCount)) or "AUCUNE FICHE") or "erreur de lecture")
		local okV, v1 = pcall(function() return OLD_V1:GetAsync("p_" .. userId) end)
		line("PlayerData_v1 (ancien)", okV and (type(v1) == "table" and tostring(v1.points) .. " pts" or "aucune") or "erreur")
		local okL, leg = pcall(function() return DSS:GetDataStore("TempsDeJeu_v11"):GetAsync("temps_" .. userId) end)
		line("TempsDeJeu_v11 (très ancien)", okL and tostring(leg) or "erreur")
		local okT, top = pcall(function() return TOP:GetAsync(tostring(userId)) end)
		line("TopPoints_v1", okT and tostring(top) or "erreur")
		local okG, lb = pcall(function() return DSS:GetOrderedDataStore("GlobalLeaderboard_Points_v3"):GetAsync(tostring(userId)) end)
		line("Classement points", okG and tostring(lb) or "erreur")
		local pend = PtsSafe.peek(userId)
		line("Copie de secours", pend and string.format("%s pts | %s | %s", tostring(pend.p), os.date("!%Y-%m-%d %H:%M", pend.t), tostring(pend.w)) or "aucune")
		local okS, lock = pcall(function() return DSS:GetDataStore("SessionLocks_v1"):GetAsync("lock_" .. userId) end)
		line("SessionLock", okS and (type(lock) == "table" and string.format("%s pts | %s", tostring(lock.points),
			lock.timestamp and os.date("!%Y-%m-%d %H:%M", lock.timestamp) or "?") or "aucun") or "erreur")
		print("   📋 Incidents (pertes bloquées par LossGuard, récupérations, resets admin) :")
		local n = 0
		for _, prefix in ipairs({ "incident_" .. userId .. "_", "ev_" .. userId .. "_" }) do
			local okP, pages = pcall(function() return INCIDENTS:ListKeysAsync(prefix, 50) end)
			if okP and pages then
				local okC, page = pcall(function() return pages:GetCurrentPage() end)
				for _, k in ipairs(okC and page or {}) do
					local okI, inc = pcall(function() return INCIDENTS:GetAsync(k.KeyName) end)
					if okI and type(inc) == "table" then
						n += 1
						print(string.format("      • %s | %s | %s", os.date("!%Y-%m-%d %H:%M", inc.timestamp or 0),
							tostring(inc.kind or inc.source), game:GetService("HttpService"):JSONEncode(inc)))
					end
					task.wait(0.1)
				end
			end
		end
		if n == 0 then print("      (aucun)") end
		local p = Players:GetPlayerByUserId(userId)
		if p and _G.tempsJoueurs and type(_G.tempsJoueurs[userId]) == "table" then
			local t = _G.tempsJoueurs[userId]
			line("EN JEU (mémoire)", string.format("%.0f pts", (t.base or 0) + (t.future or 0)))
		end
	end)
end

print("🛡️ [PtsSafe] filet anti-perte de points chargé")
return PtsSafe
