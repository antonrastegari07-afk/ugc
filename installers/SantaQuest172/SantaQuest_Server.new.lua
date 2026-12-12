--[[
	🎅 SantaQuest_Server — le cerveau des quêtes de Noël de Santa Claus   [SantaQuest172]
	📍 ServerScriptService ▸ SantaQuest   (Script)

	Copie du système de Jack (JackQuest_Server), adaptée à Noël :
	    ServerScriptService
	      └ SantaQuest
	          ├ SantaQuest_Server   (ce script)
	          ├ SANTA_CONFIG        (ModuleScript : textes, récompenses, réglages)
	          ├ SantaQuest_Client   (LocalScript, désactivé : copié chez les joueurs)
	          ├ SantaCinematics     (ModuleScript : la cinématique du sapin)
	          └ Assets              (facultatif : Folder « Gifts », Model « Reindeer »)

	🔒 RÈGLES DE SÉCURITÉ (les mêmes que Jack)
	  • Le client ne DÉCLARE jamais rien : il demande, le serveur vérifie (distance réelle, vitesse, quête active…).
	  • Lecture DataStore ratée → quêtes GELÉES (jamais de départ à vide = jamais re-farmable).
	  • Sauvegardes en UpdateAsync + fusion (les étapes finies sont une UNION, jamais retirées).
	  • Rendu de quête = RÉSERVATION ATOMIQUE dans le DataStore AVANT de verser les coins
	    → impossible de réclamer deux fois, même en changeant de serveur.
	  • Les coins de Noël passent par _G.ChristmasEvent.SantaCoins (une seule fois par étape, à vie).
	    Pas versés (pass pas encore chargé…) → gardés « dus » et re-tentés à ta prochaine connexion.
	  • Les quêtes n'existent que pendant le pass de Noël (CHRISTMAS_EVENT_CONFIG ▸ StartUTC → EndUTC).
	  • Aucune boucle permanente : la surveillance anti-téléport ne tourne que si quelqu'un a une quête en cours.
--]]

local Players            = game:GetService("Players")
local ReplicatedStorage  = game:GetService("ReplicatedStorage")
local ServerStorage      = game:GetService("ServerStorage")
local DataStoreService   = game:GetService("DataStoreService")
local RunService         = game:GetService("RunService")

local ROOT = script.Parent
local configModule = ROOT:FindFirstChild("SANTA_CONFIG")
if not configModule then
	warn("❌ [Santa] SANTA_CONFIG introuvable à côté de SantaQuest_Server")
	return
end
local Config = require(configModule)

-- ════════════════════════════════════════════════════════════════
-- 🕶️ INTERRUPTEUR MAÎTRE : éteint et sans testeur → ce script n'existe pas
-- ════════════════════════════════════════════════════════════════
if Config.Enabled ~= true and not Config.HasTesters() then return end
local HIDDEN = (Config.Enabled ~= true)
local S = Config.Settings or {}
local function log(...)
	if S.Debug then print("🎅 [Santa]", ...) end
end

-- 🗓️ [SantaQuest172] les quêtes suivent le pass de Noël (mêmes dates, même mode testeur que ChristmasEvent_Server)
local XC = nil
do
	local m = ReplicatedStorage:WaitForChild("CHRISTMAS_EVENT_CONFIG", 10)
	local ok, res = false, nil
	if m then ok, res = pcall(require, m) end
	if ok and type(res) == "table" then XC = res else warn("⚠️ [Santa] CHRISTMAS_EVENT_CONFIG illisible : quêtes fermées") end
end
local function utc(t)
	if type(t) ~= "table" then return nil end
	local ok, v = pcall(function()
		return DateTime.fromUniversalTime(t.Year, t.Month, t.Day, t.Hour or 0, t.Minute or 0, 0).UnixTimestamp
	end)
	return ok and v or nil
end
local START = XC and utc(XC.StartUTC)
local FINISH = XC and utc(XC.EndUTC)
local function eventTester(uid)
	local TM = XC and XC.TestMode or {}
	if TM.Enabled ~= true or TM.IgnoreDates ~= true then return false end
	return RunService:IsStudio() or (type(XC.IsTester) == "function" and XC.IsTester(uid))
end
local function openFor(uid)
	if HIDDEN and not Config.IsTester(uid) then return false end
	if not (XC and START and FINISH) then return false end
	if XC.Enabled == false and not (type(XC.IsTester) == "function" and XC.IsTester(uid)) then return false end
	local t = os.time()
	return (t >= START and t < FINISH) or eventTester(uid)
end
-- le pass de Noël (ChristmasEvent_Server) peut-il verser les coins ?
local function coinsApi()
	local CE = _G.ChristmasEvent
	return (type(CE) == "table" and type(CE.SantaCoins) == "function") and CE or nil
end

-- ════════════════════════════════════════════════════════════════
-- 💾 STOCKAGE
-- ════════════════════════════════════════════════════════════════
local STORE_NAME = "SantaQuest_v1"
local STORE
pcall(function() STORE = DataStoreService:GetDataStore(STORE_NAME) end)
local memoryStore = {}            -- Studio sans accès aux API
local useMemory = false

local function deep(v)
	if type(v) ~= "table" then return v end
	local o = {}
	for k, x in pairs(v) do o[k] = deep(x) end
	return o
end

local function storeGet(key)
	if useMemory then return true, deep(memoryStore[key]) end
	return pcall(function() return STORE:GetAsync(key) end)
end
local function storeUpdate(key, fn)
	if useMemory then
		local new = fn(deep(memoryStore[key]))
		if new ~= nil then memoryStore[key] = deep(new) end
		return true
	end
	return pcall(function() STORE:UpdateAsync(key, fn) end)
end

if RunService:IsStudio() and S.StudioFreshStart ~= false then
	useMemory = true
	warn("🧪 [Santa] Studio : quêtes remises à zéro à chaque Play (SANTA_CONFIG ▸ Settings ▸ StudioFreshStart)")
elseif RunService:IsStudio() and S.StudioMemoryFallback ~= false then
	local ok, err = pcall(function() return STORE:GetAsync("__probe") end)
	if not ok then
		useMemory = true
		warn("🧪 [Santa] Studio sans accès aux API (" .. tostring(err) .. ") → progression gardée en mémoire pour le test")
	end
