--════════════════════════════════════════════════════════════════════════════
-- ⚡ MULTIPLIER REGISTRY — qui possède quels multiplicateurs   [MultiReg v2]
--    📍 Script (serveur) dans ServerScriptService. Créé par l'installeur.
--
--  POURQUOI : Roblox ne donne AUCUNE liste des propriétaires d'un gamepass.
--  Ce script tient donc son propre registre, et l'admin panel ne fait que LIRE
--  des chiffres déjà calculés (ouverture instantanée).
--
--  CE QUI EST ENREGISTRÉ (👑 VIP · ⚡ x2 · ⚡ x5 · ⚡ x10) :
--   • 🛒 achat en jeu ............ au moment de l'achat (PromptGamePassPurchaseFinished)
--   • 🌐 achat hors jeu (site) .... détecté au join suivant du joueur
--   • 🎁 cadeau / 🛠️ admin ........ au moment de l'octroi (PermBoosts.grant)
--   • 📦 déjà possédé avant ....... au join, ou par le RATTRAPAGE des anciens joueurs
--   • ❌ retiré ................... pass qui n'est plus possédé (vérifié 2 fois)
--
--  FIABILITÉ
--   • 1 fiche par joueur, écrite par UpdateAsync : un joueur n'est JAMAIS compté
--     deux fois, même s'il est sur 2 serveurs en même temps.
--   • Les TOTAUX sont recalculés depuis l'index complet (pas d'additions qui
--     pourraient dériver), toutes les 30 min par UN seul serveur, ou tout de
--     suite avec le bouton 🔄 du panel.
--
--  COÛT (aucun lag) : 1 lecture/écriture DataStore par joueur et par session,
--  jamais au même moment (file d'attente espacée). Le rattrapage n'utilise que
--  le budget DataStore LIBRE (les sauvegardes des joueurs passent toujours avant).
--  v2 : l'index est réparti sur 32 clés et chaque serveur y écrit au plus 1 fois
--  par minute (groupé) → jamais de « clé trop sollicitée » même avec 500 serveurs.
--  Toutes les lectures / écritures gardent une RÉSERVE de budget pour les sauvegardes.
--  🧪 STUDIO : lecture seule.
--════════════════════════════════════════════════════════════════════════════

local Players     = game:GetService("Players")
local RS          = game:GetService("ReplicatedStorage")
local DSS         = game:GetService("DataStoreService")
local MPS         = game:GetService("MarketplaceService")
local RunService  = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local ADMIN = {
	[3203521470] = true, [11017023724] = true, [8456613930] = true,
	[8142402169] = true, [10420404767] = true,
}

local READ_ONLY = RunService:IsStudio()
local JOB = (game.JobId ~= "" and game.JobId) or "studio"

local PASSES = {
	{ key = "vip", bit = 1, id = 1891589121, mult = nil },
	{ key = "x2",  bit = 2, id = 1891007119, mult = 2 },
	{ key = "x5",  bit = 4, id = 1893682680, mult = 5 },
	{ key = "x10", bit = 8, id = 1891475116, mult = 10 },
}
local BY_KEY, BY_ID, BY_MULT = {}, {}, {}
for _, p in ipairs(PASSES) do BY_KEY[p.key] = p ; BY_ID[p.id] = p ; if p.mult then BY_MULT[p.mult] = p end end

local REG         = DSS:GetDataStore("MultiplierRegistry_v1")
local ENGAGE      = DSS:GetDataStore("EngageUsers_v1")   -- LU seulement (liste des joueurs connus, script STATS)
local SHARDS      = 32        -- ⚠️ ne jamais changer après la mise en ligne
local RECENT_MAX  = 200
local RESERVE     = 40        -- requêtes DataStore toujours laissées aux sauvegardes des joueurs
local RECOUNT_EVERY = 1800
local CHECK_DELAY = 20        -- s après le join avant de vérifier (le jeu charge d'abord)
local CHECK_SPACING = 0.6     -- s entre 2 vérifications (tous joueurs confondus)
local CONFIDENT = { buy = true, site = true, gift = true, admin = true, sub = true, gone = true }

local function now() return os.time() end

local function budget()
	local ok, b = pcall(function()
		return math.min(DSS:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.UpdateAsync),
			DSS:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.GetAsync))
	end)
	return ok and b or 0
