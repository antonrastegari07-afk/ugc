-- 🔫 [NewGunsAnim v3] FABRICATION DES 3 ARMES ANIMÉES (Honey Badger, Barrett M82A1, Mk47 Mutant)
-- Lit les modèles de Workspace ▸ « new guns and regen coil. » ▸ Model (rien n'y est modifié)
-- et fabrique un vrai Tool par arme dans ServerStorage ▸ NewGuns, sur le modèle de ton AK47
-- (Handle, Flash, Receiver, WeaponHud, Recoil). La main (Handle) est posée EXACTEMENT là où les
-- animations l'attendent (mesuré sur tes pièces), le chargeur (et la culasse du Honey Badger)
-- deviennent des pièces mobiles (Motor6D) animées.
-- Chaque arme reçoit 4 petits scripts : Stats (ses chiffres), GunClient, GunServer, GunWeld.
-- Les animations (KeyframeSequences) sont rangées dans ReplicatedStorage ▸ WeaponSystem ▸ GunAnims.
local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local ID = "NewGunsAnim"

-- 📋 LES 3 ARMES ANIMÉES (Reload = durée du rechargement tactique animé ÷ 0,85)
local ROWS = {
	{ N = "Honeybadger", Src = "Honeybadger", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 25, FireRate = 1/13, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.35 } },
	{ N = "Mk47 mutant", Src = "Mk47 mutant", Mesh = nil, T = "AR", Sight = "RedDot", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 29, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.82 } },
	{ N = "Barrett M82A1", Src = "Barrett M82A1", Mesh = nil, T = "AMR", Sight = "Sniper", Fire = "SNIPER", F = {1,0,0}, U = {0,0,-1}, Bp = false, S = { Damage = 300, FireRate = 1.5, ClipSize = 3, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 5.18, Range = 2000 } },   -- 3 balles, 300 dégâts (tue d'un coup au corps), rechargement long · v3 : clanche entre chaque tir (≈ 1,5 s)
}

-- 🎬 armes ANIMÉES : où est la main sur le modèle d'origine (mesuré sur tes pièces), pièces mobiles
local ANIM = {
	["Honeybadger"] = { Set = "HoneyBadger",
		Anchor = { Mesh = "rbxassetid://9110294191", Size = Vector3.new(3.1200, 1.5576, 0.3177), CF = CFrame.new(1.09834, -0.24269, -0.00909, 0.00000, 0.00000, 1.00000, 0.00000, 1.00000, 0.00000, -1.00000, 0.00000, 0.00000) },
		Pieces = {
			Mag = { Pivot = Vector3.new(0.0000, 0.4197, -0.6687), Parts = { { Mesh = "rbxassetid://9110217732", Size = Vector3.new(0.6669, 1.4483, 0.1909) } } },
			Bolt = { Pivot = Vector3.new(0.0000, 0.4343, -0.5811), Parts = { { Mesh = "rbxassetid://9110311422", Size = Vector3.new(0.7805, 0.1620, 0.1620) } } },
		},
		Muzzle = Vector3.new(0.0000, 0.4672, -3.0835), Port = Vector3.new(0.1387, 0.4343, -0.5811), Sight = Vector3.new(-0.0007, 0.8753, -0.0591),
	},
	["Barrett M82A1"] = { Set = "Barrett",
		Anchor = { Mesh = "rbxassetid://9170188033", Size = Vector3.new(7.9784, 1.3844, 0.4701), CF = CFrame.new(2.14341, -0.38967, 0.05010, 0.00000, 0.00000, 1.00000, 0.00000, 1.00000, 0.00000, -1.00000, 0.00000, 0.00000) },
		Pieces = {
			Mag = { Pivot = Vector3.new(0.0007, 0.4030, -0.6672), Parts = { { Mesh = "rbxassetid://9170188577", Size = Vector3.new(0.8165, 0.8893, 0.1823) } } },
		},
		Muzzle = Vector3.new(0.0000, 0.4475, -4.4771), Port = Vector3.new(0.1935, 0.5205, -0.8789), Sight = Vector3.new(0.0037, 0.7395, 0.0920),
	},
	["Mk47 mutant"] = { Set = "Mk47",
		Anchor = { Mesh = "rbxassetid://9127868859", Size = Vector3.new(5.6138, 1.5477, 0.3684), CF = CFrame.new(0.42490, -0.20828, -0.00302, 0.00000, 0.00000, 1.00000, 0.00000, 1.00000, 0.00000, -1.00000, 0.00000, 0.00000) },
		Pieces = {
			Mag = { Pivot = Vector3.new(0.0000, 0.4869, -0.9329), Parts = { { Mesh = "rbxassetid://9127871658", Size = Vector3.new(1.3200, 1.7978, 0.2254) } } },
		},
		Muzzle = Vector3.new(0.0000, 0.5307, -3.8135), Port = Vector3.new(0.1387, 0.5599, -0.7066), Sight = Vector3.new(-0.0022, 0.9578, -0.9621),
		Back = 0.8,   -- le repère est à l'avant du viseur (tube de 0,45) : œil 0,8 derrière = 0,35 derrière le tube
	},
}

