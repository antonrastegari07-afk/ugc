--[[
	🔨 ShockwaveHammer_Server — numéros de série, livraison du marteau, validation du rebond
	📍 ServerScriptService ▸ ShockwaveHammer_Server   (Script, placé par l'installeur ShockwaveHammer174)
	   Tourne même quand l'event de Noël est fini : les propriétaires gardent leur marteau.
	   ChristmasEvent_Server (palier t10 acheté) appelle _G.ShockwaveHammer.Give(player).

	🔒 RÈGLES (même principe que la faux de Jack)
	  • Le numéro est réservé ATOMIQUEMENT (UpdateAsync sur un compteur), puis écrit UNE fois pour le joueur.
	    Un joueur qui a déjà un numéro le garde à vie : jamais deux numéros, jamais deux marteaux.
	  • Seul le serveur décide qui reçoit le marteau (palier t10 du pass vérifié par ChristmasEvent_Server).
	  • Le client ne fait que DEMANDER un rebond : le serveur vérifie la recharge, le marteau en main, le joueur vivant,
	    puis ouvre une courte fenêtre « HammerBounceUntil » pour l'anti-cheat de vitesse.
	  • Lecture DataStore ratée → on réessaie ; jamais de marteau donné « à l'aveugle ».
	  • Aucune boucle permanente : tout passe par des événements (apparition, sac vidé, sortie d'arène).
--]]

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage     = game:GetService("ServerStorage")
local DataStoreService  = game:GetService("DataStoreService")
local RunService        = game:GetService("RunService")

local S = {}

-- [ShockwaveHammer174] réglages partagés serveur/client : ReplicatedStorage ▸ HAMMER_CONFIG
local Config = require(ReplicatedStorage:WaitForChild("HAMMER_CONFIG"))
local REMOTE_NAME = "ShockwaveHammerEvent"
local B = Config.Bounce or {}

-- 🛠️ DEVS : marteau DORÉ avec « DEV » à la place du numéro, donné dès la connexion (comme la faux).
--    Aucun numéro réservé, rien d'écrit dans le DataStore. ⚠️ même liste que ton ADMIN PANEL.
local ADMIN_IDS = { 3203521470, 11017023724, 8456613930, 8142402169, 10420404767 }
local IS_DEV = {}
for _, id in ipairs(ADMIN_IDS) do IS_DEV[id] = true end
local DEV_REC = { serial = "DEV", gold = true, dev = true }

local function log(...)
	if Config.Debug then print("🔨 [Hammer]", ...) end
end

-- ════════════════════════════════════════════════════════════════
-- 💾 STOCKAGE
-- ════════════════════════════════════════════════════════════════
local STORE
pcall(function() STORE = DataStoreService:GetDataStore("ShockwaveHammer_v1") end)
local memory = {}
local useMemory = RunService:IsStudio() and Config.StudioFreshStart ~= false
if useMemory then
	warn("🧪 [Hammer] Studio : numéros de série en mémoire (compteur séparé, remis à zéro à chaque Play)")
end

local function get(key)
	if useMemory then return true, memory[key] end
	if not STORE then return false, "no datastore" end
	return pcall(function() return STORE:GetAsync(key) end)
end
local function update(key, fn)
	if useMemory then
		local v = fn(memory[key])
		if v ~= nil then memory[key] = v end
		return true, memory[key]
	end
	if not STORE then return false, "no datastore" end
	return pcall(function() return STORE:UpdateAsync(key, fn) end)
end

-- owners[uid] = { serial = n, gold = bool } | false (pas propriétaire) | nil (pas encore lu)
local owners = {}
local loading = {}
local granting = {}

local function validRecord(v)
	return type(v) == "table" and type(v.serial) == "number" and v.serial >= 1 and v.serial == math.floor(v.serial)
end

function S.IsDev(uid) return IS_DEV[uid] == true end
function S.IsGold(serial) return type(serial) == "number" and serial <= (Config.GoldCount or 0) end

function S.Load(uid)
	if owners[uid] ~= nil then return true end
	if IS_DEV[uid] then owners[uid] = DEV_REC return true end
	if loading[uid] then
		while loading[uid] do task.wait(0.1) end
		return owners[uid] ~= nil
	end
	loading[uid] = true
	local ok, v
	for attempt = 1, 5 do
		ok, v = get("owner_" .. uid)
		if ok then break end
		warn(("⚠️ [Hammer] lecture %d/5 ratée pour %d : %s"):format(attempt, uid, tostring(v)))
		task.wait(math.min(1.5 * attempt, 5) + math.random())
	end
	loading[uid] = nil
	if not ok then return false end
	owners[uid] = validRecord(v) and { serial = v.serial, gold = v.gold == true } or false
	return true
end

function S.Owner(uid)
	local o = owners[uid]
	if o then return o.serial, o.gold end
	return nil
end

-- nouveau numéro (compteur atomique) puis écrit pour ce joueur ; un numéro déjà écrit (autre serveur) est gardé
local function allocate(player)
	local uid = player.UserId
	local n
	local okC, errC = update("counter", function(old)
		n = (tonumber(old) or 0) + 1
		return n
	end)
	if okC and tonumber(errC) then n = tonumber(errC) end
	if not okC or not n then
		warn("❌ [Hammer] compteur indisponible : " .. tostring(errC))
		return nil
	end
	local final
	local okO, errO = update("owner_" .. uid, function(old)
		if validRecord(old) then final = old return nil end
		final = { serial = n, gold = S.IsGold(n), t = os.time() }
		return final
	end)
	if not okO or not validRecord(final) then
		warn("❌ [Hammer] écriture du propriétaire ratée (numéro " .. tostring(n) .. " perdu) : " .. tostring(errO))
		return nil
	end
	return final
end

-- ════════════════════════════════════════════════════════════════
-- 🎁 LIVRAISON (sac + StarterGear : revient à chaque réapparition et à chaque connexion)
-- ════════════════════════════════════════════════════════════════
local TOOLS = ServerStorage:WaitForChild("ShockwaveHammer", 30)

local function isHammer(t) return t and t:IsA("Tool") and t:GetAttribute("ShockwaveHammer") == true end
S.IsHammer = isHammer

local function inArena(player)
	if player:GetAttribute("InArena") == true then return true end
	local pa = _G.PlayersInArena
	return type(pa) == "table" and pa[player.UserId] ~= nil and pa[player.UserId] ~= false
end
local KEEP_IN_PVP = Config.KeepInPvP ~= false   -- le marteau reste aussi en PvP (KeepInPvP = false pour l'enlever)

local function collect(container, out)
	if container then
		for _, c in ipairs(container:GetChildren()) do if isHammer(c) then table.insert(out, c) end end
	end
	return out
end

local function makeTool(rec)
	local tpl = TOOLS and TOOLS:FindFirstChild(rec.gold and "Hammer_Gold" or "Hammer_Normal")
	if not tpl then warn("❌ [Hammer] modèle introuvable dans ServerStorage ▸ ShockwaveHammer (lance l'installeur)") return nil end
	local tool = tpl:Clone()
	local label = rec.dev and "DEV" or string.format(Config.SerialFormat or "#%d", rec.serial)
	tool.Name = (Config.ToolName or "Shockwave Hammer") .. " " .. label
	tool.ToolTip = Config.ToolTip or ""
	tool.CanBeDropped = false
	if type(Config.Icon) == "string" and Config.Icon ~= "" then
		tool.TextureId = Config.Icon:find("rbxassetid://") and Config.Icon or ("rbxassetid://" .. Config.Icon)
	end
	-- le marteau ne touche jamais le décor ni les joueurs (sa grosse masse contre un mur ferait rebondir le joueur)
	for _, p in ipairs(tool:GetDescendants()) do
		if p:IsA("BasePart") then p.CanCollide = false ; p.CanTouch = false ; p.Massless = true end
	end
	tool:SetAttribute("ShockwaveHammer", true)
	tool:SetAttribute("Serial", rec.serial)
	tool:SetAttribute("Gold", rec.gold == true)
	for _, d in ipairs(tool:GetDescendants()) do
		if d:IsA("TextLabel") and (d.Name == "Serial" or d.Name == "SerialShine") then d.Text = label end
	end
	return tool
end

-- 🛑 anti-boucle : si un AUTRE script retire le marteau sans arrêt, on ne le recrée pas en boucle
local regive = {}
local function regiveAllowed(player)
	local uid = player.UserId
	local t = os.clock()
	local r = regive[uid]
	if not r or t - r.t0 > 60 then r = { n = 0, t0 = t, warned = r and r.warned } regive[uid] = r end
	if r.pauseUntil and t < r.pauseUntil then return false end
	r.n += 1
	if r.n > 4 then
		r.pauseUntil = t + 30
		if not r.warned then
			r.warned = true
			warn(("⚠️ [Hammer] le marteau de %s disparaît sans arrêt (un autre script le retire ?) : pause 30 s"):format(player.Name))
		end
		return false
	end
	return true
end

local spawnedAt = {}
local ensureQueued = {}

-- exactement UN marteau dans StarterGear et UN dans le sac / en main (les doubles sont retirés)
function S.Ensure(player)
	if Config.Enabled == false or not player.Parent then return end
	local uid = player.UserId
	local rec = owners[uid]
	if not rec or (inArena(player) and not KEEP_IN_PVP) then return end
	local gear = player:FindFirstChild("StarterGear")
	if gear then
		local g = collect(gear, {})
		if #g == 0 then
			if regiveAllowed(player) then local t = makeTool(rec) if t then t.Parent = gear end end
		else
			for i = 2, #g do g[i]:Destroy() end
		end
	end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local bp = player:FindFirstChildOfClass("Backpack")
	if not (hum and hum.Health > 0 and bp) then return end
	if os.clock() - (spawnedAt[uid] or 0) < 2 then return end      -- laisse Roblox recopier StarterGear d'abord
	local held = collect(bp, collect(char, {}))
	if #held == 0 then
		if not regiveAllowed(player) then return end
		local t = makeTool(rec)
		if t then t.Parent = bp ; log("🔁 marteau rendu à " .. player.Name) end
	else
		for i = 2, #held do held[i]:Destroy() end
	end
end

-- vérification planifiée UNE fois (regroupe les événements proches : aucune boucle)
local function queueEnsure(player, delay)
	local uid = player.UserId
	if ensureQueued[uid] then return end
	ensureQueued[uid] = true
	task.delay(delay or 2.2, function()
		ensureQueued[uid] = nil
		if player.Parent then
			local ok, err = pcall(S.Ensure, player)
			if not ok then warn("⚠️ [Hammer] vérification du marteau : " .. tostring(err)) end
		end
	end)
end
S.QueueEnsure = queueEnsure

function S.Deliver(player)
	if Config.Enabled == false then return false end
	if not owners[player.UserId] then return false end
	queueEnsure(player, 0.1)
	return true
end

-- 🎁 DONNER (appelé par ChristmasEvent_Server quand le palier t10 est acheté, et à chaque réapparition)
--    idempotent : rappeler Give ne donne jamais un 2e numéro ni un 2e marteau. Renvoie true si le marteau est (ou sera) là.
function S.Give(player)
	if Config.Enabled == false then return false end
	local uid = player.UserId
	while granting[uid] do task.wait(0.1) end
	if not S.Load(uid) then return false end
	if owners[uid] then S.Deliver(player) return true end
	granting[uid] = true
	local rec = allocate(player)
	granting[uid] = nil
	if not rec then return false end
	owners[uid] = { serial = rec.serial, gold = rec.gold == true }
	log(("🏅 %s reçoit le marteau %s (%s)"):format(player.Name, string.format(Config.SerialFormat or "#%d", rec.serial),
		rec.gold and "DORÉ" or "normal"))
	S.Deliver(player)
	return true
end

-- ════════════════════════════════════════════════════════════════
-- 🦴 TENUE : Motor6D « HammerGrip » (Torso → Handle) pour que les animations bougent le marteau
-- ════════════════════════════════════════════════════════════════
local function hookCharacter(player, char)
	char.ChildAdded:Connect(function(tool)
		if not isHammer(tool) then return end
		for _, other in ipairs(char:GetChildren()) do         -- jamais 2 marteaux en main
			if other ~= tool and isHammer(other) then
				local bp = player:FindFirstChildOfClass("Backpack")
				if bp then other.Parent = bp else other:Destroy() end
			end
		end
		local torso = char:FindFirstChild("Torso")
		local handle = tool:FindFirstChild("Handle")
		if not torso or not handle then return end
		local arm = char:FindFirstChild("Right Arm")
		local t0 = os.clock()
		while os.clock() - t0 < 1 and tool.Parent == char do
			local rg = arm and arm:FindFirstChild("RightGrip")
			if rg then rg:Destroy() break end
			task.wait()
		end
		if tool.Parent ~= char then return end
		local old = torso:FindFirstChild("HammerGrip")
		if old then old:Destroy() end
		local m = Instance.new("Motor6D")
		m.Name = "HammerGrip"
		m.C0 = CFrame.new()
		m.C1 = tool:GetAttribute("GripC1") or CFrame.new()
		m.Part0 = torso
		m.Part1 = handle
		m.Parent = torso
	end)
	char.ChildRemoved:Connect(function(tool)
		if not isHammer(tool) then return end
		local torso = char:FindFirstChild("Torso")
		local m = torso and torso:FindFirstChild("HammerGrip")
		if m and (m.Part1 == nil or not m.Part1:IsDescendantOf(char)) then m:Destroy() end
		-- le marteau a quitté le joueur (pas juste rangé dans le sac) → on vérifie dans un instant
		task.defer(function()
			local bp = player:FindFirstChildOfClass("Backpack")
			if tool.Parent ~= bp and tool.Parent ~= char then queueEnsure(player) end
		end)
	end)
end

-- ════════════════════════════════════════════════════════════════
-- 💥 REBOND (validation serveur)
-- ════════════════════════════════════════════════════════════════
local lastBounce = {}

local function equipped(player)
	local c = player.Character
	if not c then return nil end
	for _, t in ipairs(c:GetChildren()) do if isHammer(t) then return t end end
	return nil
end

function S.CanBounce(player)
	if Config.Enabled == false then return false, "off" end
	local uid = player.UserId
	if not owners[uid] then return false, "not_owner" end
	local c = player.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if not h or h.Health <= 0 then return false, "dead" end
	if not equipped(player) then return false, "not_equipped" end
	for _, a in ipairs(B.BlockedAttributes or {}) do
		if player:GetAttribute(a) == true or (c and c:GetAttribute(a) == true) then return false, "blocked_" .. a end
	end
	-- petite tolérance réseau (le client compte la recharge de son côté)
	if lastBounce[uid] and os.clock() - lastBounce[uid] < (B.Cooldown or 3) * 0.85 - 0.1 then return false, "cooldown" end
	return true
end

function S.Bounce(player)
	local ok, why = S.CanBounce(player)
	if not ok then
		log("⛔ rebond refusé pour " .. player.Name .. " : " .. tostring(why))
		if _G.AntiExploit and _G.AntiExploit.NoteBlockedClaim and why == "cooldown" then
			pcall(function() _G.AntiExploit.NoteBlockedClaim(player, "Hammer_" .. why) end)
		end
		return false, why
	end
	lastBounce[player.UserId] = os.clock()
	local untilT = workspace:GetServerTimeNow() + (B.SlamDelay or 0.5) + (B.AntiCheatGrace or 1.6)
	player:SetAttribute("HammerBounceUntil", untilT)
	return true
end

-- pour ton anti-cheat de vitesse :  if _G.ShockwaveHammerIsBouncing and _G.ShockwaveHammerIsBouncing(player) then (ignorer) end
function S.IsBouncing(player)
	local u = player:GetAttribute("HammerBounceUntil")
	return type(u) == "number" and workspace:GetServerTimeNow() < u
end

-- ════════════════════════════════════════════════════════════════
-- 🚀 DÉMARRAGE (appelé une fois par HammerServer)
-- ════════════════════════════════════════════════════════════════
local started = false

function S.Start()
	if started then return end
	started = true
	_G.ShockwaveHammer = { Give = S.Give, Owner = S.Owner, IsBouncing = S.IsBouncing }
	_G.ShockwaveHammerIsBouncing = S.IsBouncing
	local remote = ReplicatedStorage:FindFirstChild(REMOTE_NAME)
	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = REMOTE_NAME
		remote.Parent = ReplicatedStorage
	end
	local bucket = {}
	remote.OnServerEvent:Connect(function(player, action, arg)
		if type(action) ~= "string" then return end
		local uid = player.UserId
		local now = os.clock()
		local b = bucket[uid] or { n = 4, t = now }
		b.n = math.min(4, b.n + (now - b.t) * 1.5) ; b.t = now ; bucket[uid] = b
		if b.n < 1 then return end
		b.n -= 1
		if action == "Bounce" then
			local dir = typeof(arg) == "Vector3" and arg or Vector3.zero
			if dir.Magnitude ~= dir.Magnitude or dir.Magnitude > 2 then dir = Vector3.zero end
			dir = Vector3.new(dir.X, 0, dir.Z)
			if S.Bounce(player) then
				-- les autres joueurs jouent les effets chez eux (rien de physique ni d'effet répliqué par le serveur)
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= player then remote:FireClient(p, "FX", player, dir.Magnitude > 0.1 and dir.Unit or nil) end
				end
			else
				remote:FireClient(player, "Refused")
			end
		end
	end)

	local function onPlayer(player)
		local uid = player.UserId
		spawnedAt[uid] = os.clock()
		player.CharacterAdded:Connect(function(char)
			spawnedAt[uid] = os.clock()
			hookCharacter(player, char)
			queueEnsure(player, 2.5)
		end)
		if player.Character then hookCharacter(player, player.Character) end
		-- sortie du PvP : le marteau revient (l'arène a vidé le sac)
		player:GetAttributeChangedSignal("InArena"):Connect(function()
			if player:GetAttribute("InArena") ~= true then queueEnsure(player, 1) end
		end)
		-- sac vidé par un autre script (arène, reset d'inventaire…) → vérification dans un instant
		local function watchBackpack(bp)
			bp.ChildRemoved:Connect(function(t)
				if isHammer(t) then
					task.defer(function()
						local c = player.Character
						if not (c and t.Parent == c) then queueEnsure(player) end
					end)
				end
			end)
		end
		local bp0 = player:FindFirstChildOfClass("Backpack")
		if bp0 then watchBackpack(bp0) end
		player.ChildAdded:Connect(function(c) if c:IsA("Backpack") then watchBackpack(c) end end)
		task.spawn(function()
			local backoff = 3
			while player.Parent and not S.Load(uid) do
				task.wait(backoff)
				backoff = math.min(backoff * 2, 30)
			end
			if player.Parent and owners[uid] then S.Deliver(player) end
		end)
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, p in ipairs(Players:GetPlayers()) do task.spawn(onPlayer, p) end
	Players.PlayerRemoving:Connect(function(p)
		local uid = p.UserId
		owners[uid], lastBounce[uid], bucket[uid], spawnedAt[uid], regive[uid], ensureQueued[uid] = nil, nil, nil, nil, nil, nil
	end)

	-- 🧪 Studio seulement (Command Bar en vue « Server ») :
	--    _G.HammerGive("TonPseudo")     → le prochain numéro       _G.HammerGive("TonPseudo", 1) → forcer le n° 1 (doré)
	--    _G.HammerReset("TonPseudo")    → retire le marteau et le numéro (mémoire Studio)
	if RunService:IsStudio() then
		local function find(name)
			for _, p in ipairs(Players:GetPlayers()) do
				if not name or p.Name == name or p.DisplayName == name then return p end
			end
		end
		local function wipe(p)
			for _, c in ipairs({ p:FindFirstChild("StarterGear"), p:FindFirstChildOfClass("Backpack"), p.Character }) do
				if c then for _, t in ipairs(c:GetChildren()) do if isHammer(t) then t:Destroy() end end end
			end
		end
		_G.HammerGive = function(name, serial)
			local p = find(name)
			if not p then warn("[Hammer] joueur introuvable") return end
			if serial then
				owners[p.UserId] = { serial = serial, gold = S.IsGold(serial) }
				memory["owner_" .. p.UserId] = { serial = serial, gold = S.IsGold(serial), t = os.time() }
				wipe(p)
				S.Deliver(p)
			else
				print(S.Give(p))
			end
		end
		_G.HammerReset = function(name)
			local p = find(name)
			if not p then return end
			owners[p.UserId] = false
			memory["owner_" .. p.UserId] = nil
			wipe(p)
			log("🔄 marteau retiré pour " .. p.Name)
		end
	end
	log("✅ Shockwave Hammer prêt")
end

S.Start()