end
-- attend que le budget dépasse la réserve (max `maxWait` s). Renvoie false si toujours trop bas.
local function waitBudget(extra, maxWait)
	local t0 = os.clock()
	while budget() < RESERVE + (extra or 0) do
		if os.clock() - t0 > (maxWait or 30) then return false end
		task.wait(1)
	end
	return true
end

local function ownsPass(uid, id)
	for attempt = 1, 2 do
		local ok, r = pcall(function() return MPS:UserOwnsGamePassAsync(uid, id) end)
		if ok then return r == true end
		task.wait(attempt)
	end
	return nil   -- nil = « je ne sais pas » (jamais pris pour un « non »)
end

--════════════════════════════════════════════════════════════
-- 📇 INDEX (pages de 1000 joueurs) : source de vérité des listes ET des totaux
--════════════════════════════════════════════════════════════
local function entryOf(uid, rec)
	local src = {}
	for k, e in pairs(rec.p or {}) do
		if e.gp or e.pb or e.vg then src[k] = e.s end
	end
	return { m = rec.m or 0, t = rec.fs, tl = rec.tl, n = rec.n, d = rec.d, s = src }
end

-- Écritures GROUPÉES : chaque serveur garde en mémoire ce qui a changé et l'écrit
-- au plus une fois par minute, une clé par groupe (32 groupes).
local pendingIx, pendingRecent = {}, {}
local function writeIndex(uid, rec)
	if READ_ONLY then return end
	local k = uid % SHARDS
	pendingIx[k] = pendingIx[k] or {}
	pendingIx[k][tostring(uid)] = entryOf(uid, rec)
end
local function pushRecent(ev)
	if READ_ONLY then return end
	table.insert(pendingRecent, ev)
	while #pendingRecent > RECENT_MAX do table.remove(pendingRecent, 1) end
end
local function flushIndex(final)
	for k, entries in pairs(pendingIx) do
		if not waitBudget(10, final and 2 or 20) then return end
		pendingIx[k] = nil
		local ok = pcall(function()
			REG:UpdateAsync("ixs_" .. k, function(old)
				old = type(old) == "table" and old or { e = {} }
				old.e = type(old.e) == "table" and old.e or {}
				for key, entry in pairs(entries) do
					local prev = old.e[key]
					if not (type(prev) == "table" and (tonumber(prev.tl) or 0) > (tonumber(entry.tl) or 0)) then
						old.e[key] = entry
					end
				end
				return old
			end)
		end)
		if not ok then   -- on remet en attente (sans écraser plus récent)
			pendingIx[k] = pendingIx[k] or {}
			for key, entry in pairs(entries) do
				if not pendingIx[k][key] then pendingIx[k][key] = entry end
			end
		end
		if not final then task.wait(0.5) end
	end
	if #pendingRecent > 0 and waitBudget(10, final and 2 or 20) then
		local batch = pendingRecent
		pendingRecent = {}
		local ok = pcall(function()
			REG:UpdateAsync("recent", function(old)
				old = type(old) == "table" and old or { l = {} }
				old.l = type(old.l) == "table" and old.l or {}
				for _, ev in ipairs(batch) do table.insert(old.l, 1, ev) end
				while #old.l > RECENT_MAX do table.remove(old.l) end
				return old
			end)
		end)
		if not ok then for _, ev in ipairs(batch) do table.insert(pendingRecent, ev) end end
	end
end
task.spawn(function()
	task.wait(math.random(0, 30))      -- les serveurs ne flushent pas tous à la même seconde
	while true do
		task.wait(60 + math.random(0, 15))
		pcall(flushIndex, false)
	end
end)
game:BindToClose(function()
	if not READ_ONLY then pcall(flushIndex, true) end
end)