-- ════════════════════════════════════════════════════════════
-- 📐 ÉCHELLE : les nouveaux modèles sont ~1,37× plus grands que tes armes (mesuré sur ton AK47)
-- ════════════════════════════════════════════════════════════
local LONG_SCALE = 0.73
local LABEL = { PISTOL = "Pistolet", MPISTOL = "Pistolet automatique", REVOLVER = "Revolver", SMG = "SMG",
	AR = "Fusil d'assaut", BURST = "Fusil d'assaut (rafale)", BATTLE = "Fusil de combat", DMR = "Fusil de précision",
	SNIPER = "Sniper à verrou", AMR = "Anti-matériel", PUMP = "Fusil à pompe", SEMISG = "Fusil à pompe semi-auto",
	AUTOSG = "Fusil à pompe automatique", LMG = "Mitrailleuse", LAUNCHER = "Lance-roquette" }

local function srcRoot() return workspace:FindFirstChild("new guns and regen coil.") end
-- copie des 3 modèles gardée par l'installeur : tu peux supprimer le gros modèle de Workspace ensuite
local SOURCES = "NewGunsAnim_Sources"
local function meshIdOf(p)
	local ok, v = pcall(function() return p.MeshId end)
	if ok and type(v) == "string" and v ~= "" then return v end
	local ok2, c = pcall(function() return p.MeshContent end)
	if ok2 and c then
		local ok3, u = pcall(function() return c.Uri end)
		if ok3 and type(u) == "string" then return u end
	end
	return ""
end
-- le modèle source d'une arme (les 2 armes appelées « Model » sont reconnues par leur mesh)
local function findSrc(container, row)
	if row.Mesh then
		local id = string.match(row.Mesh, "%d+")
		for _, m in ipairs(container:GetChildren()) do
			if m.Name == row.Src and m:IsA("Model") then
				for _, p in ipairs(m:GetDescendants()) do
					if p:IsA("MeshPart") and string.find(meshIdOf(p), id, 1, true) then return m end
				end
			end
		end
		return nil
	end
	local m = container:FindFirstChild(row.Src)
	return (m and m:IsA("Model")) and m or nil
end
-- cherche le modèle d'une arme : copie gardée (ServerStorage), puis Workspace ▸ « new guns and regen coil. »
-- (directement dedans, ou dans son sous-dossier « Model » comme avant)
local function findSrcAny(row)
	local list = {}
	local saved = SS:FindFirstChild(SOURCES)
	if saved then table.insert(list, saved) end
	local r = srcRoot()
	if r then
		local m = r:FindFirstChild("Model")
		if m then table.insert(list, m) end
		table.insert(list, r)
	end
	for _, c in ipairs(list) do
		local m = findSrc(c, row)
		if m then return m end
	end
	return nil
end

local function clearJoints(inst)
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("JointInstance") or d:IsA("WeldConstraint") then d:Destroy() end
	end
end
local function fmtNum(x)
	if type(x) ~= "number" then return tostring(x) end
	if x > 0 and x < 1 then
		local inv = 1 / x
		local r = math.floor(inv + 0.5)
		if r > 1 and math.abs(inv - r) < 1e-4 then return "1/" .. r end
	end
	if x == math.floor(x) then return tostring(math.floor(x)) end
	return string.format("%.4g", x)
end

-- ════════════════════════════════════════════════════════════
-- 📜 PETITS SCRIPTS DE CHAQUE ARME
-- ════════════════════════════════════════════════════════════
local CLIENT_SRC = [==[
-- [NewGunsAnim v3] Client de l'arme : tout vient de ReplicatedStorage ▸ WeaponSystem ▸ GunTypes
-- (animations, tir, visée par TYPE) + le module « Stats » de cette arme. Ne rien changer ici.
local RS = game:GetService("ReplicatedStorage")
local WC = require(RS.WeaponSystem.WeaponController)
local AnimLive = require(RS:WaitForChild("AnimLive"))
local GunTypes = require(RS.WeaponSystem:WaitForChild("GunTypes"))
AnimLive.Setup(WC, script.Parent, GunTypes.Client(script.Parent))
]==]
local SERVER_SRC = [==[
-- [NewGunsAnim v3] Serveur de l'arme : dégâts, cadence et munitions vérifiés par WeaponServer.
local RS = game:GetService("ReplicatedStorage")
local GunTypes = require(RS:WaitForChild("WeaponSystem"):WaitForChild("GunTypes"))
GunTypes.ServerSetup(script.Parent)
]==]
local WELD_SRC = [==[
-- [NewGunsAnim v3] Prise en main (3e personne).
-- Arme ANIMÉE : les épaules R6 restent des Motor6D (les animations les bougent) et le Handle
-- est tenu par un Motor6D « GunHandle » (au lieu de RightGrip) → tout le monde voit l'animation.
-- Sans animation disponible (Ids non publiés, hors Studio) : l'ancienne prise (WeaponWeld).
local RS = game:GetService("ReplicatedStorage")
local tool = script.Parent
local GunTypes = require(RS.WeaponSystem:WaitForChild("GunTypes"))
local w = GunTypes.Weld(tool)
local set = tool:GetAttribute("GunAnimSet")
local okC, Cfg = pcall(function() return require(RS.WeaponSystem:WaitForChild("GunAnimConfig", 10)) end)
if not (set and okC and Cfg and Cfg.Enabled(set)) then
	require(RS.WeaponSystem.WeaponWeld).Setup(tool, w)
	return
end
tool:SetAttribute("GunAnimOn", true)
tool:SetAttribute("WeldRightBaseC1", Cfg.BR)
tool:SetAttribute("WeldLeftBaseC1", Cfg.BL)
local motor, grip = nil, nil
local function equip()
	local char = tool.Parent
	local arm = char and char:FindFirstChild("Right Arm")
	local h = tool:FindFirstChild("Handle")
	if not (arm and h) then return end
	grip = arm:WaitForChild("RightGrip", 3)
	if tool.Parent ~= char then return end
	if grip then grip.Enabled = false end
	if motor then motor:Destroy() end
	motor = Instance.new("Motor6D")
	motor.Name = "GunHandle"
	motor.Part0 = arm
	motor.Part1 = h
	motor.C0 = Cfg.RG_C0
	motor.C1 = CFrame.new()
	motor.Parent = arm
end
local function unequip()
	if motor then motor:Destroy(); motor = nil end
	grip = nil
end
tool.Equipped:Connect(equip)
tool.Unequipped:Connect(unequip)
]==]