end

-- owe = coins pas encore versés : { [stepId] = { a = montant, n = essais, ok = versé } }
local state   = {}   -- [userId] = { done = {}, active = id|nil, prog = { [stepId] = { found = {}, n = 0 } }, owe = {} }
local loaded  = {}
local dirty   = {}
local turning = {}   -- [userId] = stepId en cours de réservation

local function blank() return { done = {}, active = nil, prog = {}, owe = {} } end
local function get(uid) state[uid] = state[uid] or blank() ; return state[uid] end
local function prog(uid, stepId)
	local s = get(uid)
	s.prog[stepId] = s.prog[stepId] or { found = {} }
	s.prog[stepId].found = s.prog[stepId].found or {}
	return s.prog[stepId]
end

-- Fusion : tout ce qui est acquis ne recule JAMAIS
local function merge(uid, inc, fromStore)
	if type(inc) ~= "table" then return end
	local s = get(uid)
	if type(inc.done) == "table" then
		for id, v in pairs(inc.done) do if v then s.done[id] = true end end
	end
	if type(inc.prog) == "table" then
		for id, p in pairs(inc.prog) do
			if type(p) == "table" and type(p.found) == "table" then
				local cur = prog(uid, id)
				for k, v in pairs(p.found) do if v then cur.found[tostring(k)] = true end end
			end
			if type(p) == "table" and type(p.n) == "number" and p.n == p.n then
				local cur = prog(uid, id)
				cur.n = math.max(cur.n or 0, math.max(0, math.floor(p.n)))
			end
		end
	end
	if type(inc.owe) == "table" then
		for id, o in pairs(inc.owe) do
			if type(o) == "table" and type(o.a) == "number" then
				local cur = s.owe[id]
				if not cur then
					s.owe[id] = { a = o.a, n = tonumber(o.n) or 0, ok = o.ok == true }
				else
					cur.n = math.max(cur.n or 0, tonumber(o.n) or 0)
					cur.ok = cur.ok or o.ok == true
				end
			end
		end
	end
	if not fromStore and inc.active and not s.active and not s.done[inc.active] then s.active = inc.active end
	if s.active and s.done[s.active] then s.active = nil end
end

local function snapshot(uid)
	local s = state[uid]
	if not s then return nil end
	local done = s.done
	local c = turning[uid]
	if c and done[c] then done = table.clone(done) ; done[c] = nil end
	return { done = done, active = s.active, prog = s.prog, owe = s.owe }
end

-- 💤 [SantaQuest172] pas de boucle de sauvegarde : un retard unique est programmé quand il reste quelque chose à écrire
local save
local flushPlanned = false
local function markDirty(uid)
	dirty[uid] = true
	if flushPlanned then return end
	flushPlanned = true
	task.delay(45, function()
		flushPlanned = false
		for u in pairs(dirty) do save(u) end
	end)
end

save = function(uid, now)
	if not loaded[uid] then return end
	dirty[uid] = nil
	local function write()
		local ok, err = storeUpdate("santa_" .. uid, function(old)
			if type(old) == "table" then merge(uid, old, true) end
			return snapshot(uid)
		end)
		if not ok then
			warn("❌ [Santa] Sauvegarde ratée pour " .. uid .. " : " .. tostring(err))
			if state[uid] then markDirty(uid) end
		end
	end
	if now then write() else task.spawn(write) end
end

local function load(uid)
	if loaded[uid] then return true end
	local data, ok = nil, false
	for attempt = 1, 3 do
		local okR, res = storeGet("santa_" .. uid)
		if okR then data, ok = res, true break end
		warn(("⚠️ [Santa] Lecture %d/3 ratée pour %d"):format(attempt, uid))
		task.wait(0.7 * attempt)
	end
	if not ok then
		warn(("🛡️ [Santa] DataStore illisible pour %d — quêtes gelées, nouvel essai bientôt"):format(uid))
		return false
	end
	get(uid)
	if type(data) == "table" then merge(uid, data) end
	loaded[uid] = true
	return true
end

-- ════════════════════════════════════════════════════════════════
-- 🗺️ LA CHAÎNE
-- ════════════════════════════════════════════════════════════════
local function stepById(id)
	for i, st in ipairs(Config.Steps) do if st.Id == id then return st, i end end
	return nil
end
local function frontStep(uid)
	local s = get(uid)
	for _, st in ipairs(Config.Steps) do
		if not s.done[st.Id] then return st end
	end
	return nil
end

-- ════════════════════════════════════════════════════════════════
-- 🧍 LES SANTA DANS LE MONDE + 📍 LES CACHETTES DES RENNES
-- ════════════════════════════════════════════════════════════════
local santas = {}
local function isSanta(m)
	if not m:IsA("Model") then return false end
	local sm = S.SantaMatch or {}
	return (sm.Attribute and m:GetAttribute(sm.Attribute) ~= nil) or (sm.Name and m.Name == sm.Name)
end
for _, d in ipairs(workspace:GetDescendants()) do
	if isSanta(d) then santas[d] = true end
end
workspace.DescendantAdded:Connect(function(d)
	if isSanta(d) then santas[d] = true end
end)
local function santaRoot(m)
	return m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
end
local function nearestSanta(pos)
	local best, bestD = nil, math.huge
	for m in pairs(santas) do
		if m.Parent then
			local r = santaRoot(m)
			if r then
				local d = pos and (r.Position - pos).Magnitude or 0
				if d < bestD then best, bestD = m, d end
			end
		else
			santas[m] = nil
		end
	end
	return best, bestD
end
local function nearestSantaDistance(pos)
	local _, d = nearestSanta(pos)
	return d
end

