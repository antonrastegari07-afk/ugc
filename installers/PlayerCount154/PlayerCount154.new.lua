--[[ [PlayerCount154] 👥 COMPTEUR DE JOUEURS (tous les serveurs) + HISTORIQUE pour l'admin panel
	Compte : 👥 total · ⚔️ en PvP (arène) · 🧗 dans l'obby · 💤 AFK (dans l'obby, rien touché depuis 2 min).
	154 : statut AFK FIABLE (aussi utilisé par les panneaux pub du How to Play) :
	  • arrivé par un reload AFK (téléport vers ce même jeu) → AFK TOUT DE SUITE, jusqu'à une vraie action ;
	  • le client ne peut changer d'état qu'1 fois / 2 s, mais aucun message n'est plus PERDU : le dernier
	    état reçu est appliqué à la fin des 2 s (avant : un « je reviens » trop rapide était jeté et le
	    joueur restait AFK, ou l'inverse) ;
	  • mêmes données (MemoryStore / DataStore) que la 152 : l'historique continue.
	Visible SEULEMENT dans l'admin panel : 📊 STATS ▸ onglet « 👥 En ligne ».

	⚡ Coût (pensé pour ne rien coûter en performance) :
	  • chaque serveur écrit 1 petite ligne en MemoryStore par minute (rien d'autre) ;
	  • toutes les 5 min, UN SEUL serveur (le premier qui « prend le tour ») additionne les serveurs
	    et écrit 1 point d'historique dans le DataStore (1 écriture / 5 min pour tout le jeu) ;
	  • les clients envoient seulement « je deviens AFK / je reviens » (2 messages max par AFK) ;
	  • aucune boucle par frame ; lecture admin mise en cache 30 s.
	🧪 Studio : rien n'est écrit (lecture seule).
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MemoryStoreService = game:GetService("MemoryStoreService")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local Cat = require(ReplicatedStorage:WaitForChild("ProductCatalog"))   -- jours à l'heure de Montréal (comme REVENUS)

local ADMIN = {
	[3203521470] = true, [11017023724] = true, [8456613930] = true,
	[8142402169] = true, [10420404767] = true,
}
local READ_ONLY = RunService:IsStudio()
local PUBLISH_EVERY = 60          -- s : ligne de ce serveur
local SAMPLE_EVERY  = 300         -- s : point d'historique (5 min)
local LIVE_TTL      = 150         -- s : un serveur muet depuis 2,5 min n'est plus compté
local HISTORY_DAYS  = 120         -- jours gardés

local liveMap  = MemoryStoreService:GetSortedMap("PlayerCount152_live")
local turnMap  = MemoryStoreService:GetSortedMap("PlayerCount152_turn")
local history  = DataStoreService:GetDataStore("PlayerCount152_v1")
local JOB = game.JobId ~= "" and game.JobId or ("studio_" .. tostring(math.random(1, 1e6)))

-- 💤 [PlayerCount154] STATUT AFK : attribut IdleAFK du joueur (true = AFK, absent = actif)
local idleEvent = ReplicatedStorage:FindFirstChild("PresenceIdle")
if not idleEvent then
	idleEvent = Instance.new("RemoteEvent")
	idleEvent.Name = "PresenceIdle"
	idleEvent.Parent = ReplicatedStorage
end
local IDLE_GAP = 2
local lastApply, pending = {}, {}
local function applyIdle(player, idle)
	lastApply[player] = os.clock()
	player:SetAttribute("IdleAFK", idle or nil)
end
-- 1 changement / 2 s par joueur ; un message arrivé trop tôt n'est pas jeté : le DERNIER est appliqué
-- à la fin des 2 s (un seul délai en attente par joueur, même si un tricheur spamme)
idleEvent.OnServerEvent:Connect(function(player, idle)
	if type(idle) ~= "boolean" then return end
	local wait = (lastApply[player] or -math.huge) + IDLE_GAP - os.clock()
	if wait <= 0 then
		pending[player] = nil
		applyIdle(player, idle)
		return
	end
	local first = pending[player] == nil
	pending[player] = idle
	if first then
		task.delay(wait, function()
			local v = pending[player]
			pending[player] = nil
			if v ~= nil and player.Parent then applyIdle(player, v) end
		end)
	end
end)
-- 💤 AFK jusqu'à preuve du contraire : arrivé par un téléport vers CE jeu (reload AFK ; aussi un
--    changement de serveur → il repasse « actif » dès sa première vraie action, en quelques secondes)
local function onJoin(player)
	local ok, jd = pcall(function() return player:GetJoinData() end)
	if ok and type(jd) == "table" and jd.SourcePlaceId == game.PlaceId then
		player:SetAttribute("IdleAFK", true)
	end
end
Players.PlayerAdded:Connect(onJoin)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(onJoin, p) end
Players.PlayerRemoving:Connect(function(p) lastApply[p] = nil; pending[p] = nil end)

local function countHere()
	local t, p, a = 0, 0, 0
	local arena = _G.PlayersInArena or {}
	for _, pl in ipairs(Players:GetPlayers()) do
		t += 1
		if arena[pl.UserId] then
			p += 1
		elseif pl:GetAttribute("IdleAFK") == true then
			a += 1
		end
	end
	return t, p, a
end

-- toutes les lignes des serveurs vivants (pages de 200)
local function readAll()
	local T, P, A, S = 0, 0, 0, 0
	local nowT = os.time()
	local exclusiveLower = nil
	for _ = 1, 25 do
		local ok, page = pcall(function()
			return liveMap:GetRangeAsync(Enum.SortDirection.Ascending, 200, exclusiveLower)
		end)
		if not ok or type(page) ~= "table" then return nil end
		for _, item in ipairs(page) do
			local v = item.value
			if type(v) == "table" and nowT - (tonumber(v.ts) or 0) <= LIVE_TTL then
				T += tonumber(v.t) or 0 ; P += tonumber(v.p) or 0 ; A += tonumber(v.a) or 0 ; S += 1
			end
		end
		if #page < 200 then break end
		exclusiveLower = { key = page[#page].key }
	end
	return { t = T, p = P, a = A, s = S, o = math.max(0, T - P) }
end

local function publish()
	if READ_ONLY then return end
	local t, p, a = countHere()
	pcall(function()
		liveMap:SetAsync(JOB, { t = t, p = p, a = a, ts = os.time() }, LIVE_TTL)
	end)
end

-- 🗳️ toutes les 5 min : un seul serveur additionne et écrit le point d'historique
local function trySample()
	if READ_ONLY then return end
	local bucket = math.floor(os.time() / SAMPLE_EVERY)
	local won = false
	pcall(function()
		turnMap:UpdateAsync("b" .. bucket, function(old)
			won = (old == nil)                  -- (peut être rappelé : on garde la DERNIÈRE réponse)
			if not won then return nil end      -- déjà pris par un autre serveur
			return JOB
		end, SAMPLE_EVERY * 3)
	end)
	if not won then return end
	local agg = readAll()
	if not agg or agg.s == 0 then return end
	local stamp = bucket * SAMPLE_EVERY
	local lt = Cat.LocalT(stamp)
	local dk = Cat.DayKey(stamp)
	local m = lt.hour * 60 + lt.min
	pcall(function()
		history:UpdateAsync("d_" .. dk, function(old)
			old = type(old) == "table" and old or { s = {} }
			old.s = type(old.s) == "table" and old.s or {}
			for _, e in ipairs(old.s) do if e[1] == m then return nil end end   -- déjà écrit
			table.insert(old.s, { m, agg.t, agg.p, agg.a, agg.s })
			return old
		end)
	end)
	-- ménage : le jour trop ancien est retiré (une fois par jour, au 1er point de la journée)
	if m < 5 then
		pcall(function() history:RemoveAsync("d_" .. Cat.AddDays(dk, -HISTORY_DAYS)) end)
	end
end

-- ⏱️ minuteur léger (pas de boucle par frame) : 1 envoi / min, 1 tentative de point / 5 min
local function tick()
	publish()
	local now = os.time()
	if now % SAMPLE_EVERY < PUBLISH_EVERY then
		task.delay(math.random(5, 20), trySample)   -- laisse les autres serveurs publier d'abord
	end
	task.delay(PUBLISH_EVERY - (now % PUBLISH_EVERY) + math.random(0, 3), tick)
end
task.delay(math.random(2, 8), tick)

game:BindToClose(function()
	if READ_ONLY then return end
	pcall(function() liveMap:RemoveAsync(JOB) end)
end)

--════════════════════════════════════════════════════════
-- 📊 LECTURE POUR L'ADMIN PANEL
--════════════════════════════════════════════════════════
local fn = ReplicatedStorage:FindFirstChild("AdminPlayerCount_Get")
if not fn then
	fn = Instance.new("RemoteFunction")
	fn.Name = "AdminPlayerCount_Get"
	fn.Parent = ReplicatedStorage
end

local liveCache, dayCache = nil, {}
local function liveNow()
	if liveCache and os.clock() - liveCache.at < 30 then return liveCache.v end
	local v
	if READ_ONLY then
		local t, p, a = countHere()
		v = { t = t, p = p, a = a, s = 1, o = t - p }
	else
		v = readAll()
	end
	if v then liveCache = { v = v, at = os.clock() } end
	return v or (liveCache and liveCache.v)
end
local function readDay(dk, isToday)
	local c = dayCache[dk]
	if c and os.clock() - c.at < (isToday and 60 or 1800) then return c.s end
	local ok, d = pcall(function() return history:GetAsync("d_" .. dk) end)
	if not ok then return c and c.s or {} end
	local s = (type(d) == "table" and type(d.s) == "table") and d.s or {}
	dayCache[dk] = { s = s, at = os.clock() }
	return s
end

-- moyenne + pic d'une liste de points { m, t, p, a, s }
local function summarize(list)
	local n, T, P, A, peak = #list, 0, 0, 0, 0
	for _, e in ipairs(list) do
		T += tonumber(e[2]) or 0 ; P += tonumber(e[3]) or 0 ; A += tonumber(e[4]) or 0
		peak = math.max(peak, tonumber(e[2]) or 0)
	end
	if n == 0 then return { t = 0, p = 0, a = 0, o = 0, pk = 0, n = 0 } end
	return { t = T / n, p = P / n, a = A / n, o = (T - P) / n, pk = peak, n = n }
end

local busy = {}
fn.OnServerInvoke = function(player, days)
	if not ADMIN[player.UserId] then return { ok = false, err = "non admin" } end
	days = math.clamp(math.floor(tonumber(days) or 1), 1, 60)
	if busy[player] then return { ok = false, err = "déjà en cours" } end
	busy[player] = true
	local ok, res = pcall(function()
		local today = Cat.DayKey(os.time())
		local cols, all = {}, {}
		if days == 1 then
			-- aujourd'hui : 1 colonne par heure (moyenne des points de 5 min)
			local byHour = {}
			for _, e in ipairs(readDay(today, true)) do
				local h = math.floor((tonumber(e[1]) or 0) / 60)
				byHour[h] = byHour[h] or {}
				table.insert(byHour[h], e)
				table.insert(all, e)
			end
			local nowH = Cat.LocalT(os.time()).hour
			for h = 0, nowH do
				local s = summarize(byHour[h] or {})
				s.l = h .. "h"
				table.insert(cols, s)
			end
		else
			-- 7 / 30 jours : 1 colonne par jour (moyenne du jour + son pic)
			for i = days - 1, 0, -1 do
				local dk = Cat.AddDays(today, -i)
				local list = readDay(dk, i == 0)
				for _, e in ipairs(list) do table.insert(all, e) end
				local s = summarize(list)
				s.l = dk:sub(7, 8) .. "/" .. dk:sub(5, 6)
				table.insert(cols, s)
			end
		end
		return { ok = true, live = liveNow(), cols = cols, period = summarize(all), studio = READ_ONLY }
	end)
	busy[player] = nil
	if not ok then return { ok = false, err = tostring(res) } end
	return res
end
Players.PlayerRemoving:Connect(function(p) busy[p] = nil end)

print("✅ [PlayerCount154] compteur de joueurs chargé (admin panel ▸ 📊 STATS ▸ 👥 En ligne)")
