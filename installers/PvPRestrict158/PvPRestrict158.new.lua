--[[ [PvPRestrict158] ⛔ RESTRICTION PvP TEMPORAIRE DES TRICHEURS (remplace PvPRestrict152, mêmes données)
	Basée UNIQUEMENT sur l'anti fly / tp / speed existant (« anti fly/tp server »), qui appelle
	_G.PvPRestrict.Report() pour chaque détection RETENUE pendant que le joueur est EN ARÈNE.

	🔒 Pour être sûr que ce n'est pas une erreur :
	  • seules les détections à ≥ 80 % de certitude comptent (le score de l'anti-triche enlève déjà
	    les grâces, téléports serveur, tapis, tyroliennes, ragdolls, lancers…) ;
	  • une même glissade ne compte qu'une fois (anti-cascade de l'anti-triche, 4 s) ;
	  • il en faut 3 en 10 minutes ;
	  • en mode TEST (shadow) de l'anti-triche : rien n'est appliqué.

	⚖️ Sanctions : 1re fois 15 min, 2e 1 h, 3e 24 h, 4e 24 h ; après 4 restrictions → BAN PvP.
	   [PvPRestrict158] 📉 1 palier EN MOINS par semaine (7 jours) sans nouvelle restriction
	   (ex. : 3 restrictions puis 2 semaines calmes → la prochaine compte comme la 2e). Évite les faux bans
	   définitifs. Un ban PvP déjà tombé reste jusqu'à ce qu'un admin le retire.
	   [PvPRestrict158] 📜 historique (15 dernières sanctions) gardé dans la fiche du joueur → profil admin ;
	   classements « PvP » dans l'anti-triche admin (nombre de restrictions, dernière, bans).
	   Aucun point, aucune arme, aucun achat n'est touché : seulement l'accès au PvP.

	💬 Message au joueur : TOUJOURS la même phrase (on ne dit jamais ce qui a déclenché la restriction),
	   avec le temps restant, et « si c'est une erreur, envoie-nous un DM avec des preuves (vidéo) ».

	🛠️ Admin (console serveur) : _G.PvPRestrict.Clear(userId)  → retire restriction + ban PvP
	                             _G.PvPRestrict.Info(userId)   → affiche l'état
	⚡ Coût : 1 lecture DataStore à l'arrivée du joueur, 1 écriture (+ 2-3 classements) seulement quand une
	   restriction tombe.
	   Aucune boucle permanente.
]]
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CONFIG = {
	SureConfidence   = 80,                      -- certitude minimale (%) d'une détection pour compter
	DetectionsNeeded = 3,                       -- détections sûres…
	WindowSeconds    = 600,                     -- …en 10 minutes → restriction
	Durations        = { 15 * 60, 3600, 24 * 3600, 24 * 3600 },   -- 1re, 2e, 3e, 4e restriction
	BanAfterRestrictions = 4,                   -- après 4 restrictions, la suivante = ban PvP
	DecayDays        = 7,                       -- [PvPRestrict158] -1 palier par 7 jours sans restriction
	HistoryMax       = 15,                      -- [PvPRestrict158] sanctions gardées dans l'historique
	Store            = "PvPRestrict_v1",        -- mêmes données que PvPRestrict152 (rien n'est perdu)
	-- [PvPRestrict158] classements admin (onglet ⚔️ PvP de l'anti-triche) : écrits SEULEMENT quand une sanction tombe
	BoardCount       = "PvPRestrict_count",     -- userId → nombre total de restrictions
	BoardLast        = "PvPRestrict_last",      -- userId → date de la dernière restriction
	BoardBan         = "PvPRestrict_ban",       -- userId → date du ban PvP (retiré si un admin le lève)
}

-- 💬 TOUJOURS la même phrase (seul le temps restant change)
local MSG_RESTRICTED = "Suspicious activity was detected on your account, so you are temporarily restricted from PvP.\n\n"
	.. "Time left: %s\n\nIf you believe this is a mistake, please DM us and include evidence — a short video of your gameplay is best. We review every appeal by hand."
local MSG_BANNED = "Suspicious activity was detected on your account several times, so you are banned from PvP.\n\n"
	.. "If you believe this is a mistake, please DM us and include evidence — a short video of your gameplay is best. We review every appeal by hand."

local notice = ReplicatedStorage:FindFirstChild("PvPRestrictNotice")
if not notice then
	notice = Instance.new("RemoteEvent")
	notice.Name = "PvPRestrictNotice"
	notice.Parent = ReplicatedStorage
end

local store
do
	local ok, s = pcall(function() return DataStoreService:GetDataStore(CONFIG.Store) end)
	if ok then store = s end
end
-- [PvPRestrict158] classements (OrderedDataStore) pour l'anti-triche admin
local boards = {}
for key, name in pairs({ count = CONFIG.BoardCount, last = CONFIG.BoardLast, ban = CONFIG.BoardBan }) do
	local ok, s = pcall(function() return DataStoreService:GetOrderedDataStore(name) end)
	if ok then boards[key] = s end
end
local function boardSet(key, userId, value)
	local b = boards[key]
	if not b then return end
	task.spawn(function()
		pcall(function()
			if value == nil then b:RemoveAsync(tostring(userId)) else b:SetAsync(tostring(userId), value) end
		end)
	end)
end

-- [PvPRestrict158] palier EFFECTIF : 1 palier en moins par semaine passée depuis la dernière restriction
local function effectiveLevel(d, now)
	local n = tonumber(d and d.n) or 0
	local last = tonumber(d and d.last)
	if n <= 0 or not last then return math.max(0, n) end
	local weeks = math.floor(math.max(0, now - last) / (CONFIG.DecayDays * 86400))
	return math.max(0, n - weeks)
end

-- [PvPRestrict158] historique borné (les plus anciennes sanctions partent en premier)
local function pushHist(old, entry)
	local h = {}
	if type(old) == "table" then
		for _, e in ipairs(old) do if type(e) == "table" then table.insert(h, e) end end
	end
	table.insert(h, entry)
	while #h > CONFIG.HistoryMax do table.remove(h, 1) end
	return h
end

local cache, loaded, recent, applying, lastNotice = {}, {}, {}, {}, {}

local function fmtLeft(sec)
	sec = math.max(0, math.floor(sec))
	if sec < 60 then return "less than 1 minute" end
	local h, m = math.floor(sec / 3600), math.ceil((sec % 3600) / 60)
	if m == 60 then h, m = h + 1, 0 end
	if h > 0 then return string.format("%d h %02d min", h, m) end
	return string.format("%d min", m)
end

local function state(userId)
	local d = cache[userId]
	if not d then return nil end
	if d.ban then return "ban" end
	if (d.untilT or 0) > os.time() then return "restricted", d.untilT - os.time() end
	return nil
end

local function notify(player)
	local st, left = state(player.UserId)
	if not st then return end
	local now = os.clock()
	if lastNotice[player] and now - lastNotice[player] < 1 then return end   -- anti double-clic
	lastNotice[player] = now
	local text = (st == "ban") and MSG_BANNED or string.format(MSG_RESTRICTED, fmtLeft(left))
	notice:FireClient(player, st, text)
end

local function load(player)
	local uid = player.UserId
	local data
	if store then
		for attempt = 1, 3 do
			local ok, r = pcall(function() return store:GetAsync(tostring(uid)) end)
			if ok then data = r break end
			task.wait(attempt)
		end
	end
	if not player.Parent then return end
	cache[uid] = type(data) == "table" and data or {}
	loaded[uid] = true
end

Players.PlayerAdded:Connect(load)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(load, p) end
Players.PlayerRemoving:Connect(function(p)
	local uid = p.UserId
	cache[uid], loaded[uid], recent[uid], applying[uid], lastNotice[p] = nil, nil, nil, nil, nil
end)

local function applyRestriction(player, reasons)
	local uid = player.UserId
	if applying[uid] then return end
	applying[uid] = true
	local now = os.time()
	local why = string.sub(table.concat(reasons, ", "), 1, 120)
	local function transform(old)
		old = type(old) == "table" and old or {}
		if old.ban then return old end
		-- [PvPRestrict158] 1 palier en moins par semaine calme (au lieu de « 0 après 30 jours »)
		local n = effectiveLevel(old, now) + 1
		local new = { n = n, last = now, total = (tonumber(old.total) or tonumber(old.n) or 0) + 1 }
		if n > CONFIG.BanAfterRestrictions then
			new.ban = true
			new.banAt = now
		else
			new.untilT = now + CONFIG.Durations[math.min(n, #CONFIG.Durations)]
		end
		new.hist = pushHist(old.hist, { t = now, k = new.ban and "ban" or "restricted",
			d = new.untilT and (new.untilT - now) or nil, n = n, why = why })
		return new
	end
	local result
	if store then
		local ok, r = pcall(function() return store:UpdateAsync(tostring(uid), transform) end)
		if ok then result = r end
	end
	-- DataStore indisponible → restriction appliquée pour cette session seulement
	if not result then result = transform(cache[uid]) end
	cache[uid] = result
	applying[uid] = nil
	-- [PvPRestrict158] classements admin (seulement si la sanction vient de tomber MAINTENANT)
	if result.last == now then
		boardSet("count", uid, tonumber(result.total) or tonumber(result.n) or 1)
		boardSet("last", uid, now)
		if result.ban then boardSet("ban", uid, now) end
	end
	warn(string.format("⛔ [PvPRestrict158] %s (%d) %s — détections : %s", player.Name, uid,
		result.ban and "BANNI DU PvP" or ("restreint " .. fmtLeft((result.untilT or now) - now)
			.. " (restriction n°" .. tostring(result.n) .. ")"), table.concat(reasons, ", ")))
	if not player.Parent then return end
	-- en arène → renvoyé dans l'obby (sortie normale : outils, vie, checkpoint, UI)
	if _G.PlayersInArena and _G.PlayersInArena[uid] and _G.ForceExitArena then
		task.spawn(_G.ForceExitArena, player)
	end
	lastNotice[player] = nil
	notify(player)
end

local API = {}

-- Appelé par l'anti fly/tp pour chaque détection RETENUE pendant que le joueur est en arène
function API.Report(player, vType, conf)
	if typeof(player) ~= "Instance" or not player.Parent then return end
	if (tonumber(conf) or 0) < CONFIG.SureConfidence then return end
	local uid = player.UserId
	if state(uid) then return end   -- déjà restreint
	local now = os.clock()
	local list = recent[uid] or {}
	local kept = {}
	for _, e in ipairs(list) do
		if now - e.t <= CONFIG.WindowSeconds then table.insert(kept, e) end
	end
	table.insert(kept, { t = now, r = string.format("%s %d%%", tostring(vType), math.floor(conf)) })
	recent[uid] = kept
	if #kept >= CONFIG.DetectionsNeeded then
		recent[uid] = nil
		local reasons = {}
		for _, e in ipairs(kept) do table.insert(reasons, e.r) end
		task.spawn(applyRestriction, player, reasons)
	end
end

-- true = le joueur ne peut PAS entrer en PvP (le message lui est envoyé)
-- waitSec : attendre la lecture de ses données (arrivée par téléport), sinon on ne bloque pas
function API.Blocked(player, waitSec)
	if typeof(player) ~= "Instance" then return false end
	local uid = player.UserId
	if not loaded[uid] and waitSec then
		local t0 = os.clock()
		while not loaded[uid] and player.Parent and os.clock() - t0 < waitSec do task.wait(0.2) end
	end
	if state(uid) then
		notify(player)
		return true
	end
	return false
end

function API.Clear(userId)
	userId = tonumber(userId)
	if not userId then return false end
	recent[userId] = nil
	-- [PvPRestrict158] on retire restriction + ban + paliers, mais on GARDE l'historique (avec « levée par admin »)
	local now = os.time()
	local function transform(old)
		old = type(old) == "table" and old or {}
		return { n = 0, total = tonumber(old.total) or tonumber(old.n) or 0,
			hist = pushHist(old.hist, { t = now, k = "cleared" }) }
	end
	local result
	if store then
		local ok, r = pcall(function() return store:UpdateAsync(tostring(userId), transform) end)
		if ok then result = r end
	end
	cache[userId] = result or transform(cache[userId])
	boardSet("ban", userId, nil)
	print("✅ [PvPRestrict158] restriction / ban PvP retiré pour " .. tostring(userId))
	return true
end

function API.Info(userId)
	userId = tonumber(userId)
	local d = cache[userId]
	if not d and store then
		local ok, r = pcall(function() return store:GetAsync(tostring(userId)) end)
		if ok then d = r end
	end
	d = d or {}
	print(string.format("ℹ️ [PvPRestrict158] %s : palier %d (effectif), %s", tostring(userId), effectiveLevel(d, os.time()),
		d.ban and "BANNI DU PvP" or ((d.untilT or 0) > os.time()
			and ("restreint encore " .. fmtLeft(d.untilT - os.time())) or "pas restreint")))
	return d
end

-- [PvPRestrict158] fiche pour le profil admin (lecture seule) : état, palier effectif, historique
function API.Profile(userId)
	userId = tonumber(userId)
	if not userId then return nil end
	local d = cache[userId]
	if not d and store then
		local ok, r = pcall(function() return store:GetAsync(tostring(userId)) end)
		if ok then d = r end
	end
	d = type(d) == "table" and d or {}
	local now = os.time()
	local eff = effectiveLevel(d, now)
	local out = {
		level = eff,
		stored = tonumber(d.n) or 0,
		total = tonumber(d.total) or tonumber(d.n) or 0,
		last = tonumber(d.last),
		ban = d.ban == true,
		banAt = tonumber(d.banAt),
		untilT = ((tonumber(d.untilT) or 0) > now) and tonumber(d.untilT) or nil,
		maxLevel = CONFIG.BanAfterRestrictions,
		hist = {},
	}
	-- prochaine baisse de palier
	if eff > 0 and out.last and not out.ban then
		local week = CONFIG.DecayDays * 86400
		local weeks = math.floor(math.max(0, now - out.last) / week)
		out.nextDecay = out.last + (weeks + 1) * week
	end
	if type(d.hist) == "table" then
		for _, e in ipairs(d.hist) do
			if type(e) == "table" then
				table.insert(out.hist, { t = tonumber(e.t), k = tostring(e.k or "?"), d = tonumber(e.d),
					n = tonumber(e.n), why = e.why and tostring(e.why) or nil })
			end
		end
	end
	return out
end

_G.PvPRestrict = API   -- (déjà posé par l'ancienne version 152 : même nom, aucune nouvelle variable globale)