--════════════════════════════════════════════════════════════
-- ✍️ ENREGISTRER UNE OBSERVATION
--   obs = { [passKey] = { gp = bool?, pb = bool?, vg = bool? }, src = "buy"|"site"|…, name, dname }
--   Champ absent = « pas vérifié » → la valeur en base est gardée.
--════════════════════════════════════════════════════════════
local function commit(uid, obs)
	if READ_ONLY or type(uid) ~= "number" then return end
	local changed, oldMask, newMask, gained, rec, recheck = false, 0, 0, {}, nil, {}
	local ok = pcall(function()
		REG:UpdateAsync("u_" .. uid, function(old)
			changed, gained, recheck = false, {}, {}
			local fresh = type(old) ~= "table"
			local r = fresh and { m = 0, p = {}, fs = now() } or old
			r.p = type(r.p) == "table" and r.p or {}
			oldMask = tonumber(r.m) or 0
			local mask = 0
			for _, P in ipairs(PASSES) do
				local o = obs[P.key]
				local e = r.p[P.key]
				local had = bit32.band(oldMask, P.bit) ~= 0
				if type(o) == "table" then
					e = e or {}
					for _, f in ipairs({ "gp", "pb", "vg", "sb" }) do
						local v = o[f]
						-- ❌ un gamepass qui disparaît doit être CONFIRMÉ par une 2e vérification
						if f == "gp" and v == false and e.gp == true and not obs.confirmed then
							recheck[P.key] = true
							v = nil
						end
						if v ~= nil and (e[f] == true) ~= (v == true) then e[f] = v ; changed = true end
					end
					r.p[P.key] = e
				end
				local has = e ~= nil and (e.gp == true or e.pb == true or e.vg == true or e.sb == true)
				if has then mask = bit32.bor(mask, P.bit) end
				if has and not had then
					local s = obs.src or "site"
					if s == "site" or s == "before" then
						-- d'où vient-il ? gamepass = acheté ; PermBoosts = offert ; liste VIP = accordé
						if e.gp ~= true and e.pb == true then s = (s == "before" or fresh) and "before" or "gift"
						elseif e.gp ~= true and e.vg == true then s = (s == "before" or fresh) and "before" or "admin"
						elseif fresh then s = "before" end   -- 1re fois qu'on voit ce joueur
					end
					e.t, e.s, e.gone = now(), s, nil
					table.insert(gained, { k = P.key, s = s })
				elseif had and not has and e then
					e.gone = now()
				end
			end
			if obs.name and r.n ~= obs.name then r.n = obs.name ; changed = changed or fresh end
			if obs.dname and r.d ~= obs.dname then r.d = obs.dname end
			if mask ~= oldMask then changed = true end
			if fresh and mask == 0 then return nil end      -- rien à enregistrer pour ce joueur
			if not changed then return nil end              -- rien n'a changé : AUCUNE écriture
			r.m = mask
			r.tl = now()
			newMask = mask
			rec = r
			return r
		end)
	end)
	if ok and next(recheck) then
		task.delay(15, function()
			local o2 = { confirmed = true, src = "gone" }
			for k in pairs(recheck) do o2[k] = { gp = ownsPass(uid, BY_KEY[k].id) } end
			commit(uid, o2)
		end)
	end
	if not ok or not rec then return end
	task.spawn(writeIndex, uid, rec)
	for _, g in ipairs(gained) do
		if CONFIDENT[g.s] then
			task.spawn(pushRecent, { u = uid, n = rec.n, d = rec.d, k = g.k, s = g.s, t = now(), by = obs.by })
		end
	end
	if oldMask ~= newMask and bit32.band(oldMask, bit32.bnot(newMask)) ~= 0 then
		for _, P in ipairs(PASSES) do
			if bit32.band(oldMask, P.bit) ~= 0 and bit32.band(newMask, P.bit) == 0 then
				task.spawn(pushRecent, { u = uid, n = rec.n, d = rec.d, k = P.key, s = "gone", t = now() })
			end
		end
	end
end