local function statsSource(row, fire)
	local s = row.S
	local o = {}
	local function add(l) table.insert(o, l) end
	add(string.format("-- 📋 STATS de « %s » — %s · viseur %s   [NewGunsAnim v3]", row.N, LABEL[row.T] or row.T, row.Sight))
	add("-- Change les chiffres ICI : le client ET le serveur relisent ce module (rien d'autre à toucher).")
	add("return {")
	add(string.format("\tType = %q,        -- PISTOL MPISTOL REVOLVER SMG AR BURST BATTLE DMR SNIPER AMR PUMP SEMISG AUTOSG LMG LAUNCHER", row.T))
	add(string.format("\tSight = %q,       -- Iron RedDot Holo X2 X3 X4 Sniper Launcher (visée + sensibilité)", row.Sight))
	add(string.format("\tFire = %q,        -- famille du son de tir (GunTypes.FireSounds)", row.Fire))
	add(string.format("\tDamage = %s,        -- dégâts par balle%s", fmtNum(s.Damage), (s.Pellets or 1) > 1 and " (par PLOMB)" or ""))
	add(string.format("\tFireRate = %s,      -- secondes entre deux tirs", fmtNum(s.FireRate)))
	add(string.format("\tClipSize = %s, SpareAmmo = %s,   -- chargeur / réserve", fmtNum(s.ClipSize), fmtNum(s.SpareAmmo)))
	add(string.format("\tHeadshot = %s,      -- multiplicateur de dégâts à la tête", fmtNum(s.Headshot)))
	add(string.format("\tPellets = %s,       -- plombs par tir", fmtNum(s.Pellets or 1)))
	add(string.format("\tReload = %s,        -- secondes de rechargement%s", fmtNum(s.Reload),
		(row.T == "PUMP" or row.T == "SEMISG") and " (PAR CARTOUCHE)" or ""))
	add(string.format("\tRange = %s,", fmtNum(s.Range or 1000)))
	if s.BurstCount then
		add(string.format("\tBurstCount = %s, BurstDelay = %s,   -- coups par rafale / pause entre deux rafales", fmtNum(s.BurstCount), fmtNum(s.BurstDelay or 0.3)))
	end
	if fire then
		add("\t-- 🔊 sons : ceux de tes armes (aucun nouveau son). Change l'Id pour changer le son de tir.")
		add(string.format("\tSounds = { Fire = { Id = %q, Volume = %s } },", fire.Id, fmtNum(fire.Volume or 0.5)))
	end
	add("\t-- réglages fins optionnels : ADS = { FOV = 55 }, Client = { Feel = { CamUp = 1 } }")
	add("}")
	return table.concat(o, "\n")
end