-- Cachettes : Workspace ▸ SantaQuest_ReindeerSpots ▸ Reindeer1…Reindeer6 (Part, Model ou Attachment).
-- Lues UNE fois au démarrage, puis rangées dans ServerStorage : aucun client ne les voit à l'avance.
local SPOTS = {}
do
	local folder = workspace:FindFirstChild("SantaQuest_ReindeerSpots")
	local function cfOf(o)
		if o:IsA("BasePart") then return o.CFrame end
		if o:IsA("Model") then return o:GetPivot() end
		if o:IsA("Attachment") then return o.WorldCFrame end
		return nil
	end
	if folder then
		local list = {}
		for _, c in ipairs(folder:GetChildren()) do
			local n = tonumber(c.Name:match("(%d+)$"))
			local cf = cfOf(c)
			if n and cf then table.insert(list, { n = n, cf = cf, h = c:IsA("BasePart") and c.Size.Y or 0 }) end
		end
		table.sort(list, function(a, b) return a.n < b.n end)
		-- le renne se pose SUR la Part (son bas), tourné comme elle
		for i, it in ipairs(list) do SPOTS[i] = it.cf * CFrame.new(0, -it.h / 2, 0) end
		folder.Parent = ServerStorage
	end
	local want = 0
	for _, st in ipairs(Config.Steps) do
		if st.Type == "reindeer" then want = #(st.Reindeer or {}) end
	end
	if #SPOTS < want then
		warn(("⚠️ [Santa] %d cachette(s) de renne sur %d dans Workspace ▸ SantaQuest_ReindeerSpots — les manquantes sont posées autour de Santa")
			:format(#SPOTS, want))
		local center = Vector3.new(0, 3, 0)
		for m in pairs(santas) do
			local r = santaRoot(m)
			if r then center = r.Position - Vector3.new(0, 3, 0) break end
		end
		for i = #SPOTS + 1, want do
			local a = i * 2.4
			SPOTS[i] = CFrame.new(center + Vector3.new(math.cos(a) * 35, 0, math.sin(a) * 35))
		end
	end
end

-- ════════════════════════════════════════════════════════════════
-- 🧩 TYPES DE QUÊTES
-- ════════════════════════════════════════════════════════════════
local Types = {}

-- 🦌 les 6 rennes perdus
Types.reindeer = {
	total = function(step) return #(step.Reindeer or {}) end,
	count = function(uid, step)
		local n = 0
		for i = 1, #(step.Reindeer or {}) do
			if prog(uid, step.Id).found[tostring(i)] then n += 1 end
		end
		return n
	end,
	goal = function(self, uid, step)
		local n, t = self.count(uid, step), self.total(step)
		return n >= t and t > 0, { FOUND = n, TOTAL = t, LEFT = t - n }
	end,
	view = function(self, uid, step, out)
		local p = prog(uid, step.Id)
		out.PickupRadius = S.PickupRadius or 14
		out.Reindeer = {}
		for i, rd in ipairs(step.Reindeer or {}) do
			local got = p.found[tostring(i)] == true
			local e = { I = i, Got = got }
			if got then
				e.Name, e.Icon = rd.Name, rd.Icon
			elseif SPOTS[i] then
				local cf = SPOTS[i]
				local x, y, z = cf:ToOrientation()
				e.P = { cf.X, cf.Y, cf.Z }
				e.Y = y
				e.R = { x, z }
			end
			table.insert(out.Reindeer, e)
		end
		out.Tree = step.Tree
	end,
}

local function typeOf(step) return step and Types[step.Type] end

-- ════════════════════════════════════════════════════════════════
-- 🏃 ANTI-TÉLÉPORT : ne tourne QUE si au moins un joueur a une quête en cours (puis s'arrête tout seul)
-- ════════════════════════════════════════════════════════════════
local motion = {}   -- [uid] = { p = Vector3, t = os.clock(), warpUntil = 0 }
local function hrpOf(player)
	local c = player.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if not h or h.Health <= 0 then return nil end
	return c:FindFirstChild("HumanoidRootPart")
end
local watching = false
local function watchMotion()
	if watching then return end
	watching = true
	task.spawn(function()
		while true do
			task.wait(0.25)
			local now = os.clock()
			local any = false
			for _, pl in ipairs(Players:GetPlayers()) do
				local uid = pl.UserId
				local s = state[uid]
				if s and s.active then
					any = true
					local r = hrpOf(pl)
					if r then
						local m = motion[uid]
						if not m then
							motion[uid] = { p = r.Position, t = now, warpUntil = 0 }
						else
							local dt = math.max(now - m.t, 1e-3)
							local v = (r.Position - m.p).Magnitude / dt
							if v > (S.MaxSpeed or 140) then
								m.warpUntil = now + 3
								log(("🛡️ %s : %.0f studs/s → ramassage bloqué 3 s"):format(pl.Name, v))
							end
							m.p, m.t = r.Position, now
						end
					end
				end
			end
			if not any then break end            -- [SantaQuest172] plus personne en quête : la boucle s'arrête
		end
		watching = false
	end)
end

-- ════════════════════════════════════════════════════════════════
-- 🎁 QUÊTE « GIFTS » : la hotte de Santa sur ton dos, les cadeaux autour du Santa le plus proche
--    Tout est décidé ICI : où sont les cadeaux, combien il y en a dans la hotte, ce qui est rapporté.
-- ════════════════════════════════════════════════════════════════
local runs = {}      -- [uid] = { items = { [id] = { p = Vector3 } }, nextId, sack, lastPick, santa }
local function giftCfg(step) return (step and step.Gifts) or {} end
local function giftRun(uid)
	runs[uid] = runs[uid] or { items = {}, nextId = 0, sack = 0, lastPick = 0 }
	return runs[uid]
end
local function giftGoal(step) return math.max(1, math.floor(tonumber(giftCfg(step).Goal) or 30)) end
local function giftCap(step) return math.max(1, math.floor(tonumber(giftCfg(step).SackSize) or 10)) end
local function giftDelivered(uid, step) return math.min(giftGoal(step), prog(uid, step.Id).n or 0) end
local function giftNeed(uid, step) return math.min(giftCap(step), giftGoal(step) - giftDelivered(uid, step)) end
local function giftFull(uid, step)
	local need = giftNeed(uid, step)
	return need > 0 and giftRun(uid).sack >= need
end

-- le sol sous un point (raycast) ; nil = mauvais endroit, false = raycast indisponible
local function groundAt(x, z, jy, ignore)
	local ok, y = pcall(function()
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = ignore
		local hit = workspace:Raycast(Vector3.new(x, jy + 8, z), Vector3.new(0, -40, 0), rp)
		if not hit or hit.Material == Enum.Material.Water then return nil end
		if hit.Position.Y < jy - 15 or hit.Position.Y > jy + 6 then return nil end
		local op = OverlapParams.new()
		op.FilterType = Enum.RaycastFilterType.Exclude
		op.FilterDescendantsInstances = ignore
		for _, p in ipairs(workspace:GetPartBoundsInRadius(Vector3.new(x, hit.Position.Y + 1.6, z), 1.1, op)) do
			if p.CanCollide and p.Transparency < 1 then return nil end
		end
		return hit.Position.Y
	end)
	if ok then return y end
	return false
end

-- garde OnGround cadeaux autour du Santa le plus proche du joueur
local function giftTopUp(player, step)
	local uid = player.UserId
	local run = giftRun(uid)
	if giftNeed(uid, step) <= 0 then table.clear(run.items) return end
	local r = hrpOf(player)
	local santa = run.santa
	local curRoot = santa and santa.Parent and santaRoot(santa)
	if not curRoot then
		santa = nearestSanta(r and r.Position)
	elseif r then
		local other, dOther = nearestSanta(r.Position)
		if other ~= santa and dOther < (curRoot.Position - r.Position).Magnitude - 25 then santa = other end
	end
	if not santa then return end
	local sr = santaRoot(santa)
	if not sr then return end
	if run.santa ~= santa then
		table.clear(run.items)
		run.santa = santa
	end
	local cfg = giftCfg(step)
	local want = math.clamp(math.floor(tonumber(cfg.OnGround) or 8), 1, 20)
	local rMin = math.max(4, tonumber(cfg.RadiusMin) or 12)
	local rMax = math.max(rMin + 2, tonumber(cfg.RadiusMax) or 55)
	local n = 0
	for _ in pairs(run.items) do n += 1 end
	if n >= want then return end
	local ignore = {}
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ignore, pl.Character) end end
	for m in pairs(santas) do table.insert(ignore, m) end
	local sp = sr.Position
	local sy = sp.Y - 2.5
	for _ = n + 1, want do
		local pos
		for try = 1, 24 do
			local a = math.random() * math.pi * 2
			local d = rMin + math.random() * (rMax - rMin)
			local x, z = sp.X + math.cos(a) * d, sp.Z + math.sin(a) * d
			local gy = groundAt(x, z, sy, ignore)
			if gy == false then gy = sy end
			if gy then
				local p = Vector3.new(x, gy + 1.6, z)
				local free = true
				for _, it in pairs(run.items) do
					if (it.p - p).Magnitude < 7 then free = false break end
				end
				if free or try == 24 then pos = p break end
			end
		end
		if pos then
			run.nextId += 1
			run.items[run.nextId] = { p = pos }
		end
	end
end

local function giftView(uid, step)
	local run = giftRun(uid)
	local items = {}
	if giftNeed(uid, step) > 0 and not giftFull(uid, step) then
		for id, it in pairs(run.items) do table.insert(items, { Id = id, P = { it.p.X, it.p.Y, it.p.Z } }) end
	end
	return {
		Sack = run.sack, Need = math.max(0, giftNeed(uid, step)), Cap = giftCap(step),
		Count = giftDelivered(uid, step), Total = giftGoal(step), Full = giftFull(uid, step),
		PickupRadius = tonumber(giftCfg(step).PickupRadius) or 10, Items = items,
	}
end

Types.gifts = {
	total = function(step) return giftGoal(step) end,
	count = function(uid, step) return giftDelivered(uid, step) end,
	goal = function(self, uid, step)
		local n, t = giftDelivered(uid, step), giftGoal(step)
		local need = math.max(0, giftNeed(uid, step))
		return n >= t, { COUNT = n, TOTAL = t, FOUND = math.min(giftRun(uid).sack, need), TARGET = need, LEFT = t - n }
	end,
	prepare = function(self, player, step) giftTopUp(player, step) end,
	view = function(self, uid, step, out) out.Gifts = giftView(uid, step) end,
}

-- répliques : {TOTAL} et {TARGET} déjà remplis pour l'offre et la fin ; « Pending » garde ses tags
local function stepLines(step)
	local L = step.Lines
	if type(L) ~= "table" then return L end
	local total, target
	if step.Type == "gifts" then total, target = giftGoal(step), giftCap(step)
	elseif step.Type == "reindeer" then total, target = #(step.Reindeer or {}), #(step.Reindeer or {})
	else return L end
	local function fill(v)
		if type(v) == "string" then
			return (v:gsub("{TOTAL}", tostring(total)):gsub("{TARGET}", tostring(target)))
		end
		if type(v) == "table" then
			local o = {}
			for k, x in pairs(v) do o[k] = fill(x) end
			return o
		end
		return v
	end
	local out = {}
	for k, v in pairs(L) do out[k] = (k == "Pending") and v or fill(v) end
	return out
end

-- ── 🎒 la hotte de Santa sur le dos du joueur (tout le monde la voit) ──
local SACK_NAME = "SantaQuestSack"
local sackTpl = nil
local function findPath(path)
	local cur = game
	for i, n in ipairs(path or {}) do
		if i == 1 then
			local ok, svc = pcall(function() return game:GetService(n) end)
			cur = ok and svc or nil
		else
			cur = cur and cur:FindFirstChild(n)
		end
		if not cur then return nil end
	end
	return cur
end
local function sackSource()
	local src = findPath(S.SackPath)
	if src then return src end
	-- sinon : le sac du Santa du monde (MeshPart « SantaBag »)
	for m in pairs(santas) do
		local b = m.Parent and m:FindFirstChild("SantaBag")
		if b and b:IsA("BasePart") then return b end
	end
	return nil
end
local function buildSack()
	local model = Instance.new("Model")
	model.Name = SACK_NAME
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.2, 0.2, 0.2)
	handle.Transparency = 1
	handle.CFrame = CFrame.new()
	handle.Parent = model
	model.PrimaryPart = handle
	local src = sackSource()
	local parts = {}
	if src then
		local c = src:Clone()
		for _, d in ipairs(c:GetDescendants()) do
			if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("LuaSourceContainer") or d:IsA("ProximityPrompt")
				or d:IsA("Sound") or d:IsA("BillboardGui") or d:IsA("ClickDetector") or d:IsA("Highlight") then d:Destroy() end
		end
		if c:IsA("BasePart") then
			table.insert(parts, c)
		else
			for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then table.insert(parts, d) end end
		end
		if #parts > 0 then
			-- mise à l'échelle : la hotte fait SackHeight studs de haut, centrée sur la poignée
			local okB, bcf, bsz = pcall(function()
				if c:IsA("Model") then return c:GetBoundingBox() end
				return c.CFrame, c.Size
			end)
			if not okB then bcf, bsz = parts[1].CFrame, parts[1].Size end
			local scale = math.clamp((tonumber(S.SackHeight) or 2.6) / math.max(0.1, bsz.Y), 0.05, 5)
			local center = CFrame.new(bcf.Position)
			for _, p in ipairs(parts) do
				local rel = center:ToObjectSpace(p.CFrame)
				p.Size = p.Size * scale
				p.CFrame = rel.Rotation + rel.Position * scale
				for _, d in ipairs(p:GetDescendants()) do
					if d:IsA("SpecialMesh") then d.Scale = d.Scale * scale end
				end
				p.Parent = model
			end
		end
		if c:IsA("Model") then c:Destroy() end
	end
	if #parts == 0 then
		-- (pas de modèle trouvé) petite hotte rouge de secours
		local h = tonumber(S.SackHeight) or 2.6
		local body = Instance.new("Part")
		body.Name = "Sack"
		body.Shape = Enum.PartType.Ball
		body.Size = Vector3.new(h * 0.85, h, h * 0.75)
		body.Color = Color3.fromRGB(170, 30, 40)
		body.Material = Enum.Material.Fabric
		body.CFrame = CFrame.new()
		body.Parent = model
		local tie = Instance.new("Part")
		tie.Name = "Tie"
		tie.Shape = Enum.PartType.Cylinder
		tie.Size = Vector3.new(0.25, h * 0.32, h * 0.32)
		tie.Color = Color3.fromRGB(230, 190, 70)
		tie.Material = Enum.Material.SmoothPlastic
		tie.CFrame = CFrame.new(0, h * 0.48, 0) * CFrame.Angles(0, 0, math.rad(90))
		tie.Parent = model
	end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.Massless, d.CastShadow = false, false, false, false, true, false
			if d ~= handle then
				local wc = Instance.new("WeldConstraint")
				wc.Part0, wc.Part1 = handle, d
				wc.Parent = handle
			end
		end
	end
	return model
end

local function takeSack(player)
	local c = player.Character
	local b = c and c:FindFirstChild(SACK_NAME)
	if b then b:Destroy() end
end
local function giveSack(player)
	local ok, err = pcall(function()
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 or char:FindFirstChild(SACK_NAME) then return end
		local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
		if not torso then return end
		if not sackTpl then sackTpl = buildSack() end
		local b = sackTpl:Clone()
		local h = b.PrimaryPart
		-- 🎒 dans le dos : derrière le torse (+Z = l'arrière du perso), un peu plus haut que le milieu
		local okE, ext = pcall(function() return b:GetExtentsSize() end)
		local depth = (okE and ext) and ext.Z or 2
		local off = (typeof(S.SackOffset) == "Vector3") and S.SackOffset or Vector3.new(0, 0.35, 0)
		local rot = (typeof(S.SackRotation) == "Vector3") and S.SackRotation or Vector3.new(0, 180, 0)
		local c0 = CFrame.new(off.X, off.Y, torso.Size.Z / 2 + depth * 0.42 + off.Z)
			* CFrame.Angles(math.rad(rot.X), math.rad(rot.Y), math.rad(rot.Z))
		local target = torso.CFrame * c0
		local base = h.CFrame
		for _, d in ipairs(b:GetDescendants()) do
			if d:IsA("BasePart") then d.CFrame = target * base:ToObjectSpace(d.CFrame) end
		end
		local w = Instance.new("Weld")
		w.Name = "SackBack"
		w.Part0, w.Part1, w.C0, w.C1 = torso, h, c0, CFrame.new()
		w.Parent = h
		b.Parent = char
	end)
	if not ok then warn("⚠️ [Santa] hotte : " .. tostring(err)) end
end
local function activeGiftStep(uid)
	local s = state[uid]
	local step = s and s.active and stepById(s.active)
	return (step and step.Type == "gifts") and step or nil
end

-- ════════════════════════════════════════════════════════════════
-- 📡 REMOTES (dans ReplicatedStorage : le dialogue de Santa s'y branche, NPC_DIALOG_CONFIG ▸ Chains.Santa)
-- ════════════════════════════════════════════════════════════════
local function remote(name, class)
	local r = ReplicatedStorage:FindFirstChild(name)
	if r and not r:IsA(class) then r:Destroy() ; r = nil end
	if not r then
		r = Instance.new(class)
		r.Name = name
		r.Parent = ReplicatedStorage
	end
	return r
end
local SantaState  = remote("SantaState", "RemoteFunction")
local SantaAction = remote("SantaAction", "RemoteEvent")
local SantaToast  = remote("SantaToast", "RemoteEvent")

local buckets = {}
local function rateOk(uid, tag, perSec, burst)
	local key = uid .. "_" .. tag
	local b = buckets[key]
	local now = os.clock()
	if not b then b = { n = burst, t = now } ; buckets[key] = b end
	b.n = math.min(burst, b.n + (now - b.t) * perSec)
	b.t = now
	if b.n < 1 then return false end
	b.n -= 1
	return true
end

local function refuse(player, tag)
	log("⛔", player.Name, tag)
	if _G.AntiExploit and _G.AntiExploit.NoteBlockedClaim then
		pcall(function() _G.AntiExploit.NoteBlockedClaim(player, "Santa_" .. tostring(tag)) end)
	end
end

local function rewardView(step)
	local r = step.Reward or {}
	if type(r.Coins) == "number" and r.Coins > 0 then
		return { Kind = "gift", Label = r.Label or ("%d Christmas Coins"):format(r.Coins) }
	end
	return { Kind = "gift", Label = r.Label or "A Christmas reward" }
end

local function buildView(player)
	local uid = player.UserId
	if not openFor(uid) then return { hidden = true } end
	if not loaded[uid] then return { loading = true } end
	local s = get(uid)
	local view = { offers = {}, active = nil, finished = false, Finished = Config.Finished, SantaMatch = S.SantaMatch }
	-- 🎄 les rennes déjà rendus → le grand sapin reste illuminé chez toi
	for _, st in ipairs(Config.Steps) do
		if st.Type == "reindeer" and s.done[st.Id] then view.TreeLit = true ; view.Tree = st.Tree end
	end
	if s.active then
		local step = stepById(s.active)
		local ty = typeOf(step)
		if step and ty then
			if ty.prepare then ty:prepare(player, step) end
			local ok, tags = ty:goal(uid, step)
			local a = {
				Id = step.Id, Title = step.Title, Lines = stepLines(step), Hints = step.Hints, Replies = step.Replies,
				Goal = { Type = step.Type, Total = ty.total(step) }, Tags = tags, CanTurnin = ok,
				Reward = rewardView(step), SantaMatch = S.SantaMatch,
			}
			ty:view(uid, step, a)
			view.active = a
			watchMotion()
		else
			s.active = nil
		end
	end
	if not view.active then
		local st = frontStep(uid)
		if st and typeOf(st) then
			table.insert(view.offers, { Id = st.Id, Title = st.Title, Lines = stepLines(st), Reward = rewardView(st) })
		elseif not st then
			view.finished = true
		end
	end
	return view
end

-- 🎄 résumé de la chaîne pour l'onglet « Quests » du pass de Noël (lu par ChristmasEvent_Server)
_G.SantaQuestSummary = function(player)
	local uid = player.UserId
	if not openFor(uid) or not loaded[uid] then return nil end
	local s = get(uid)
	local front = frontStep(uid)
	local out = {}
	for _, st in ipairs(Config.Steps) do
		local r = st.Reward or {}
		local e = { Id = st.Id, Title = st.Title, Coins = tonumber(r.Coins) or 0, Points = 0 }
		if s.done[st.Id] then
			e.Done = true
		elseif s.active == st.Id then
			e.Active = true
			local ty = typeOf(st)
			if ty and ty.count and ty.total then
				local okN, n = pcall(ty.count, uid, st)
				if okN and type(n) == "number" then e.Count, e.Total = n, ty.total(st) end
			end
		elseif front and front.Id == st.Id then
			e.Available = true
		end
		table.insert(out, e)
	end
	return out
end

local lastView = {}
SantaState.OnServerInvoke = function(player)
	local uid = player.UserId
	if not openFor(uid) then return { hidden = true } end
	if not rateOk(uid, "state", 3, 8) then return lastView[uid] or { loading = true } end
	local ok, res = pcall(buildView, player)
	if not ok then
		warn("❌ [Santa] buildView :", res)
		return { loading = true }
	end
	if not res.loading then lastView[uid] = res end
	return res
end

-- ── Prendre la quête ─────────────────────────────────────────────
local function actionAccept(player, stepId)
	local uid = player.UserId
	local s = get(uid)
	if s.active then refuse(player, "accept_busy") return end
	local st = frontStep(uid)
	if not st or st.Id ~= stepId then refuse(player, "accept_locked") return end
	if not typeOf(st) then refuse(player, "accept_notype") return end
	s.active = st.Id
	markDirty(uid)
	save(uid)
	watchMotion()
	if st.Type == "gifts" then
		giveSack(player)                 -- 🎒 Santa te prête sa hotte
		giftTopUp(player, st)
	end
	SantaToast:FireClient(player, { Refresh = true, Accepted = st.Id })
	log(("📜 %s prend « %s »"):format(player.Name, st.Title or st.Id))
end

local function actionAbandon(player)
	local s = get(player.UserId)
	if not s.active then return end
	s.active = nil                      -- la progression (rennes trouvés, cadeaux rapportés) est GARDÉE
	takeSack(player)
	if runs[player.UserId] then table.clear(runs[player.UserId].items) ; runs[player.UserId].santa = nil end
	markDirty(player.UserId)
	save(player.UserId)
	SantaToast:FireClient(player, { Refresh = true })
end

-- ── 🦌 Retrouver un renne ────────────────────────────────────────
local function actionReindeer(player, index)
	local uid = player.UserId
	local s = get(uid)
	index = tonumber(index)
	if not index or index ~= math.floor(index) then return end
	local step = s.active and stepById(s.active)
	if not step or step.Type ~= "reindeer" then refuse(player, "deer_noquest") return end
	local rd = step.Reindeer and step.Reindeer[index]
	local spot = SPOTS[index]
	if not rd or not spot then refuse(player, "deer_bad") return end
	local p = prog(uid, step.Id)
	if p.found[tostring(index)] then return end
	local r = hrpOf(player)
	if not r then refuse(player, "deer_dead") return end
	local m = motion[uid]
	if m and os.clock() < m.warpUntil then
		refuse(player, "deer_warp")
		SantaToast:FireClient(player, { DeerRefused = index })
		return
	end
	local d = (r.Position - spot.Position).Magnitude
	if d > (S.PickupRadius or 14) + 3 then             -- (+3 : le renne est posé au sol, toi un peu plus haut)
		refuse(player, ("deer_far_%.0f"):format(d))
		SantaToast:FireClient(player, { DeerRefused = index })
		return
	end
	p.found[tostring(index)] = true
	markDirty(uid)
	save(uid)
	local ty = Types.reindeer
	local n, t = ty.count(uid, step), ty.total(step)
	log(("🦌 %s : renne %d (%d/%d)"):format(player.Name, index, n, t))
	SantaToast:FireClient(player, { Deer = index, Count = n, Total = t, Name = rd.Name, Icon = rd.Icon, AllFound = (n >= t) })
end

-- ── 🎁 Ramasser un cadeau (il va dans la hotte) ─────────────────
local function actionGift(player, id)
	local uid = player.UserId
	id = tonumber(id)
	if not id or id ~= math.floor(id) then return end
	local step = activeGiftStep(uid)
	if not step then refuse(player, "gift_noquest") return end
	local run = giftRun(uid)
	local it = run.items[id]
	if not it then SantaToast:FireClient(player, { GiftRefused = id, Gifts = giftView(uid, step) }) return end
	if giftFull(uid, step) or giftNeed(uid, step) <= 0 then
		SantaToast:FireClient(player, { GiftRefused = id, SackFull = true, Gifts = giftView(uid, step) })
		return
	end
	local r = hrpOf(player)
	if not r then refuse(player, "gift_dead") return end
	local now = os.clock()
	local m = motion[uid]
	if (m and now < m.warpUntil) or now - run.lastPick < 0.2 then
		refuse(player, "gift_fast")
		SantaToast:FireClient(player, { GiftRefused = id })
		return
	end
	local d = (r.Position - it.p).Magnitude
	if d > (tonumber(giftCfg(step).PickupRadius) or 10) then
		refuse(player, ("gift_far_%.0f"):format(d))
		SantaToast:FireClient(player, { GiftRefused = id })
		return
	end
	run.lastPick = now
	run.items[id] = nil
	run.sack = math.min(giftNeed(uid, step), run.sack + 1)
	if not giftFull(uid, step) then giftTopUp(player, step) end
	local v = giftView(uid, step)
	SantaToast:FireClient(player, { GiftGot = id, Gifts = v })
	log(("🎁 %s : hotte %d/%d (rapportés %d/%d)"):format(player.Name, v.Sack, v.Need, v.Count, v.Total))
end

-- ── 🎁 Vider la hotte à côté de Santa ────────────────────────────
local function actionGive(player)
	local uid = player.UserId
	local step = activeGiftStep(uid)
	if not step then refuse(player, "give_noquest") return end
	if not giftFull(uid, step) then
		refuse(player, "give_notfull")
		SantaToast:FireClient(player, { Gifts = giftView(uid, step) })
		return
	end
	local r = hrpOf(player)
	if not r or nearestSantaDistance(r.Position) > (S.TurninRadius or 30) then refuse(player, "give_far") return end
	local run = giftRun(uid)
	local amount = run.sack
	local p = prog(uid, step.Id)
	p.n = math.min(giftGoal(step), (p.n or 0) + amount)
	run.sack = 0
	markDirty(uid)
	save(uid)
	local done = p.n >= giftGoal(step)
	if done then table.clear(run.items) else giftTopUp(player, step) end
	SantaToast:FireClient(player, { GiftGive = amount, AllGifts = done, Gifts = giftView(uid, step) })
	log(("🎁 %s rapporte %d cadeaux (%d/%d)"):format(player.Name, amount, p.n, giftGoal(step)))
	if done then
		task.delay(2.4, function()
			if player.Parent and activeGiftStep(uid) == step then SantaToast:FireClient(player, { Open = true }) end
		end)
	end
end

-- 🎄 verse les coins dus (une seule fois par étape : SantaCoins le garantit aussi côté pass)
local function payOwed(player, onlyStep)
	local uid = player.UserId
	local s = state[uid]
	local CE = coinsApi()
	if not s or not CE then return nil end
	local paidNow
	for stepId, o in pairs(s.owe) do
		if not o.ok and (not onlyStep or stepId == onlyStep) and (o.n or 0) < 6 then
			o.n = (o.n or 0) + 1
			local okC, paid = pcall(CE.SantaCoins, player, stepId, o.a)
			if okC and (tonumber(paid) or 0) > 0 then
				o.ok = true
				if stepId == onlyStep then paidNow = paid end
				log(("🎄 %s : +%d coins (« %s »)"):format(player.Name, paid, stepId))
			end
			markDirty(uid)
		end
	end
	if not onlyStep then save(uid) end
	return paidNow
end

-- ── Rendre la quête (réservation atomique) ───────────────────────
local function actionTurnin(player)
	local uid = player.UserId
	local s = get(uid)
	if turning[uid] then return end
	local step = s.active and stepById(s.active)
	local ty = typeOf(step)
	if not step or not ty then refuse(player, "turnin_none") return end
	if s.done[step.Id] then s.active = nil ; refuse(player, "turnin_twice") return end
	local okGoal = ty:goal(uid, step)
	if not okGoal then refuse(player, "turnin_early") return end
	local r = hrpOf(player)
	if not r or nearestSantaDistance(r.Position) > (S.TurninRadius or 30) then refuse(player, "turnin_far") return end
	-- [SantaQuest172] le pass de Noël doit être là pour verser les coins (sinon la quête reste en cours)
	local coinsAmt = math.floor(tonumber(step.Reward and step.Reward.Coins) or 0)
	if coinsAmt > 0 and not coinsApi() then
		refuse(player, "turnin_nopass")
		SantaToast:FireClient(player, { Refresh = true })
		return
	end

	-- ⚠️ ORDRE : on écrit l'état (et les coins « dus ») AVANT de verser quoi que ce soit
	turning[uid] = step.Id
	s.done[step.Id] = true
	s.active = nil
	if coinsAmt > 0 and not s.owe[step.Id] then s.owe[step.Id] = { a = coinsAmt, n = 0, ok = false } end
	local claimed = false
	local okW, errW = storeUpdate("santa_" .. uid, function(old)
		claimed = false
		if type(old) == "table" and type(old.done) == "table" and old.done[step.Id] then
			merge(uid, old, true)
			return nil                                -- déjà réclamée ailleurs : on n'écrit rien
		end
		if type(old) == "table" then merge(uid, old, true) end
		claimed = true
		local snap = snapshot(uid)
		snap.done = s.done
		return snap
	end)
	turning[uid] = nil
	if not okW then
		warn("❌ [Santa] Réservation ratée, quête remise :", errW)
		s.done[step.Id] = nil
		s.active = step.Id
		s.owe[step.Id] = nil
		refuse(player, "turnin_store")
		SantaToast:FireClient(player, { Refresh = true })
		return
	end
	if not claimed then
		refuse(player, "turnin_elsewhere")
		SantaToast:FireClient(player, { Refresh = true })
		return
	end

	local given = {}
	if coinsAmt > 0 then
		local paid = payOwed(player, step.Id)
		save(uid)
		if paid and paid > 0 then
			table.insert(given, { Kind = "gift", Label = ("%d Christmas Coins"):format(paid) })
		else
			table.insert(given, { Kind = "gift", Label = ("%d Christmas Coins"):format(coinsAmt), Sub = "on their way to your pass!" })
		end
	end
	if #given == 0 and step.Reward and type(step.Reward.Label) == "string" then
		table.insert(given, { Kind = "gift", Label = step.Reward.Label })
	end

	if step.Type == "gifts" then
		takeSack(player)                 -- Santa reprend sa hotte
		runs[uid] = nil
	end
	local L = stepLines(step)
	SantaToast:FireClient(player, {
		StepId = step.Id, Title = step.Title,
		Lines = L and L.Turnin,
		After = L and L.After,
		Cinematic = step.Cinematic,
		Tree = step.Tree,
		Given = given,
	})
	log(("🏁 %s termine « %s »"):format(player.Name, step.Title or step.Id))
end

SantaAction.OnServerEvent:Connect(function(player, action, arg)
	local uid = player.UserId
	if not openFor(uid) or not loaded[uid] then return end
	if type(action) ~= "string" then return end
	if not rateOk(uid, "act", 4, 8) then return end
	if action == "accept" then actionAccept(player, arg)
	elseif action == "abandon" then actionAbandon(player)
	elseif action == "turnin" then actionTurnin(player)
	elseif action == "reindeer" then actionReindeer(player, arg)
	elseif action == "gift" then actionGift(player, arg)
	elseif action == "give" then actionGive(player)
	end
end)

-- ════════════════════════════════════════════════════════════════
-- 📦 CLIENT : script + modèles envoyés UNIQUEMENT aux joueurs qui ont accès aux quêtes
-- ════════════════════════════════════════════════════════════════
local CLIENT_PARTS = { "SantaQuest_Client", "SantaCinematics" }
local function giveClient(player)
	if not openFor(player.UserId) then return end
	local pg = player:WaitForChild("PlayerGui", 20)
	if not pg or pg:FindFirstChild("SantaQuestClient") then return end
	local holder = Instance.new("ScreenGui")
	holder.Name = "SantaQuestClient"
	holder.ResetOnSpawn = false
	holder.Enabled = true
	local assets = ROOT:FindFirstChild("Assets")
	if assets then
		local a = assets:Clone()
		a.Name = "Assets"
		a.Parent = holder
	end
	for _, n in ipairs(CLIENT_PARTS) do
		local c = ROOT:FindFirstChild(n)
		if c then
			local cl = c:Clone()
			if cl:IsA("LocalScript") then cl.Disabled = false end
			cl.Parent = holder
		end
	end
	holder.Parent = pg
end

-- ════════════════════════════════════════════════════════════════
-- 👋 ENTRÉES / SORTIES
-- ════════════════════════════════════════════════════════════════
local function onJoin(player)
	local uid = player.UserId
	if HIDDEN and not Config.IsTester(uid) then return end
	player.CharacterAdded:Connect(function(char)
		motion[uid] = nil
		local r = char:WaitForChild("HumanoidRootPart", 5)
		if r and player.Character == char then motion[uid] = { p = r.Position, t = os.clock(), warpUntil = 0 } end
		-- 🎒 quête de la hotte en cours : elle revient sur ton dos après un respawn
		task.wait(0.5)
		local gs = loaded[uid] and activeGiftStep(uid)
		if gs and player.Character == char and openFor(uid) then giveSack(player) end
	end)
	task.spawn(function()
		-- pas encore l'event : on attend son début (un seul retard, pas de boucle)
		if not openFor(uid) then
			if START and os.time() < START then
				task.wait(START - os.time() + 2)
			end
			if not (player.Parent and openFor(uid)) then return end
		end
		giveClient(player)
		while player.Parent and not load(uid) do task.wait(15) end
		if not player.Parent then return end
		if activeGiftStep(uid) then giveSack(player) end
		if state[uid] and state[uid].active then watchMotion() end
		payOwed(player)                                   -- coins restés « dus » (pass pas chargé la dernière fois)
		SantaToast:FireClient(player, { Refresh = true })
	end)
end
Players.PlayerAdded:Connect(onJoin)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(onJoin, p) end

Players.PlayerRemoving:Connect(function(player)
	local uid = player.UserId
	if loaded[uid] then
		save(uid, true)
		if dirty[uid] then task.wait(1) ; save(uid, true) end
	end
	state[uid], loaded[uid], dirty[uid], motion[uid], lastView[uid], runs[uid] = nil, nil, nil, nil, nil, nil
	for k in pairs(buckets) do
		if k:sub(1, #tostring(uid) + 1) == uid .. "_" then buckets[k] = nil end
	end
end)

-- 🧪 Studio seulement : refaire les quêtes SANS relancer Play.
--    Command Bar (vue « Server ») :  _G.SantaReset()        → tous les joueurs
--                                    _G.SantaReset("Anton") → un seul joueur
if RunService:IsStudio() then
	_G.SantaReset = function(name)
		for _, p in ipairs(Players:GetPlayers()) do
			if not name or p.Name == name or p.DisplayName == name then
				local uid = p.UserId
				state[uid] = blank()
				memoryStore["santa_" .. uid] = nil
				dirty[uid], lastView[uid], turning[uid], runs[uid] = nil, nil, nil, nil
				takeSack(p)
				if not useMemory then save(uid, true) end
				SantaToast:FireClient(p, { Refresh = true })
				log("🔄 quêtes remises à zéro pour " .. p.Name)
			end
		end
	end
end

game:BindToClose(function()
	for uid in pairs(loaded) do save(uid, true) end
end)

log(("✅ prêt — %d quêtes, %d cachette(s) de renne"):format(#Config.Steps, #SPOTS))