--════════════════════════════════════════════════════════════
-- 🔎 VÉRIFICATION COMPLÈTE D'UN JOUEUR (en ligne ou non)
--════════════════════════════════════════════════════════════
local function observeFull(uid, src, name, dname)
	local obs = { src = src, name = name, dname = dname }
	for _, P in ipairs(PASSES) do
		local gp = ownsPass(uid, P.id)
		obs[P.key] = { gp = gp }      -- gp = nil si l'appel a échoué → valeur en base gardée
		task.wait(0.15)
	end
	-- 🎁 boosts permanents offerts (PermBoosts) — nil = lecture ratée → on ne touche pas
	if _G.PermBoosts and _G.PermBoosts.peek then
		local ok, list = pcall(_G.PermBoosts.peek, uid)
		if ok and type(list) == "table" then
			local set = {}
			for _, m in ipairs(list) do set[tonumber(m) or -1] = true end
			for mult, P in pairs(BY_MULT) do obs[P.key].pb = set[mult] == true end
		end
	end
	-- 👑 VIP accordé par un admin / offert (liste du VIP Manager)
	if _G.IsVIP then
		local ok, v = pcall(_G.IsVIP, uid)
		if ok and type(v) == "boolean" then obs.vip.vg = v end
	end
	return obs
end

--════════════════════════════════════════════════════════════
-- 👥 JOUEURS EN LIGNE : file espacée (jamais tout le monde en même temps)
--════════════════════════════════════════════════════════════
local queue, queued, running = {}, {}, false
local function runQueue()
	if running then return end
	running = true
	while #queue > 0 do
		local uid = table.remove(queue, 1)
		queued[uid] = nil
		local p = Players:GetPlayerByUserId(uid)
		if p then
			while budget() < RESERVE do task.wait(2) end
			local obs = observeFull(uid, "site", p.Name, p.DisplayName)
			commit(uid, obs)
		end
		task.wait(CHECK_SPACING)
	end
	running = false
end
local function enqueue(uid)
	if READ_ONLY or queued[uid] then return end
	queued[uid] = true
	table.insert(queue, uid)
	task.spawn(runQueue)
end

Players.PlayerAdded:Connect(function(p)
	task.delay(CHECK_DELAY, function()
		if p.Parent then enqueue(p.UserId) end
	end)
end)
Players.PlayerRemoving:Connect(function(p) queued[p.UserId] = nil end)

-- 🛒 achat en jeu : enregistré tout de suite, avec la vraie date
MPS.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
	local P = BY_ID[passId]
	if not purchased or not P or not player then return end
	task.spawn(commit, player.UserId, { [P.key] = { gp = true }, src = "buy", name = player.Name, dname = player.DisplayName })
end)