local function buildGun(row, T, GT)
	local AK = T.AK
	local A = ANIM[row.N]
	assert(A, "pas de données d'animation pour « " .. row.N .. " »")
	local src = findSrcAny(row)
	assert(src, "modèle source « " .. row.Src .. " » introuvable")
	local parts = {}
	for _, p in ipairs(src:GetDescendants()) do
		if p:IsA("BasePart") then table.insert(parts, p) end
	end
	assert(#parts > 0, "aucune pièce dans le modèle source")
	-- retrouve une pièce par son mesh + sa taille (mesurés sur ton modèle)
	local function find(spec)
		local id = string.match(spec.Mesh, "%d+")
		for _, p in ipairs(parts) do
			if p:IsA("MeshPart") and string.find(meshIdOf(p), id, 1, true) and (p.Size - spec.Size).Magnitude < 0.03 then
				return p
			end
		end
		return nil
	end
	local anchor = find(A.Anchor)
	assert(anchor, "pièce repère introuvable dans « " .. row.Src .. " » (le modèle a été modifié ?)")
	local s = LONG_SCALE

	-- 1) la main : repère des animations (X droite, Y haut, Z arrière), sur la pièce repère
	local H0 = anchor.CFrame * A.Anchor.CF

	-- 2) pièces mobiles : une racine invisible au pivot, ses morceaux soudés dessus
	local holder = Instance.new("Model")   -- même nom que chez ton AK47 (« Part »)
	holder.Name = "Part"
	local roots, pieceOf = {}, {}
	for pn, P in pairs(A.Pieces) do
		local root = Instance.new("Part")
		root.Name = pn
		root.Size = Vector3.new(0.05, 0.05, 0.05)
		root.Transparency = 1
		root.CanCollide = false; root.CanQuery = false; root.CanTouch = false
		root.Massless = true; root.Anchored = false
		root.CFrame = CFrame.new(P.Pivot)
		root.Parent = holder
		roots[pn] = root
		for _, spec in ipairs(P.Parts) do
			local p = find(spec)
			if p then pieceOf[p] = pn end
		end
	end

	-- 3) pièces copiées, à l'échelle, dans le repère de la main
	local body = Instance.new("Model")
	body.Name = "Body"
	for _, p in ipairs(parts) do
		local rel = H0:ToObjectSpace(p.CFrame)
		local np = p:Clone()
		clearJoints(np)
		for _, ch in ipairs(np:GetChildren()) do
			if ch:IsA("Script") or ch:IsA("LocalScript") then ch:Destroy() end
		end
		np.Size = p.Size * s
		np.CFrame = CFrame.new(rel.Position * s) * rel.Rotation
		np.Anchored = false
		np.CanCollide = false
		np.CanTouch = false
		np.Massless = true
		local pn = pieceOf[p]
		np.Parent = pn and roots[pn] or body
	end
	body.Parent = holder

	-- 4) Handle (main) + Flash au bout du canon
	local handle = AK.Handle:Clone()
	clearJoints(handle)
	handle.Name = "Handle"
	handle.CFrame = CFrame.new()
	handle.Anchored = false
	handle.CanCollide = false
	handle.Transparency = 1
	local flash = AK.Flash:Clone()
	clearJoints(flash)
	flash.Name = "Flash"
	flash.CFrame = CFrame.new(A.Muzzle) * AK.Handle.CFrame:ToObjectSpace(AK.Flash.CFrame).Rotation
	flash.Anchored = false
	flash.CanCollide = false
	flash.Massless = true

	local tool = Instance.new("Tool")
	tool.Name = row.N
	tool.Grip = CFrame.new()            -- la main EST le Handle (comme dans les animations)
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool.ToolTip = (LABEL[row.T] or row.T) .. " · " .. row.N
	tool:SetAttribute("GunType", row.T)
	tool:SetAttribute("GunSight", row.Sight)
	tool:SetAttribute("NewGuns", 1)
	tool:SetAttribute("GunAnimSet", A.Set)
	handle.Parent = tool
	flash.Parent = tool
	holder.Parent = tool

	-- 5) soudures : tout au Handle ; les pièces mobiles par Motor6D (animées)
	for pn, root in pairs(roots) do
		local m = Instance.new("Motor6D")
		m.Name = pn
		m.Part0 = handle
		m.Part1 = root
		m.C0 = CFrame.new(A.Pieces[pn].Pivot)
		m.C1 = CFrame.new()
		m.Parent = handle
	end
	for _, d in ipairs(tool:GetDescendants()) do
		if d:IsA("BasePart") and d ~= handle and roots[d.Name] ~= d then
			local owner = d.Parent and d.Parent:IsA("BasePart") and roots[d.Parent.Name] == d.Parent and d.Parent or handle
			local w = Instance.new("Weld")
			w.Name = "GunWeld"
			w.Part0 = owner
			w.Part1 = d
			w.C0 = owner.CFrame:ToObjectSpace(d.CFrame)
			w.Parent = d
		end
	end

	-- 6) visée (repère d'œil), éjection des douilles
	local e = A.Sight
	local back = A.Back or 0.25   -- distance œil ↔ repère de visée
	local vals = { e.X, e.Y, e.Z, 0, 0, 0, back }
	local keys = { "SightX", "SightY", "SightZ", "SightRX", "SightRY", "SightRZ", "SightBack" }
	for i = 1, 7 do tool:SetAttribute(keys[i], vals[i]) end
	tool:SetAttribute("SightOn", true)
	tool:SetAttribute("SightDefault", string.format("%.4f,%.4f,%.4f,0,0,0,%.2f", e.X, e.Y, e.Z, back))
	local ap = Instance.new("Attachment")
	ap.Name = "AimPoint"
	ap.Position = e
	ap.Parent = handle
	tool:SetAttribute("PortX", A.Port.X)
	tool:SetAttribute("PortY", A.Port.Y)
	tool:SetAttribute("PortZ", A.Port.Z)
	tool:SetAttribute("PortDefault", string.format("%.4f,%.4f,%.4f,0,0,0", A.Port.X, A.Port.Y, A.Port.Z))

	-- 7) objets réseau / HUD de ton AK47
	local rcv = Instance.new("RemoteEvent")
	rcv.Name = "Receiver"
	rcv.Parent = tool
	local hud = AK:FindFirstChild("WeaponHud")
	if hud then hud:Clone().Parent = tool end
	local rec = AK:FindFirstChild("Recoil")
	if rec and rec:IsA("Animation") then rec:Clone().Parent = tool end
	-- contour noir comme tes autres armes (si ton AK47 en a un)
	local hl = AK:FindFirstChildWhichIsA("Highlight", true)
	if hl then
		local c = hl:Clone()
		c.Adornee = nil        -- nil = le modèle parent (toute l'arme, chargeur compris)
		c.Parent = holder
	end

	-- 8) Stats + scripts
	local fire = GT and GT.FireSounds and GT.FireSounds[row.Fire] or nil
	local st = Instance.new("ModuleScript")
	st.Name = "Stats"
	st.Source = statsSource(row, fire)
	st.Parent = tool
	local cl = Instance.new("LocalScript")
	cl.Name = "GunClient"
	cl.Source = CLIENT_SRC
	cl.Parent = tool
	local sv = Instance.new("Script")
	sv.Name = "GunServer"
	sv.Source = SERVER_SRC
	sv.Parent = tool
	local wd = Instance.new("Script")
	wd.Name = "GunWeld"
	wd.Source = WELD_SRC
	wd.Parent = tool

	-- 9) sons posés tout de suite dans le Handle (le serveur les revérifie au jeu)
	if GT and GT.EnsureSounds then
		local S = {}
		for k, v in pairs(row.S) do S[k] = v end
		S.Type, S.Sight, S.Fire = row.T, row.Sight, row.Fire
		if fire then S.Sounds = { Fire = { Id = fire.Id, Volume = fire.Volume } } end
		pcall(GT.EnsureSounds, tool, S)
	end
	return tool, s
