--════════════════════════════════════════════════════════════════════════════
-- 🎬 BAN REPLAY — preuve vidéo des dernières secondes avant un ban   [BanReplay v1]
--    📍 Script (serveur) dans ServerScriptService (créé par l'installeur)
--
--  QUAND ÇA ENREGISTRE (et SEULEMENT là) :
--   • l'anti-cheat voit un joueur arriver à 2 warnings du seuil de sanction
--     → on enregistre en continu ses 120 dernières secondes
--   • ou un admin clique « 🔴 Enregistrer » sur un joueur dans le panel
--  Tous les autres joueurs : RIEN n'est enregistré, zéro coût.
--
--  QUAND C'EST SAUVEGARDÉ : au ban (ou à la privation d'UGC) de l'anti-cheat,
--  ou avec le bouton « 💾 Sauver » du panel. 2 écritures DataStore, c'est tout.
--
--  CE QUI EST ENREGISTRÉ (10 images / s, vu par le SERVEUR = impossible à truquer) :
--   position, orientation, vitesse, état (saut, chute, nage…), PV, outil en main,
--   animations jouées (pour rejouer la pose), joueurs proches (2 / s),
--   détections et warnings de l'anti-cheat avec l'heure exacte.
--   + la caméra envoyée par SON client (peut être coupée par un tricheur :
--     dans ce cas le replay l'indique, c'est un indice en soi).
--
--  COÛT : ~1 lecture de position par joueur ENREGISTRÉ et par 0,1 s. Mémoire ~200 Ko
--  par joueur enregistré. Aucun effet sur les autres joueurs ni sur lui.
--════════════════════════════════════════════════════════════════════════════

local Players    = game:GetService("Players")
local RS         = game:GetService("ReplicatedStorage")
local DSS        = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local ADMIN = {
	[3203521470] = true, [11017023724] = true, [8456613930] = true,
	[8142402169] = true, [10420404767] = true,
}

local CFG = {
	WINDOW      = 120,   -- secondes gardées
	HZ          = 10,    -- images par seconde
	NEAR_EVERY  = 5,     -- joueurs proches : 1 image sur 5 (2 / s)
	NEAR_MAX    = 6,
	NEAR_RADIUS = 160,
	START_BEFORE = 2,    -- commence à (seuil - 2) warnings
	MAX_RECORDING = 8,   -- joueurs enregistrés en même temps max (sécurité)
	MANUAL_TTL  = 600,   -- un enregistrement lancé par un admin s'arrête seul après 10 min
}

local STORE = DSS:GetDataStore("BanReplays_v1")
local INDEX_KEY = "index"
local INDEX_MAX = 150
local KEEP_DAYS = 90

local function ensure(class, name)
	local r = RS:FindFirstChild(name)
	if not r then r = Instance.new(class) ; r.Name = name ; r.Parent = RS end
	return r
end
local camEvent = ensure("UnreliableRemoteEvent", "ReplayCamStream")
local adminFn  = ensure("RemoteFunction", "AdminBanReplay")

local rec = {}   -- [userId] = { player, frames = {}, events = {}, started, why, manualUntil, strings = {}, camLast }

local function r2(x) return math.floor(x * 100 + 0.5) / 100 end
local function r3(x) return math.floor(x * 1000 + 0.5) / 1000 end

local function intern(r, s)
	if s == nil then return 0 end
	local i = r.stringIdx[s]
	if i then return i end
	table.insert(r.strings, s)
	r.stringIdx[s] = #r.strings
	return #r.strings
end

local function countRecording()
	local n = 0
	for _ in pairs(rec) do n += 1 end
	return n
end

local function start(player, why, manual)
	if not player or not player.Parent then return false end
	local uid = player.UserId
	local r = rec[uid]
	if r then
		if manual then r.manualUntil = os.time() + CFG.MANUAL_TTL end
		return true
	end
	if countRecording() >= CFG.MAX_RECORDING then return false end
	rec[uid] = {
		player = player, frames = {}, events = {}, started = os.clock(), startedAt = os.time(),
		why = why, manualUntil = manual and (os.time() + CFG.MANUAL_TTL) or nil,
		strings = {}, stringIdx = {}, n = 0, cam = nil, camAt = 0, camSeen = false,
	}
	pcall(function() player:SetAttribute("ReplayRec", true) end)   -- le client envoie sa caméra
	print(string.format("🎬 [BanReplay] enregistrement démarré pour %s (%s)", player.Name, tostring(why)))
	return true