-- 🎁🛠️ boosts permanents offerts / donnés par un admin : on écoute PermBoosts
--    (sans le modifier : on enveloppe ses fonctions, un échec ici ne gêne jamais l'octroi)
task.spawn(function()
	local t0 = os.clock()
	while not (_G.PermBoosts and _G.PermBoosts.grant) and os.clock() - t0 < 120 do task.wait(1) end
	local PB = _G.PermBoosts
	if not PB or PB.__multiRegWrapped then return end
	PB.__multiRegWrapped = true
	local origGrant, origRevoke = PB.grant, PB.revoke
	PB.grant = function(userId, mult, source, txId, ...)
		local r = table.pack(origGrant(userId, mult, source, txId, ...))
		pcall(function()
			local P = BY_MULT[tonumber(mult) or -1]
			local info = r[3]
			if r[1] == true and P and not (type(info) == "table" and info.duplicate) then
				local s = tostring(source or ""):lower()
				local src = s:find("gift") and "gift" or (s:find("admin") and "admin" or (s:find("sub") and "sub" or "gift"))
				local pl = Players:GetPlayerByUserId(tonumber(userId) or 0)
				task.spawn(commit, tonumber(userId), { [P.key] = { pb = true }, src = src,
					name = pl and pl.Name, dname = pl and pl.DisplayName })
			end
		end)
		return table.unpack(r, 1, r.n)
	end
	if origRevoke then
		PB.revoke = function(userId, mult, why, ...)
			local r = table.pack(origRevoke(userId, mult, why, ...))
			pcall(function()
				local P = BY_MULT[tonumber(mult) or -1]
				if r[1] == true and P then
					task.spawn(commit, tonumber(userId), { [P.key] = { pb = false }, src = "admin" })
				end
			end)
			return table.unpack(r, 1, r.n)
		end
	end
end)

--════════════════════════════════════════════════════════════
-- 🧮 TOTAUX : recalculés depuis l'index complet (1 seul serveur à la fois)
--════════════════════════════════════════════════════════════
local pageCache = { at = -1e9, list = nil }

local function readAllEntries(force)
	if not force and pageCache.list and os.clock() - pageCache.at < 120 then return pageCache.list end
	local byUid = {}
	local function merge(page)
		if type(page) == "table" and type(page.e) == "table" then
			for k, e in pairs(page.e) do
				local prev = byUid[k]
				if type(e) == "table" and (not prev or (tonumber(e.tl) or 0) >= (tonumber(prev.tl) or 0)) then
					e.u = tonumber(k)
					byUid[k] = e
				end
			end
		end
	end
	local function get(key)
		if not waitBudget(5, 15) then return false end
		for attempt = 1, 3 do
			local ok, v = pcall(function() return REG:GetAsync(key) end)
			if ok then return true, v end
			task.wait(attempt)
		end
		return false
	end
	for k = 0, SHARDS - 1 do
		local ok, page = get("ixs_" .. k)
		if not ok then return pageCache.list end   -- lecture incomplète : on garde l'ancien résultat
		merge(page)
		task.wait(0.15)   -- étalé : aucun pic
	end
	-- anciennes pages v1 (si la v1 a tourné en ligne)
	local okM, meta = get("ix_meta")
	local cur = okM and type(meta) == "table" and tonumber(meta.cur) or 0
	for i = 1, cur do
		local ok, page = get("ix_" .. i)
		if ok then merge(page) end
		task.wait(0.15)
	end
	local list = {}
	for _, e in pairs(byUid) do table.insert(list, e) end
	table.sort(list, function(a, b) return (tonumber(a.tl) or 0) > (tonumber(b.tl) or 0) end)
	pageCache.list, pageCache.at = list, os.clock()
	return list
end

local function computeSnapshot(list)
	local snap = { p = {}, c = {}, s = {}, total = 0, at = now() }
	for _, P in ipairs(PASSES) do snap.p[P.key] = 0 ; snap.s[P.key] = {} end
	for _, e in ipairs(list) do
		local m = tonumber(e.m) or 0
		if m > 0 then
			snap.total += 1
			snap.c[tostring(m)] = (snap.c[tostring(m)] or 0) + 1
			for _, P in ipairs(PASSES) do
				if bit32.band(m, P.bit) ~= 0 then
					snap.p[P.key] += 1
					local s = (type(e.s) == "table" and e.s[P.key]) or "?"
					snap.s[P.key][s] = (snap.s[P.key][s] or 0) + 1
				end
			end
		end
	end
	return snap
end

local function recount(force)
	local list = readAllEntries(true)
	if not list then return nil end
	local snap = computeSnapshot(list)
	if not READ_ONLY then
		pcall(function() REG:SetAsync("snap", snap) end)
	end
	return snap
end

local function takeLease(name, secs)
	if READ_ONLY then return false end
	local got = false
	pcall(function()
		REG:UpdateAsync(name, function(old)
			old = type(old) == "table" and old or {}
			if old.owner and old.owner ~= JOB and (tonumber(old.exp) or 0) > now() then got = false ; return nil end
			old.owner, old.exp = JOB, now() + secs
			got = true
			return old
		end)
	end)
	return got
end

task.spawn(function()
	task.wait(120)
	while true do
		if takeLease("lease_rc", RECOUNT_EVERY + 300) then pcall(recount) end
		task.wait(RECOUNT_EVERY)
	end
end)

--════════════════════════════════════════════════════════════
-- 📥 RATTRAPAGE : les anciens joueurs (même hors ligne), un seul serveur à la fois
--════════════════════════════════════════════════════════════
local function backfillOne(key)
	local uid = tonumber(key)
	if not uid or uid <= 0 then return end
	if Players:GetPlayerByUserId(uid) then return end         -- en ligne : déjà vérifié au join
	local okR, rec = pcall(function() return REG:GetAsync("u_" .. uid) end)
	if not okR or type(rec) == "table" then return end        -- déjà dans le registre
	local obs = observeFull(uid, "before")
	commit(uid, obs)
end

local function runBackfill()
	if READ_ONLY then return end
	local okS, st = pcall(function() return REG:GetAsync("bf") end)
	if okS and type(st) == "table" and st.done then return end
	if not takeLease("lease_bf", 300) then return end
	local cursor = okS and type(st) == "table" and st.cursor or nil
	local seen = okS and type(st) == "table" and tonumber(st.n) or 0
	while true do
		local okP, pages = pcall(function() return ENGAGE:ListKeysAsync(nil, 50, cursor) end)
		if not okP or not pages then return end
		local okC, page = pcall(function() return pages:GetCurrentPage() end)
		if not okC then return end
		for _, k in ipairs(page) do
			while budget() < RESERVE + 30 do task.wait(3) end   -- seulement avec beaucoup de budget libre
			pcall(backfillOne, k.KeyName)
			seen += 1
			task.wait(4)
		end
		if pages.IsFinished then
			pcall(function() REG:SetAsync("bf", { done = true, n = seen, at = now() }) end)
			pcall(recount)
			print("⚡ [MultiReg] Rattrapage terminé (" .. seen .. " joueurs vérifiés)")
			return
		end
		local okA = pcall(function() pages:AdvanceToNextPageAsync() end)
		if not okA then return end
		local nc = pages.Cursor
		if type(nc) ~= "string" or nc == "" or nc == cursor then return end
		cursor = nc
		pcall(function() REG:SetAsync("bf", { cursor = cursor, n = seen, at = now() }) end)
		if not takeLease("lease_bf", 300) then return end
	end
end
task.spawn(function()
	task.wait(150)
	while true do
		pcall(runBackfill)
		task.wait(900)
	end
end)

--════════════════════════════════════════════════════════════
-- 🖥️ ADMIN PANEL (lecture seulement, admins uniquement)
--════════════════════════════════════════════════════════════
local fn = RS:FindFirstChild("AdminMultiplierRegistry")
if not fn then
	fn = Instance.new("RemoteFunction")
	fn.Name = "AdminMultiplierRegistry"
	fn.Parent = RS
end

local SOURCES = { buy = true, site = true, gift = true, admin = true, sub = true, before = true }
local lastCall = {}
local function rl(uid, tag, sec)
	local k = uid .. tag
	local t = os.clock()
	if lastCall[k] and t - lastCall[k] < sec then return false end
	lastCall[k] = t
	return true
end
Players.PlayerRemoving:Connect(function(p)
	for k in pairs(lastCall) do
		if string.sub(k, 1, #tostring(p.UserId)) == tostring(p.UserId) then lastCall[k] = nil end
	end
end)

local snapCache = { at = -1e9, v = nil }
local recentCache = { at = -1e9, v = nil }
local bfCache = { at = -1e9, v = nil }

fn.OnServerInvoke = function(player, action, a)
	if not player or not ADMIN[player.UserId] then return { ok = false, msg = "non admin" } end
	if type(action) ~= "string" then return { ok = false, msg = "action invalide" } end

	if action == "summary" then
		if not rl(player.UserId, "s", 1) then return { ok = false, msg = "trop rapide" } end
		if (not snapCache.v or os.clock() - snapCache.at > 30) and budget() >= RESERVE then
			local okS, s = pcall(function() return REG:GetAsync("snap") end)
			if okS then snapCache.v, snapCache.at = s, os.clock() end
		end
		if (not recentCache.v or os.clock() - recentCache.at > 20) and budget() >= RESERVE then
			local okR, r = pcall(function() return REG:GetAsync("recent") end)
			if okR then recentCache.v, recentCache.at = r, os.clock() end
		end
		if not bfCache.v or os.clock() - bfCache.at > 60 then
			if budget() >= RESERVE then
				local okB, bf = pcall(function() return REG:GetAsync("bf") end)
				if okB then bfCache.v, bfCache.at = bf, os.clock() end
			end
		end
		return { ok = true, snap = snapCache.v, recent = recentCache.v and recentCache.v.l or {},
			bf = bfCache.v, studio = READ_ONLY }

	elseif action == "recount" then
		if not rl(player.UserId, "r", 60) then return { ok = false, msg = "1 recomptage par minute maximum" } end
		local snap = recount(true)
		if not snap then return { ok = false, msg = "lecture de l'index impossible, réessaie" } end
		snapCache.v, snapCache.at = snap, os.clock()
		return { ok = true, snap = snap }

	elseif action == "list" then
		if not rl(player.UserId, "l", 0.5) then return { ok = false, msg = "trop rapide" } end
		a = type(a) == "table" and a or {}
		local need = math.clamp(math.floor(tonumber(a.mask) or 0), 0, 15)
		local exact = a.exact == true
		local src = SOURCES[a.src] and a.src or nil
		local q = type(a.q) == "string" and string.lower(string.sub(a.q, 1, 40)) or ""
		local offset = math.clamp(math.floor(tonumber(a.offset) or 0), 0, 1000000)
		local list = readAllEntries(a.fresh == true)
		if not list then return { ok = false, msg = "lecture de l'index impossible, réessaie" } end
		local out, matched = {}, 0
		for _, e in ipairs(list) do
			local m = tonumber(e.m) or 0
			local okMask = m > 0 and (bit32.band(m, need) == need) and (not exact or m == need)
			if okMask and src then
				okMask = false
				for _, P in ipairs(PASSES) do
					if bit32.band(need == 0 and m or need, P.bit) ~= 0 and type(e.s) == "table" and e.s[P.key] == src then
						okMask = true
					end
				end
			end
			if okMask and q ~= "" then
				okMask = (tostring(e.u) == q) or (type(e.n) == "string" and string.find(string.lower(e.n), q, 1, true) ~= nil)
					or (type(e.d) == "string" and string.find(string.lower(e.d), q, 1, true) ~= nil)
			end
			if okMask then
				matched += 1
				if matched > offset and #out < 40 then
					table.insert(out, { u = e.u, n = e.n, d = e.d, m = m, s = e.s, t = e.t, tl = e.tl })
				end
			end
		end
		return { ok = true, rows = out, matched = matched, offset = offset, at = pageCache.at and (os.clock() - pageCache.at) }

	elseif action == "player" then
		if not rl(player.UserId, "p", 0.5) then return { ok = false, msg = "trop rapide" } end
		local uid = tonumber(a)
		if not uid or uid <= 0 or uid ~= math.floor(uid) then return { ok = false, msg = "ID invalide" } end
		local okU, rec = pcall(function() return REG:GetAsync("u_" .. uid) end)
		if not okU then return { ok = false, msg = "lecture impossible" } end
		return { ok = true, rec = rec }
	end
	return { ok = false, msg = "action inconnue" }
end

_G.MultiplierRegistry = {
	-- pour les autres scripts serveur (ex. futur abonnement) : enregistre un changement
	Note = function(userId, passKey, field, value, src)
		if not BY_KEY[passKey] or (field ~= "gp" and field ~= "pb" and field ~= "vg" and field ~= "sb") then return end
		task.spawn(commit, tonumber(userId), { [passKey] = { [field] = value }, src = src })
	end,
}

print("⚡ [MultiReg] Registre des multiplicateurs chargé" .. (READ_ONLY and " (Studio : lecture seule)" or ""))
