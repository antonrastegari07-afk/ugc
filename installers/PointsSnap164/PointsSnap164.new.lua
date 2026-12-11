--[[
	PointsSnap164  (Script)  — [PointsSnap164]
	Emplacement : ServerScriptService > PointsSnap164

	📸 « Photo » des points d'un joueur : 1 par JOUR (UTC) où il se connecte, gardée 1 MOIS jour pour jour.
	But : si un joueur dit « j'ai perdu mes points », l'admin voit dans sa fiche combien il en avait chaque jour.

	LÉGER (60 000 joueurs / jour) :
	  • seulement les joueurs à ≥ 200 000 points (en dessous, pas besoin de preuve)
	  • 1 seule requête au moment de la connexion (≈ 25 s après le chargement de ses points), rien ensuite
	  • rien du tout si la photo du jour existe déjà ET que les points n'ont pas bougé depuis la dernière
	    photo de moins de 7 jours (elle sert déjà de preuve) → la plupart des connexions n'écrivent RIEN
	  • aucune boucle : un délai unique par joueur + un nettoyage par jour (un seul serveur à la fois)
	  • 0 impact FPS (tout est côté serveur, aucune UI joueur)

	SUPPRESSION FIABLE (1 mois jour pour jour, ex. photo du 5 mars → supprimée le 5 avril) :
	  • chaque photo garde sa date d'expiration ; à chaque nouvelle photo, les expirées sont retirées
	  • un index trié (OrderedDataStore) garde la PLUS PROCHE expiration de chaque joueur ; une fois par jour,
	    un seul serveur (bail) retire les photos expirées des joueurs qui ne sont pas revenus, et efface
	    complètement la fiche quand il n'en reste plus.
	  • l'admin ne voit jamais une photo expirée (filtrée à la lecture aussi).

	Le serveur décide tout ; le client n'envoie rien. Aucun point n'est modifié (lecture seule des points).
	API : _G.PointsSnap.Profile(userId) → liste des photos (la plus récente d'abord), pour la fiche admin.
]]
local Players          = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local RunService       = game:GetService("RunService")

local CFG = {
	MinPoints   = 200000,  -- en dessous : pas de photo
	DelayAfterLoad = 25,   -- s après le chargement des points (laisse le jeu se stabiliser)
	SkipIfSameWithinDays = 7, -- points identiques à une photo de moins de 7 jours → pas de nouvelle écriture
	MaxEntries  = 32,      -- garde-fou (≈ 1 mois)
	MaxPages    = 300,     -- nettoyage : au plus 30 000 joueurs par jour et par passage (largement assez)
	CleanPage   = 100,     -- joueurs traités par page de nettoyage
	CleanGap    = 1.2,     -- s entre deux joueurs nettoyés (très doux pour le budget DataStore)
	LeaseSec    = 600,     -- bail du nettoyeur (renouvelé à chaque page)
}

local okStores, Store, Index, Meta = pcall(function()
	return DataStoreService:GetDataStore("PointsSnap_v1"),
		DataStoreService:GetOrderedDataStore("PointsSnapExpiry_v1"),
		DataStoreService:GetDataStore("PointsSnapMeta_v1")
end)
if not okStores then
	warn("[PointsSnap164] DataStores indisponibles (Studio sans accès API ?) : photos désactivées")
	return
end

-- ═════════════ dates (UTC) ═════════════
local function dayOf(t) return math.floor(t / 86400) end
-- expiration = même jour le mois suivant (31 janv → 3 mars, comme le calendrier), à minuit UTC
local function expiryDay(t)
	local d = os.date("!*t", t)
	local e = os.time({ year = d.year, month = d.month + 1, day = d.day, hour = 12 })
	-- os.time lit l'heure LOCALE du serveur : on corrige du décalage pour rester en UTC
	local off = os.time(os.date("*t", e)) - os.time(os.date("!*t", e))
	return dayOf(e + off)
end

-- valeur stockée : { v = 1, s = { { d = jour, x = jourExpiration, p = points affichés, b = points bruts, r = rebirths }, ... } }
local function clean(rec, today)
	if type(rec) ~= "table" or type(rec.s) ~= "table" then return { v = 1, s = {} } end
	local keep = {}
	for _, e in ipairs(rec.s) do
		if type(e) == "table" and type(e.d) == "number" and type(e.x) == "number" and e.x > today then
			table.insert(keep, e)
		end
	end
	table.sort(keep, function(a, b) return a.d < b.d end)
	while #keep > CFG.MaxEntries do table.remove(keep, 1) end
	rec.s = keep
	return rec
end
local function nextExpiry(rec)
	local m = nil
	for _, e in ipairs(rec.s) do if not m or e.x < m then m = e.x end end
	return m
end

-- ═════════════ prise de la photo (1 fois par connexion, si besoin) ═════════════
local function readPoints(player)
	local ls = player:FindFirstChild("leaderstats")
	local pts = ls and ls:FindFirstChild("Points")
	local reb = ls and ls:FindFirstChild("Rebirths")
	local shown = pts and tonumber(pts.Value)
	local raw = nil
	local T = _G.tempsJoueurs and _G.tempsJoueurs[player.UserId]
	if type(T) == "table" and type(T.base) == "number" and type(T.future) == "number" then raw = T.base + T.future end
	return shown, raw, reb and tonumber(reb.Value) or 0
end

local function snap(player)
	if not player.Parent or not player:GetAttribute("LoadedAt") then return end
	local shown, raw, reb = readPoints(player)
	if not shown or shown ~= shown or shown < CFG.MinPoints then return end
	local uid, now = player.UserId, os.time()
	local today = dayOf(now)
	local newNext, wrote = nil, false
	local ok, err = pcall(function()
		Store:UpdateAsync("u_" .. uid, function(old)
			local rec = clean(old, today)
			local last = rec.s[#rec.s]
			-- déjà une photo aujourd'hui, ou mêmes points qu'une photo récente → on n'écrit rien
			if last and (last.d == today
				or (last.p == math.floor(shown) and today - last.d < CFG.SkipIfSameWithinDays)) then
				if old and type(old.s) == "table" and #old.s == #rec.s then
					newNext, wrote = nil, false
					return nil   -- annule l'écriture
				end
			else
				table.insert(rec.s, { d = today, x = expiryDay(now), p = math.floor(shown),
					b = raw and math.floor(raw) or nil, r = reb })
			end
			newNext, wrote = nextExpiry(rec), true
			return rec
		end)
	end)
	if not ok then warn("[PointsSnap164] photo " .. uid .. " : " .. tostring(err)) return end
	if wrote and newNext then
		pcall(function() Index:SetAsync(tostring(uid), newNext) end)
	end
end

local function onPlayer(player)
	-- attend le chargement des points (attribut posé par time.lua), sans boucle
	local function go()
		task.delay(CFG.DelayAfterLoad, function() pcall(snap, player) end)
	end
	if player:GetAttribute("LoadedAt") then go() return end
	local conn
	conn = player:GetAttributeChangedSignal("LoadedAt"):Connect(function()
		if conn then conn:Disconnect(); conn = nil end
		go()
	end)
	player.AncestryChanged:Connect(function()
		if not player.Parent and conn then conn:Disconnect(); conn = nil end
	end)
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(onPlayer, p) end

-- ═════════════ nettoyage quotidien (un seul serveur, bail) ═════════════
local function budgetOk()
	local ok, b = pcall(function()
		return DataStoreService:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.SetIncrementAsync)
	end)
	return not ok or b > 20   -- on laisse toujours de la marge au reste du jeu (sauvegardes)
end

local function takeLease(today)
	local got = false
	pcall(function()
		Meta:UpdateAsync("cleaner", function(m)
			m = type(m) == "table" and m or {}
			if m.done == today then return nil end                          -- déjà fait aujourd'hui
			if m.job and m.job ~= game.JobId and (m.untilT or 0) > os.time() then return nil end -- un autre s'en occupe
			got = true
			return { job = game.JobId, untilT = os.time() + CFG.LeaseSec, done = m.done }
		end)
	end)
	return got
end

local function cleanUser(uidStr, today)
	local newNext, empty = nil, false
	local ok = pcall(function()
		Store:UpdateAsync("u_" .. uidStr, function(old)
			if old == nil then empty = true return nil end
			local rec = clean(old, today)
			if #rec.s == 0 then empty = true return nil end
			newNext = nextExpiry(rec)
			return rec
		end)
	end)
	if not ok then return false end
	if empty then
		pcall(function() Store:RemoveAsync("u_" .. uidStr) end)
		pcall(function() Index:RemoveAsync(uidStr) end)
	elseif newNext then
		pcall(function() Index:SetAsync(uidStr, newNext) end)
	end
	return true
end

local function runCleaner()
	local today = dayOf(os.time())
	if not takeLease(today) then return end
	local finished = false
	for _ = 1, CFG.MaxPages do   -- borné : s'arrête quand il ne reste plus rien d'expiré
		local okP, pages = pcall(function() return Index:GetSortedAsync(true, CFG.CleanPage, nil, today) end)
		if not okP or not pages then break end
		local list = pages:GetCurrentPage()
		if #list == 0 then finished = true break end
		for _, it in ipairs(list) do
			for _ = 1, 24 do if budgetOk() then break end task.wait(5) end   -- budget bas : on patiente (max 2 min)
			cleanUser(it.key, today)
			task.wait(CFG.CleanGap)
		end
		-- renouvelle le bail (sinon un autre serveur reprendra plus tard)
		local still = false
		pcall(function()
			Meta:UpdateAsync("cleaner", function(m)
				m = type(m) == "table" and m or {}
				if m.job ~= game.JobId then return nil end
				still = true
				m.untilT = os.time() + CFG.LeaseSec
				return m
			end)
		end)
		if not still then break end
	end
	if finished then
		pcall(function()
			Meta:UpdateAsync("cleaner", function(m)
				m = type(m) == "table" and m or {}
				if m.job ~= game.JobId then return nil end
				return { done = today }
			end)
		end)
	end
end

-- planification : un essai par serveur, 10–40 min après son démarrage, puis toutes les 6 h.
-- Un seul serveur nettoie par jour (bail) ; les autres font juste une lecture rapide et repartent.
local function schedule(delaySec)
	task.delay(delaySec, function()
		local okR, m = pcall(function() return Meta:GetAsync("cleaner") end)
		local today = dayOf(os.time())
		if okR and not (type(m) == "table" and m.done == today) then pcall(runCleaner) end
		schedule(6 * 3600 + math.random(0, 1800))
	end)
end
if not RunService:IsStudio() then schedule(math.random(600, 2400)) end

-- ═════════════ lecture pour la fiche admin ═════════════
_G.PointsSnap = _G.PointsSnap or {}
_G.PointsSnap.Profile = function(userId)
	userId = tonumber(userId)
	if not userId then return nil end
	local ok, rec = pcall(function() return Store:GetAsync("u_" .. userId) end)
	if not ok then return { error = true } end
	rec = clean(rec, dayOf(os.time()))
	local out = { min = CFG.MinPoints, list = {} }
	for i = #rec.s, 1, -1 do
		local e = rec.s[i]
		table.insert(out.list, { t = e.d * 86400, p = e.p, b = e.b, r = e.r, x = e.x * 86400 })
	end
	return out
end