end

-- ════════════════════════════════════════════════════════════
-- 💚 REGEN COIL : fabriqué à partir de la pièce « Handle » de Workspace ▸ « new guns and regen coil. »
-- ════════════════════════════════════════════════════════════
local COIL_NAME = "RegenCoil"
local COIL_SRC = "RegenCoil_Handle"     -- nom de la copie gardée dans ServerStorage ▸ NewGunsAnim_Sources
local REGEN_SRC = [==[
-- 💚 REGEN COIL — soin côté SERVEUR (anti-cumul, anti-triche)   [NewGunsAnim v3]
-- Tant que le coil est TENU en main : +30 PV par seconde (par pas de 0,2 s), jamais au-dessus
-- du maximum. Tout est décidé ICI, côté serveur : le client ne peut rien changer.
-- Un attribut sur le Humanoid empêche deux coils de soigner en même temps ; tout s'arrête
-- au rangement, à la mort ou si l'outil disparaît.
local HEAL_PER_SEC = 30    -- PV rendus par seconde (v3 : 10× plus rapide → 100 PV en ~3 s)
local STEP = 0.2           -- un soin toutes les 0,2 s (6 PV à chaque fois)

local tool = script.Parent
local handle = tool:WaitForChild("Handle")
local sound = handle:FindFirstChild("CoilSound")
local fx = handle:FindFirstChild("RegenFX")
local ACTIVE = "RegenCoil_Active"                       -- attribut du Humanoid : quel coil soigne
local myId = game:GetService("HttpService"):GenerateGUID(false)
local gen = 0
local current = nil

local function setFx(on) if fx then fx.Enabled = on end end

local function stop()
	gen += 1
	setFx(false)
	local hum = current
	current = nil
	if hum and hum:GetAttribute(ACTIVE) == myId then hum:SetAttribute(ACTIVE, nil) end
end

tool.Equipped:Connect(function()
	local char = tool.Parent
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	stop()
	gen += 1
	local my = gen
	current = hum
	hum:SetAttribute(ACTIVE, myId)   -- le dernier coil sorti est le seul qui soigne
	if sound then sound:Play() end
	hum.Died:Once(function() if my == gen then stop() end end)
	task.spawn(function()
		while true do
			task.wait(STEP)   -- on attend AVANT de soigner : sortir/ranger vite ne rend rien
			if my ~= gen or tool.Parent ~= char or hum.Parent ~= char or hum.Health <= 0 then break end
			if hum:GetAttribute(ACTIVE) ~= myId then break end
			local healing = hum.Health < hum.MaxHealth
			setFx(healing)   -- ✨ particules vertes seulement quand on soigne vraiment
			if healing then
				hum.Health = math.min(hum.MaxHealth, hum.Health + HEAL_PER_SEC * STEP)
			end
		end
		if my == gen then stop() end
	end)
end)
tool.Unequipped:Connect(stop)
tool.AncestryChanged:Connect(function(_, parent)
	if parent == nil then stop() end
end)
]==]

