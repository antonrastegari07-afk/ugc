--[[ [PvPRestrict152] ⛔ RESTRICTION PvP TEMPORAIRE DES TRICHEURS
	Basée UNIQUEMENT sur l'anti fly / tp / speed existant (« anti fly/tp server »), qui appelle
	_G.PvPRestrict.Report() pour chaque détection RETENUE pendant que le joueur est EN ARÈNE.

	🔒 Pour être sûr que ce n'est pas une erreur :
	  • seules les détections à ≥ 80 % de certitude comptent (le score de l'anti-triche enlève déjà
	    les grâces, téléports serveur, tapis, tyroliennes, ragdolls, lancers…) ;
	  • une même glissade ne compte qu'une fois (anti-cascade de l'anti-triche, 4 s) ;
	  • il en faut 3 en 10 minutes ;
	  • en mode TEST (shadow) de l'anti-triche : rien n'est appliqué.

	⚖️ Sanctions : 1re fois 15 min, 2e 1 h, 3e 24 h, 4e 24 h ; après 4 restrictions → BAN PvP.
	   Le compteur repart à zéro après 30 jours sans restriction.
	   Aucun point, aucune arme, aucun achat n'est touché : seulement l'accès au PvP.

	💬 Message au joueur : TOUJOURS la même phrase (on ne dit jamais ce qui a déclenché la restriction),
	   avec le temps restant, et « contacte le support si tu penses que c'est une erreur ».

	🛠️ Admin (console serveur) : _G.PvPRestrict.Clear(userId)  → retire restriction + ban PvP
	                             _G.PvPRestrict.Info(userId)   → affiche l'état
	⚡ Coût : 1 lecture DataStore à l'arrivée du joueur, 1 écriture seulement quand une restriction tombe.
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
	ForgetAfterDays  = 30,                      -- compteur remis à zéro après 30 jours sans restriction
	Store            = "PvPRestrict_v1",
}

-- 💬 TOUJOURS la même phrase (seul le temps restant change)
local MSG_RESTRICTED = "Suspicious activity was detected on your account, so you are temporarily restricted from PvP.\n\n"
	.. "Time left: %s\n\nIf you think this is a mistake, please contact our support team."
local MSG_BANNED = "Suspicious activity was detected on your account several times, so you are banned from PvP.\n\n"
	.. "If you think this is a mistake, please contact our support team."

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
	local function transform(old)
		old = type(old) == "table" and old or {}
		local n = tonumber(old.n) or 0
		if old.last and now - old.last > CONFIG.ForgetAfterDays * 86400 then n = 0 end
		if old.ban then return old end
		n += 1
		local new = { n = n, last = now }
		if n > CONFIG.BanAfterRestrictions then
			new.ban = true
		else
			new.untilT = now + CONFIG.Durations[math.min(n, #CONFIG.Durations)]
		end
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
	warn(string.format("⛔ [PvPRestrict152] %s (%d) %s — détections : %s", player.Name, uid,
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
	cache[userId] = {}
	recent[userId] = nil
	if store then
		pcall(function() store:RemoveAsync(tostring(userId)) end)
	end
	print("✅ [PvPRestrict152] restriction / ban PvP retiré pour " .. tostring(userId))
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
	print(string.format("ℹ️ [PvPRestrict152] %s : %d restriction(s), %s", tostring(userId), tonumber(d.n) or 0,
		d.ban and "BANNI DU PvP" or ((d.untilT or 0) > os.time()
			and ("restreint encore " .. fmtLeft(d.untilT - os.time())) or "pas restreint")))
	return d
end

_G.PvPRestrict = API