end

local function stop(uid)
	local r = rec[uid]
	if not r then return end
	rec[uid] = nil
	if r.player and r.player.Parent then pcall(function() r.player:SetAttribute("ReplayRec", nil) end) end
end

local function event(uid, kind, text)
	local r = rec[uid]
	if not r then return end
	table.insert(r.events, { t = r3(os.clock() - r.started), k = kind, x = tostring(text or ""):sub(1, 160) })
	while #r.events > 200 do table.remove(r.events, 1) end
end

-- 📷 caméra envoyée par le client enregistré (10 / s max, valeurs vérifiées)
camEvent.OnServerEvent:Connect(function(player, cf, fov)
	local r = rec[player.UserId]
	if not r or typeof(cf) ~= "CFrame" then return end
	local now = os.clock()
	if now - r.camAt < 0.07 then return end
	local p = cf.Position
	if p.X ~= p.X or math.abs(p.X) > 1e6 or math.abs(p.Y) > 1e6 or math.abs(p.Z) > 1e6 then return end
	r.camAt = now
	r.camSeen = true
	local rx, ry, rz = cf:ToOrientation()
	r.cam = { r2(p.X), r2(p.Y), r2(p.Z), r3(rx), r3(ry), r3(rz), math.clamp(math.floor(tonumber(fov) or 70), 1, 120) }
end)