local function makeRegenFX(handle)
	local e = Instance.new("ParticleEmitter")
	e.Name = "RegenFX"
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(Color3.fromRGB(120, 255, 140), Color3.fromRGB(40, 200, 90))
	e.LightEmission = 0.7
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new(0.7, 1.1)
	e.Rate = 14
	e.Speed = NumberRange.new(1.5, 2.5)
	e.SpreadAngle = Vector2.new(35, 35)
	e.Acceleration = Vector3.new(0, 2, 0)
	e.EmissionDirection = Enum.NormalId.Top
	e.Enabled = false
	e.Parent = handle
	return e
end

-- la pièce du coil : copie gardée (ServerStorage), sinon Workspace ▸ « new guns and regen coil. » ▸ Handle
local function findCoilPart()
	local saved = SS:FindFirstChild(SOURCES)
	local p = saved and saved:FindFirstChild(COIL_SRC)
	if p and p:IsA("BasePart") then return p end
	local r = srcRoot()
	if r then
		for _, c in ipairs(r:GetChildren()) do
			if c:IsA("BasePart") and c.Name == "Handle" then return c end
		end
		for _, c in ipairs(r:GetChildren()) do   -- au cas où : la pièce qui porte le son du coil
			if c:IsA("BasePart") and c:FindFirstChild("CoilSound") then return c end
		end
	end
	return nil
end