-- 🎞️ une image
local function sample(uid, r)
	local pl = r.player
	local char = pl and pl.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	-- clés courtes nommées (jamais de « trous » : le DataStore les refuse)
	local f = { t = r3(os.clock() - r.started) }
	if hrp and hum then
		local p = hrp.Position
		local rx, ry, rz = hrp.CFrame:ToOrientation()
		local v = hrp.AssemblyLinearVelocity
		local tool = char:FindFirstChildOfClass("Tool")
		f.p = { r2(p.X), r2(p.Y), r2(p.Z), r3(rx), r3(ry), r3(rz) }
		f.v = { math.floor(v.X * 10 + 0.5) / 10, math.floor(v.Y * 10 + 0.5) / 10, math.floor(v.Z * 10 + 0.5) / 10 }
		f.s = hum:GetState().Value
		f.h = math.floor(hum.Health)
		f.o = intern(r, tool and tool.Name or nil)
		-- animations (les 4 plus visibles) : rejouées sur le clone pour retrouver la pose
		local animator = hum:FindFirstChildOfClass("Animator")
		if animator then
			local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
			if ok and tracks then
				local list = {}
				for _, tr in ipairs(tracks) do
					local a = tr.Animation
					if a and tr.WeightCurrent > 0.05 then
						table.insert(list, { intern(r, a.AnimationId), r2(tr.TimePosition), r2(tr.Speed), r2(tr.WeightCurrent) })
					end
				end
				table.sort(list, function(x, y) return x[4] > y[4] end)
				while #list > 4 do table.remove(list) end
				if #list > 0 then f.a = list end
			end
		end
	end
	if r.cam and os.clock() - r.camAt < 0.5 then f.c = r.cam end
	r.n += 1
	if r.n % CFG.NEAR_EVERY == 0 and hrp then
		local near = {}
		for _, o in ipairs(Players:GetPlayers()) do
			if o ~= pl then
				local oh = o.Character and o.Character:FindFirstChild("HumanoidRootPart")
				if oh then
					local d = (oh.Position - hrp.Position).Magnitude
					if d <= CFG.NEAR_RADIUS then
						table.insert(near, { d, o.UserId, intern(r, o.Name), r2(oh.Position.X), r2(oh.Position.Y), r2(oh.Position.Z) })
					end
				end
			end
		end
		table.sort(near, function(a, b) return a[1] < b[1] end)
		for i = #near, CFG.NEAR_MAX + 1, -1 do table.remove(near, i) end
		for _, e in ipairs(near) do table.remove(e, 1) end
		if #near > 0 then f.n = near end
	end
	table.insert(r.frames, f)
	-- fenêtre glissante : on retire ce qui a plus de WINDOW secondes (par paquets, sans pic)
	local limit = f.t - CFG.WINDOW
	local drop = 0
	while r.frames[drop + 1] and r.frames[drop + 1].t < limit do drop += 1 end
	if drop >= 50 then
		local keep = table.move(r.frames, drop + 1, #r.frames, 1, {})
		r.frames = keep
	end
end

task.spawn(function()
	local step = 1 / CFG.HZ
	while true do
		task.wait(step)
		local now = os.time()
		for uid, r in pairs(rec) do
			if not r.player.Parent then
				-- parti : on garde la fenêtre 60 s (un ban juste après le départ peut encore la sauver)
				r.goneAt = r.goneAt or now
				if now - r.goneAt > 60 then rec[uid] = nil end
			elseif r.manualUntil and now > r.manualUntil and not r.byAnticheat then
				stop(uid)
			else
				pcall(sample, uid, r)
			end
		end
	end
end)

--════════════════════════════════════════════════════════════
-- 💾 SAUVEGARDE (au ban, ou depuis le panel)
--════════════════════════════════════════════════════════════
local saving = {}
local function save(uid, reason, by)
	local r = rec[uid]
	if not r or saving[uid] then return false end
	saving[uid] = true
	local limit = (#r.frames > 0 and r.frames[#r.frames].t or 0) - CFG.WINDOW
	local frames = {}
	for _, f in ipairs(r.frames) do if f.t >= limit then table.insert(frames, f) end end
	local pl = r.player
	local data = {
		v = 1, uid = uid, name = pl and pl.Name, dname = pl and pl.DisplayName,
		at = os.time(), reason = tostring(reason or "?"):sub(1, 200), by = by,
		hz = CFG.HZ, why = r.why, camSeen = r.camSeen,
		strings = table.clone(r.strings), frames = frames, events = table.clone(r.events),
		place = game.PlaceId, job = game.JobId,
	}
	local key = string.format("r_%d_%d", uid, data.at)
	task.spawn(function()
		local ok = false
		for attempt = 1, 4 do
			ok = pcall(function() STORE:SetAsync(key, data) end)
			if ok then break end
			task.wait(2 * attempt)
		end
		if ok then
			pcall(function()
				STORE:UpdateAsync(INDEX_KEY, function(old)
					old = type(old) == "table" and old or { l = {} }
					old.l = type(old.l) == "table" and old.l or {}
					table.insert(old.l, 1, { k = key, u = uid, n = data.name, d = data.dname, at = data.at,
						reason = data.reason, by = by, frames = #frames })
					local cutoff = os.time() - KEEP_DAYS * 86400
					for i = #old.l, 1, -1 do
						if i > INDEX_MAX or (tonumber(old.l[i].at) or 0) < cutoff then table.remove(old.l, i) end
					end
					return old
				end)
			end)
			print(string.format("🎬 [BanReplay] replay sauvegardé : %s (%d images, %s)", tostring(data.name), #frames, data.reason))
		else
			warn("⚠️ [BanReplay] sauvegarde impossible pour " .. tostring(data.name))
		end
		saving[uid] = nil
	end)
	return true
end

--════════════════════════════════════════════════════════════
-- 🔌 API pour l'anti-cheat
--════════════════════════════════════════════════════════════
_G.BanReplay = {
	-- appelée à chaque détection : démarre si le joueur est à (seuil - 2) warnings ou plus
	OnDetection = function(player, warnings, threshold, kind, text)
		if not player then return end
		warnings, threshold = tonumber(warnings) or 0, tonumber(threshold) or 3
		if not rec[player.UserId] and warnings >= math.max(0, threshold - CFG.START_BEFORE) then
			if start(player, "anticheat") then rec[player.UserId].byAnticheat = true end
		end
		event(player.UserId, kind or "detection", text)
	end,
	OnWarning = function(player, count, threshold, text)
		if not player then return end
		event(player.UserId, "warning", string.format("warning %s/%s %s", tostring(count), tostring(threshold), tostring(text or "")))
	end,
	-- au ban / à la sanction : sauvegarde si un enregistrement existe
	SaveForBan = function(player, reason)
		if not player then return false end
		event(player.UserId, "ban", reason)
		return save(player.UserId, reason, "anticheat")
	end,
	IsRecording = function(uid) return rec[tonumber(uid) or 0] ~= nil end,
}

--════════════════════════════════════════════════════════════
-- 🖥️ ADMIN PANEL
--════════════════════════════════════════════════════════════
local lastCall = {}
local function rl(uid, tag, sec)
	local k = uid .. tag
	local t = os.clock()
	if lastCall[k] and t - lastCall[k] < sec then return false end
	lastCall[k] = t
	return true
end
local rigCount = {}

adminFn.OnServerInvoke = function(player, action, a)
	if not player or not ADMIN[player.UserId] then return { ok = false, msg = "non admin" } end
	if action == "list" then
		if not rl(player.UserId, "l", 1) then return { ok = false, msg = "trop rapide" } end
		local ok, idx = pcall(function() return STORE:GetAsync(INDEX_KEY) end)
		if not ok then return { ok = false, msg = "lecture impossible, réessaie" } end
		local live = {}
		for uid, r in pairs(rec) do
			table.insert(live, { u = uid, n = r.player and r.player.Name, secs = math.floor(os.clock() - r.started),
				why = r.why, manual = r.manualUntil ~= nil, cam = r.camSeen })
		end
		local online = {}
		for _, p in ipairs(Players:GetPlayers()) do table.insert(online, { u = p.UserId, n = p.Name, d = p.DisplayName }) end
		return { ok = true, list = type(idx) == "table" and idx.l or {}, live = live, online = online }
	elseif action == "get" then
		if not rl(player.UserId, "g", 2) then return { ok = false, msg = "trop rapide" } end
		if type(a) ~= "string" or not a:match("^r_%d+_%d+$") then return { ok = false, msg = "clé invalide" } end
		local ok, data = pcall(function() return STORE:GetAsync(a) end)
		if not ok or type(data) ~= "table" then return { ok = false, msg = "replay introuvable" } end
		return { ok = true, data = data }
	elseif action == "start" then
		local target = Players:GetPlayerByUserId(tonumber(a) or 0)
		if not target then return { ok = false, msg = "joueur pas sur ce serveur" } end
		if not start(target, "admin:" .. player.Name, true) then return { ok = false, msg = "trop d'enregistrements en cours" } end
		event(target.UserId, "admin", "enregistrement lancé par " .. player.Name)
		return { ok = true }
	elseif action == "save" then
		local uid = tonumber(a) or 0
		if not rec[uid] then return { ok = false, msg = "aucun enregistrement en cours pour ce joueur" } end
		event(uid, "admin", "sauvegardé par " .. player.Name)
		return { ok = save(uid, "manuel (" .. player.Name .. ")", player.Name) }
	elseif action == "stop" then
		stop(tonumber(a) or 0)
		return { ok = true }
	elseif action == "rig" then
		-- clone de l'avatar pour le lecteur : placé dans TON PlayerGui = visible par toi seul
		if not rl(player.UserId, "rig", 3) then return { ok = false, msg = "trop rapide" } end
		local uid = tonumber(a)
		if not uid then return { ok = false } end
		local okM, model = pcall(function() return Players:CreateHumanoidModelFromUserId(uid) end)
		if not okM or not model then return { ok = false, msg = "avatar indisponible" } end
		rigCount[player.UserId] = (rigCount[player.UserId] or 0) + 1
		model.Name = "ReplayRig_" .. rigCount[player.UserId]
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BaseScript") then d:Destroy() end
		end
		model.Parent = player:WaitForChild("PlayerGui")
		task.delay(30, function() if model.Parent and model.Parent:IsA("PlayerGui") then model:Destroy() end end)
		return { ok = true, name = model.Name }
	end
	return { ok = false, msg = "action inconnue" }
end

Players.PlayerRemoving:Connect(function(p)
	for k in pairs(lastCall) do
		if string.sub(k, 1, #tostring(p.UserId)) == tostring(p.UserId) then lastCall[k] = nil end
	end
	rigCount[p.UserId] = nil
end)

print("🎬 [BanReplay] prêt (n'enregistre que les joueurs proches d'une sanction)")