local function buildCoil()
	local part = findCoilPart()
	assert(part, "pièce du Regen Coil introuvable (Workspace ▸ « new guns and regen coil. » ▸ Handle)")
	local tool = Instance.new("Tool")
	tool.Name = COIL_NAME
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool.ToolTip = "Regen Coil · +3 PV/s tant que tu le tiens"
	-- même prise et même icône que ton Gravity Coil (s'il existe), sinon une prise standard
	local ref = SS:FindFirstChild("Gravity Coil")
	if ref and ref:IsA("Tool") then
		tool.Grip = ref.Grip
		pcall(function() tool.TextureId = ref.TextureId end)
	end
	local h = part:Clone()
	clearJoints(h)
	for _, ch in ipairs(h:GetChildren()) do
		if ch:IsA("Script") or ch:IsA("LocalScript") then ch:Destroy() end
	end
	h.Name = "Handle"
	h.Anchored = false
	h.CanCollide = false
	h.Massless = true
	h.CFrame = CFrame.new()
	h.Parent = tool
	makeRegenFX(h)
	local sc = Instance.new("Script")
	sc.Name = "RegenServer"
	sc.Source = REGEN_SRC
	sc.Parent = tool
	tool:SetAttribute("InstalledBy", ID)
	return tool
end


local function templates()
	local AK = SS:FindFirstChild("AK47")
	if not (AK and AK:IsA("Tool") and AK:FindFirstChild("Handle") and AK:FindFirstChild("Flash")) then
		return nil, "ServerStorage ▸ AK47 (avec Handle et Flash) introuvable : il sert de modèle."
	end
	return { AK = AK }
end

-- les animations livrées à part (fichier GUNANIMS_v116.rbxm, inséré dans Studio)
local ANIMS_NAME = "GUNANIMS_v116"
local function animsSource()
	for _, where in ipairs({ SS, workspace, RS }) do
		local f = where:FindFirstChild(ANIMS_NAME)
		if f and f:IsA("Folder") then return f end
	end
	return nil
end
local function animsDest()
	local ws = RS:FindFirstChild("WeaponSystem")
	return ws and ws:FindFirstChild("GunAnims")
end

local H = {}
-- v113 (128 armes) et v114 (3 armes animées) fabriquent le même dossier ServerStorage ▸ NewGuns
-- et modifient les mêmes scripts : v113 doit être retiré d'abord.
-- v114 (repère [NewGunsAnim v1]) et v115 (repère [NewGunsAnim v2]) modifient les mêmes scripts :
-- l'ancienne version doit être retirée avec SON installeur avant d'installer celle-ci.
local OLD = {
	{ mark = "[NewGunsAnim v1]", ver = "v114", desc = "3 armes animées" },
	{ mark = "[NewGunsAnim v2]", ver = "v115", desc = "3 armes animées v2" },
}
local function oldInstalled()
	local ws = RS:FindFirstChild("WeaponSystem")
	local wc = ws and ws:FindFirstChild("WeaponController")
	if not (wc and wc:IsA("ModuleScript")) then return nil end
	local ok, src = pcall(function() return wc.Source end)
	if not (ok and type(src) == "string") then return nil end
	for _, o in ipairs(OLD) do
		if string.find(src, o.mark, 1, true) then return o end
	end
	return nil
end
function H.precheck(reverse)
	local o = oldInstalled()
	if o then
		return "la " .. o.ver .. " (" .. o.desc .. ", repère " .. o.mark .. ") est installée.\n"
			.. "   Retire-la d'abord avec SON installeur :\n"
			.. "   require(game.ServerStorage.INSTALLERS_" .. o.ver .. ".NewGunsAnim)(\"uninstall\")\n"
			.. "   puis relance cette commande. Rien n'a été modifié."
	end
	if reverse then return nil end
	local v113 = false
	local f = SS:FindFirstChild("NewGuns")
	if f and f:GetAttribute("InstalledBy") == "NewGuns" then v113 = true end
	local ws = RS:FindFirstChild("WeaponSystem")
	local wc = ws and ws:FindFirstChild("WeaponController")
	if wc and wc:IsA("ModuleScript") then
		local ok, src = pcall(function() return wc.Source end)
		if ok and type(src) == "string" and string.find(src, "[NewGuns v1]", 1, true) then v113 = true end
	end
	if v113 then
		return "la v113 (« 129 nouvelles armes », repère [NewGuns v1]) est encore installée.\n"
			.. "   Elle remplace les mêmes scripts : désinstalle-la d'abord avec\n"
			.. "   require(game.ServerStorage.INSTALLERS_v113.NewGuns)(\"uninstall\")\n"
			.. "   puis relance cette commande. Rien n'a été modifié."
	end
	return nil
end

function H.prepare(reverse)
	local folder = SS:FindFirstChild("NewGuns")
	local dest = animsDest()
	local mineF = folder ~= nil and folder:GetAttribute("InstalledBy") == ID
	local mineA = dest ~= nil and dest:GetAttribute("InstalledBy") == ID
	local coil = SS:FindFirstChild(COIL_NAME)
	local mineC = coil ~= nil and coil:GetAttribute("InstalledBy") == ID
	if reverse then
		return { installed = mineF or mineA or mineC, lines = {} }
	end
	if folder and not mineF then
		return { err = "ServerStorage ▸ NewGuns existe déjà et n'a pas été créé par cet installeur. Renomme-le, puis relance." }
	end
	if dest and not mineA then
		return { err = "ReplicatedStorage ▸ WeaponSystem ▸ GunAnims existe déjà et n'a pas été créé par cet installeur. Renomme-le, puis relance." }
	end
	if mineF or mineA or mineC then
		return { installed = true, lines = { "🔫 armes déjà fabriquées (ServerStorage ▸ NewGuns)" } }
	end
	local T, terr = templates()
	if not T then return { err = terr } end
	local found, missing = 0, {}
	for _, row in ipairs(ROWS) do
		if findSrcAny(row) then found += 1 else table.insert(missing, row.N) end
	end
	local lines = { string.format("🔫 fabriquera %d arme(s) animée(s) dans ServerStorage ▸ NewGuns (%d modèle(s) trouvé(s) sur %d)",
		found, found, #ROWS) }
	if found == 0 then
		return { err = "modèles Honeybadger / Mk47 mutant / Barrett M82A1 introuvables : ni dans Workspace ▸ « new guns and regen coil. », "
			.. "ni dans ServerStorage ▸ " .. SOURCES .. "." }
	end
	if #missing > 0 then table.insert(lines, "[ERREUR] modèle(s) introuvable(s) (sautés) : " .. table.concat(missing, ", ")) end
	if not SS:FindFirstChild(SOURCES) then
		table.insert(lines, "📦 gardera une copie des 3 modèles dans ServerStorage ▸ " .. SOURCES
			.. " (tu pourras supprimer « new guns and regen coil. » de Workspace)")
	end
	if coil then
		table.insert(lines, "[ERREUR] ServerStorage ▸ " .. COIL_NAME .. " existe déjà (pas créé par cet installeur) : le Regen Coil ne sera pas fabriqué. "
			.. "Renomme-le si tu veux le nouveau, puis (\"uninstall\") et réinstalle.")
	elseif findCoilPart() then
		table.insert(lines, "💚 fabriquera le Regen Coil → ServerStorage ▸ " .. COIL_NAME .. " (soin côté serveur, +30 PV/s)")
	else
		table.insert(lines, "[ERREUR] pièce du Regen Coil introuvable (Workspace ▸ « new guns and regen coil. » ▸ Handle) : coil sauté")
	end
	table.insert(lines, "🏆 streak : récompenses permanentes À VIE = Regen Coil (40) · Honey Badger (65) · Barrett M82A1 (100) — Mk47 Mutant = top 100 du classement des kills (en 1v1)")
	if not RS:FindFirstChild("WeaponSounds") then
		table.insert(lines, "⚠️ ReplicatedStorage ▸ WeaponSounds introuvable : les sons des animations seront muets")
	end
	if animsSource() then
		table.insert(lines, "🎬 rangera " .. ANIMS_NAME .. " → ReplicatedStorage ▸ WeaponSystem ▸ GunAnims (animations pour Studio + publication)")
	else
		table.insert(lines, "⚠️ dossier " .. ANIMS_NAME .. " introuvable (insère d'abord GUNANIMS_v116.rbxm) : "
			.. "sans lui ni Ids publiés, les 3 armes gardent l'ancienne tenue (pas d'animation). "
			.. "Si tu l'insères après coup : (\"uninstall\"), insère-le, puis réinstalle.")
	end
	return { installed = false, lines = lines }
end

function H.apply()
	local out = {}
	local function log(l) table.insert(out, l) end
	local T = assert(templates())
	local GT = nil
	local okG, resG = pcall(function()
		return require(RS:WaitForChild("WeaponSystem"):WaitForChild("GunTypes", 5))
	end)
	if okG and type(resG) == "table" then GT = resG
	else log("[ERREUR] GunTypes illisible (" .. tostring(resG) .. ") : les sons seront posés au lancement du jeu") end

	-- 🎬 animations d'abord (les scripts des armes les cherchent au lancement)
	local okA, errA = pcall(function()
		local src = animsSource()
		if not src then error("dossier " .. ANIMS_NAME .. " introuvable (insère GUNANIMS_v116.rbxm puis relance)") end
		src:SetAttribute("InstalledBy", ID)
		src:SetAttribute("CameFrom", src.Parent:GetFullName())
		src.Name = "GunAnims"
		src.Parent = RS:WaitForChild("WeaponSystem")
	end)
	if okA then log("[OK] animations → ReplicatedStorage ▸ WeaponSystem ▸ GunAnims")
	else log("[ERREUR] animations : " .. tostring(errA)) end

	local folder = Instance.new("Folder")
	folder.Name = "NewGuns"
	folder:SetAttribute("InstalledBy", ID)
	folder:SetAttribute("InstalledAt", os.date("%Y-%m-%d %H:%M"))
	local okN, bad = 0, 0
	for _, row in ipairs(ROWS) do
		local ok, tool, sc = pcall(buildGun, row, T, GT)
		if ok and tool then
			tool.Parent = folder
			okN += 1
			log(string.format("[OK] %-16s %-5s viseur %-7s jeu d'animations %s (échelle %.2f)",
				row.N, row.T, row.Sight, ANIM[row.N].Set, sc))
		else
			bad += 1
			log("[ERREUR] " .. row.N .. " : " .. tostring(tool))
		end
	end
	folder.Parent = SS

	-- 💚 Regen Coil
	local okC, errC = true, nil
	if SS:FindFirstChild(COIL_NAME) then
		okC, errC = false, "ServerStorage ▸ " .. COIL_NAME .. " existe déjà : laissé tel quel"
	else
		okC, errC = pcall(function()
			local c = buildCoil()
			c.Parent = SS
		end)
	end
	if okC then log("[OK] Regen Coil → ServerStorage ▸ " .. COIL_NAME .. " (script « RegenServer », +3 PV/s)")
	else log("[ERREUR] Regen Coil : " .. tostring(errC)) end

	-- 📦 copie des 3 modèles d'origine (une seule fois ; jamais retirée, pour pouvoir réinstaller
	-- même après avoir supprimé le gros modèle de Workspace)
	if not SS:FindFirstChild(SOURCES) then
		local okS, errS = pcall(function()
			local keep = Instance.new("Folder")
			keep.Name = SOURCES
			keep:SetAttribute("Info", "Modèles d'origine des 3 armes animées + pièce du Regen Coil. Garde ce dossier pour pouvoir réinstaller.")
			for _, row in ipairs(ROWS) do
				local m = findSrcAny(row)
				if m then
					local c = m:Clone()
					if c then c.Name = row.Src; c.Parent = keep end
				end
			end
			keep.Parent = SS
		end)
		if okS then log("[OK] copie des 3 modèles → ServerStorage ▸ " .. SOURCES)
		else log("[ERREUR] copie des modèles : " .. tostring(errS)) end
	end
	-- 📦 + la pièce du Regen Coil (ajoutée une seule fois)
	local keep = SS:FindFirstChild(SOURCES)
	if keep and not keep:FindFirstChild(COIL_SRC) then
		local p = findCoilPart()
		if p and p.Parent ~= keep then
			local okK = pcall(function() local c = p:Clone(); c.Name = COIL_SRC; c.Parent = keep end)
			log(okK and ("[OK] copie de la pièce du Regen Coil → ServerStorage ▸ " .. SOURCES) or "[ERREUR] copie de la pièce du Regen Coil")
		end
	end
	table.insert(out, 1, string.format("🔫 RÉSUMÉ : %d arme(s) animée(s) fabriquée(s), %d erreur(s) · animations %s · Regen Coil %s",
		okN, bad, okA and "OK" or "ABSENTES", okC and "OK" or "ERREUR"))
	return out
end

function H.revert()
	local out = {}
	local folder = SS:FindFirstChild("NewGuns")
	if folder and folder:GetAttribute("InstalledBy") == ID then
		folder.Parent = nil
		table.insert(out, "🗑️ retiré : ServerStorage ▸ NewGuns (Ctrl+Z pour annuler)")
	end
	local coil = SS:FindFirstChild(COIL_NAME)
	if coil and coil:GetAttribute("InstalledBy") == ID then
		coil.Parent = nil
		table.insert(out, "🗑️ retiré : ServerStorage ▸ " .. COIL_NAME .. " (Ctrl+Z pour annuler)")
	end
	local dest = animsDest()
	if dest and dest:GetAttribute("InstalledBy") == ID then
		-- rien n'est détruit : le dossier d'animations retourne dans ServerStorage
		dest.Name = ANIMS_NAME
		dest:SetAttribute("InstalledBy", nil)
		dest.Parent = SS
		table.insert(out, "↩️ animations remises dans ServerStorage ▸ " .. ANIMS_NAME)
	end
	return out
end

return H
