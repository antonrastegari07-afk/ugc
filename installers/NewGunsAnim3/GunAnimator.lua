-- ════════════════════════════════════════════════════════════════════
-- 🎬 GunAnimator — VRAIES animations des armes animées   [NewGunsAnim v3]
--   Honey Badger · Barrett M82A1 · Mk47 Mutant
--
--   • 1re personne : le viewmodel du WeaponController reçoit des Motor6D
--     (Root → bras, bras droit → Handle, Handle → pièces) + un Animator.
--   • 3e personne : les pistes « TP » jouent sur TON personnage (épaules R6
--     + Motor6D « GunHandle » posé par le serveur) → les autres joueurs les voient.
--   • Les repères (KeyframeMarker) déclenchent les sons, le chargeur qui
--     tombe (WeaponFX2.Drop), le chargeur caché / réaffiché, la culasse.
--   • Le WeaponController garde TOUTE la logique (tir, munitions, dégâts,
--     rechargement, visée) : ce module ne fait QUE l'image et le son.
--
--   Réglages (Ids publiés, sons, secousse…) : WeaponSystem ▸ GunAnimConfig
-- ════════════════════════════════════════════════════════════════════
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local WS = RS:WaitForChild("WeaponSystem")
local Config = require(WS:WaitForChild("GunAnimConfig"))
local FX2 = nil
pcall(function() FX2 = require(WS:WaitForChild("WeaponFX2")) end)

local GA = {}
GA.Config = Config

-- ─── Animations : Id publié, sinon (Studio seulement) la KeyframeSequence locale ───
local animCache = {}
function GA.Anim(set, rig, name)
	local key = set .. "_" .. rig .. "_" .. name
	local c = animCache[key]
	if c ~= nil then return c or nil end
	local id = Config.IdOf(set, rig .. "_" .. name)
	if not id and RunService:IsStudio() then
		local ks = Config.LocalSequence(set, key)
		if ks then
			local ok, res = pcall(function()
				return game:GetService("KeyframeSequenceProvider"):RegisterKeyframeSequence(ks)
			end)
			if ok and res then id = res end
		end
	end
	if not id then animCache[key] = false; return nil end
	local a = Instance.new("Animation")
	a.Name = key
	a.AnimationId = id
	animCache[key] = a
	return a
end

-- ─── petits outils ───
local function partsOf(root)
	local out = {}
	if not root then return out end
	if root:IsA("BasePart") then table.insert(out, root) end
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then table.insert(out, d) end
	end
	return out
end
-- masque / réaffiche une pièce (chargeur) sans toucher à LocalTransparencyModifier (le contrôleur s'en sert)
local function setHidden(root, hidden)
	for _, p in ipairs(partsOf(root)) do
		if hidden then
			if p:GetAttribute("GA_T") == nil then p:SetAttribute("GA_T", p.Transparency) end
			p.Transparency = 1
		else
			local t = p:GetAttribute("GA_T")
			if t ~= nil then p.Transparency = t; p:SetAttribute("GA_T", nil) end
		end
	end
end
local function bankSound(path)
	local node = RS:FindFirstChild("WeaponSounds")
	for part in string.gmatch(path, "[^/]+") do node = node and node:FindFirstChild(part) end
	return (node and node:IsA("Sound")) and node or nil
end
-- son joué localement, attaché à une pièce (suit l'arme)
function GA.PlaySound(set, marker, host)
	local S = Config.SoundOf(set, marker)
	if not S or not host or not host.Parent then return end
	local s
	if S.Id then
		s = Instance.new("Sound"); s.SoundId = S.Id
	else
		local src = S.Path and bankSound(S.Path)
		if not src then return end
		s = src:Clone()
	end
	s.Name = "GA_" .. marker
	s.Looped = false
	s.Volume = S.Volume or 0.5
	local r = S.Random or 0.04
	s.PlaybackSpeed = (S.Speed or 1) * (1 + (math.random() * 2 - 1) * r)
	s.RollOffMaxDistance = S.MaxDist or 90
	s.Parent = host
	s:Play()
	task.delay(math.max(1, (s.TimeLength > 0 and s.TimeLength or 2) / math.max(0.2, s.PlaybackSpeed) + 0.3), function()
		if s then s:Destroy() end
	end)
end

-- la pièce mobile « Mag » : la racine tenue par le Motor6D « Mag » du Handle
-- (jamais une pièce du décor qui porterait le même nom)
local function magOf(tool)
	local h = tool and tool:FindFirstChild("Handle")
	local m = h and h:FindFirstChild("Mag")
	return (m and m:IsA("Motor6D")) and m.Part1 or nil
end

-- repères communs aux deux vues : chargeur caché / lâché
local function onMarker(set, marker, gunModel, magPiece, dropOwner)
	if marker == "MagDrop" then
		if magPiece and dropOwner and FX2 and FX2.Drop then
			-- on lâche la (les) pièce(s) visible(s) du chargeur, pas la racine invisible
			for _, p in ipairs(partsOf(magPiece)) do
				if p:IsA("BasePart") and p.Transparency < 1 then
					pcall(FX2.Drop, p, p.CFrame, Vector3.new(0, -2, 0) + p.CFrame.UpVector * -1.5)
				end
			end
		end
		if magPiece then setHidden(magPiece, true) end
	elseif marker == "MagShow" or marker == "MagIn" then
		if magPiece then setHidden(magPiece, false) end
	end
end

-- ════════════════════════════════════════════════════════════════════
-- OBSERVATEUR (autres joueurs) : sons + chargeur des pistes « TP » qu'on voit
-- jouer sur LEUR personnage. Lancé une fois par client (GunAnimObserver).
-- ════════════════════════════════════════════════════════════════════
local observed = setmetatable({}, { __mode = "k" })
local function watchAnimator(animator, char)
	if observed[animator] then return end
	observed[animator] = true
	animator.AnimationPlayed:Connect(function(track)
		local set, rig = Config.SetOfAnimation(track.Animation and track.Animation.AnimationId)
		if not set or rig ~= "TP" then return end
		local tool = char:FindFirstChildOfClass("Tool")
		local handle = tool and tool:FindFirstChild("Handle")
		local mag = magOf(tool)
		for _, m in ipairs(Config.MarkerNames) do
			track:GetMarkerReachedSignal(m):Connect(function()
				GA.PlaySound(set, m, handle)
				onMarker(set, m, tool, mag, true)
			end)
		end
		track.Stopped:Connect(function() if mag then setHidden(mag, false) end end)
	end)
end
function GA.StartObserver()
	if GA._observing then return end
	GA._observing = true
	local me = Players.LocalPlayer
	local function hookChar(plr, char)
		if plr == me then return end   -- toi : géré par ton propre GunAnimator
		local hum = char:WaitForChild("Humanoid", 10)
		local an = hum and hum:WaitForChild("Animator", 10)
		if an then watchAnimator(an, char) end
	end
	local function hookPlr(plr)
		if plr.Character then task.spawn(hookChar, plr, plr.Character) end
		plr.CharacterAdded:Connect(function(c) hookChar(plr, c) end)
	end
	for _, p in ipairs(Players:GetPlayers()) do hookPlr(p) end
	Players.PlayerAdded:Connect(hookPlr)
end

-- ════════════════════════════════════════════════════════════════════
-- ANIMATEUR D'UNE ARME (créé par le WeaponController à l'équipement)
--   ctx = { cfg, aiming(), lockAim(), ammo(), reloading(), inspecting(), fp() }
-- ════════════════════════════════════════════════════════════════════
function GA.new(tool, ctx)
	local set = tool:GetAttribute("GunAnimSet")
	if not set or not Config.Enabled(set) then return nil end
	if not GA.Anim(set, "FP", "Idle") or not GA.Anim(set, "TP", "Idle") then
		warn("[GunAnimator] " .. tool.Name .. " : animations introuvables (Ids non publiés et pas dans Studio)")
		return nil
	end
	local G = Config.Guns[set] or {}
	local self = {
		set = set, tool = tool, ctx = ctx,
		tp = {}, fp = {}, vm = nil,
		action = nil,           -- { name, t0, speed }
		aim = false, aimAlpha = 0,
		boltOpen = false,
		conns = {},
		shake = 0,
		stepName = "GunAnim_" .. tool.Name .. "_" .. tostring(math.random(1, 1e9)),
	}
	local realMag = function() return magOf(tool) end

	-- charge une piste sur un Animator + branche ses repères
	local function load(rig, animator, name, view)
		local a = GA.Anim(set, rig, name)
		if not a or not animator then return nil end
		local ok, tr = pcall(animator.LoadAnimation, animator, a)
		if not ok or not tr then return nil end
		local markers = Config.MarkersOf(set, rig .. "_" .. name)
		for _, m in ipairs(markers) do
			tr:GetMarkerReachedSignal(m):Connect(function()
				-- le son ne joue qu'UNE fois : sur la vue qu'on voit (1re si viewmodel visible)
				local fpVisible = self.vm and self.vm.model.Parent ~= nil and ctx.fp()
				if (view == "FP") == (fpVisible and true or false) then
					local host = (view == "FP" and self.vm and self.vm.handle) or tool:FindFirstChild("Handle")
					GA.PlaySound(set, m, host)
				end
				local magP = (view == "FP") and (self.vm and self.vm.mag) or realMag()
				onMarker(set, m, nil, magP, (view == "FP") == (fpVisible and true or false))
				if m == "BoltRelease" or m == "ChargeRelease" then self.setBolt(false) end
			end)
		end
		return tr
	end
	local function loadAll(rig, animator, store, view)
		for _, n in ipairs(Config.AnimNames[rig]) do store[n] = load(rig, animator, n, view) end
	end

	-- 🔩 culasse ouverte après le dernier coup (Honey Badger) : décalage du C0 de la pièce
	function self.setBolt(open)
		self.boltOpen = open
		local travel = G.BoltTravel
		if not travel then return end
		local function apply(model)
			if not model then return end
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("Motor6D") and d.Part1 and d.Part1.Name == "Bolt" then
					local base = d:GetAttribute("GA_C0") or d.C0
					d:SetAttribute("GA_C0", base)
					d.C0 = open and (base * CFrame.new(0, 0, travel)) or base
				end
			end
		end
		apply(tool)
		if self.vm then apply(self.vm.model) end
	end

	-- ── actions (joue la même chose en 1re ET 3e personne) ──
	local function stopAction(fade)
		local a = self.action
		if not a then return end
		for _, st in ipairs({ self.fp, self.tp }) do
			local tr = st[a.name]; if tr and tr.IsPlaying then tr:Stop(fade or 0.12) end
		end
		self.action = nil
	end
	local function play(name, fade, speed, isAction, from)
		speed = speed or 1
		if isAction then stopAction(0.1); self.action = { name = name, t0 = os.clock() - (from or 0), speed = speed } end
		for _, st in ipairs({ self.fp, self.tp }) do
			local tr = st[name]
			if tr then
				tr:Play(fade or 0.08, 1, speed)
				if from and from > 0 then tr.TimePosition = math.min(from, math.max(0, tr.Length - 0.02)) end
			end
		end
	end
	self.play = play

	-- ═══ appelé par le WeaponController ═══
	function self.equipped(char, hum)
		self.char, self.hum = char, hum
		local an = hum and hum:FindFirstChildOfClass("Animator")
		if not an and hum then an = Instance.new("Animator"); an.Parent = hum end
		for _, tr in pairs(self.tp) do pcall(function() tr:Stop(0) end) end
		self.tp = {}
		loadAll("TP", an, self.tp, "TP")
		if self.tp.Idle then self.tp.Idle:Play(0.1) end
		if self.tp.Walk then self.tp.Walk:Play(0.1, 0.01) end
		-- [NewGunsAnim v3] la culasse est armée à CHAQUE sortie de l'arme (plus seulement la 1re fois)
		play("EquipFirst", 0.05, 1, true)
		if (ctx.ammo and ctx.ammo() or 1) <= 0 then self.setBolt(true) end
		RunService:BindToRenderStep(self.stepName, Enum.RenderPriority.Camera.Value + 3, function(dt) self.step(dt) end)
	end
	function self.unequipped()
		pcall(function() RunService:UnbindFromRenderStep(self.stepName) end)
		stopAction(0)
		for _, st in ipairs({ self.fp, self.tp }) do
			for _, tr in pairs(st) do pcall(function() tr:Stop(0.1) end) end
		end
		self.tp, self.fp = {}, {}
		local m = realMag(); if m then setHidden(m, false) end
		self.vm = nil
	end
	function self.fire()
		local name = (ctx.aiming() or (ctx.lockAim and ctx.lockAim())) and "FireADS" or "FireHip"
		for _, st in ipairs({ self.fp, self.tp }) do
			local tr = st[name]; if tr then tr:Play(0.02, 1, 1) end
		end
		-- [NewGunsAnim v3] tirer coupe l'inspection ET la clanche de sortie (fondu court = fluide)
		local an = self.action and self.action.name
		if an == "Inspect" or an == "EquipFirst" or an == "Equip" then stopAction(0.15) end
		if (ctx.ammo and ctx.ammo() or 1) <= 0 then self.setBolt(true) end
		if G.Shake then self.shake = 1 end
	end
	function self.dry() play("DryFire", 0.05, 1, false) end
	function self.reload(empty)
		if self.boltOpen then self.setBolt(false) end   -- la piste « à vide » ouvre elle-même la culasse
		play(empty and "ReloadEmpty" or "ReloadTac", 0.1, 1, true)
	end
	function self.inspect() play("Inspect", 0.15, 1, true) end
	-- [NewGunsAnim v3] clanche entre deux tirs (Barrett) : lancée par le contrôleur (Equip.Cock.AfterShot)
	-- T = durée voulue du geste → l'animation est accélérée / ralentie pour durer exactement T
	function self.cycle(T)
		local tr = self.fp.Cycle or self.tp.Cycle
		if not tr then return end
		local L = (tr.Length > 0 and tr.Length) or (Config.Durations[set] and Config.Durations[set].Cycle) or 1.2
		play("Cycle", 0.12, L / math.max(0.1, T or L), true)
	end

	-- ═══ viewmodel 1re personne construit / reconstruit ═══
	function self.fpBuilt(model, root, handle, cfg)
		if not model or not root or not handle then return end
		local R, L = model:FindFirstChild("Right Arm"), model:FindFirstChild("Left Arm")
		if not R or not L then return end
		-- les soudures du contrôleur → Motor6D aux mêmes repères que l'animation
		for _, d in ipairs(root:GetChildren()) do
			if d:IsA("Weld") and (d.Part1 == R or d.Part1 == L) then d:Destroy() end
		end
		for _, d in ipairs(R:GetChildren()) do
			if d:IsA("Weld") and d.Part1 == handle then d:Destroy() end
		end
		local function motor(name, p0, p1, c0, c1)
			local m = Instance.new("Motor6D"); m.Name = name; m.Part0 = p0; m.Part1 = p1
			m.C0 = c0; m.C1 = c1; m.Parent = p0
			return m
		end
		motor("RightArmMotor", root, R, CFrame.new(), Config.BR)
		motor("LeftArmMotor", root, L, CFrame.new(), Config.BL)
		motor("HandleMotor", R, handle, Config.FP_GW, CFrame.new())
		local hum = model:FindFirstChildOfClass("Humanoid") or Instance.new("Humanoid", model)
		local an = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
		local mag = nil
		for _, d in ipairs(handle:GetChildren()) do
			if d:IsA("Motor6D") and d.Part1 and d.Part1.Name == "Mag" then mag = d.Part1 end
		end
		-- repère d'œil (posé à la fabrication : SightX/Y/Z + SightBack) → visée alignée au centre
		local sx, sy, sz = tool:GetAttribute("SightX"), tool:GetAttribute("SightY"), tool:GetAttribute("SightZ")
		self.vm = { model = model, root = root, handle = handle, mag = mag,
			hipOff = (cfg and cfg.Viewmodel and cfg.Viewmodel.Offset) or CFrame.new(0, -1.5, 0),
			sight = (sx and sy and sz) and CFrame.new(sx, sy, sz) or nil,
			back = tool:GetAttribute("SightBack") or 0.25 }
		self.fp = {}
		loadAll("FP", an, self.fp, "FP")
		if self.fp.Idle then self.fp.Idle:Play(0) end
		if self.fp.Walk then self.fp.Walk:Play(0, 0.01) end
		-- reprend l'action en cours au bon moment (viewmodel reconstruit en plein geste)
		local a = self.action
		if a then
			local tr = self.fp[a.name]
			local t = (os.clock() - a.t0) * a.speed
			if tr and t < tr.Length then tr:Play(0, 1, a.speed); tr.TimePosition = t end
		end
		if self.aim and self.fp.ADSIn then self.fp.ADSIn:Play(0); self.fp.ADSIn.TimePosition = math.max(0, self.fp.ADSIn.Length - 0.02); self.fp.ADSIn:AdjustSpeed(0) end
		if self.boltOpen then self.setBolt(true) end
		-- 🔴 point rouge (Mk47) : apparaît en visée
		if G.Dot then
			local dot = Instance.new("Part")
			dot.Name = "GA_RedDot"; dot.Shape = Enum.PartType.Ball
			-- ~0,8° à l'écran : le point est posé SUR le repère d'œil, à « SightBack » de la caméra
			local ds = math.max(0.003, (self.vm.back or 0.25) * 0.014)
			dot.Size = Vector3.new(ds, ds, ds); dot.Material = Enum.Material.Neon
			dot.Color = Color3.fromRGB(255, 40, 40); dot.CanCollide = false; dot.CanQuery = false
			dot.CanTouch = false; dot.Massless = true; dot.CastShadow = false; dot.Transparency = 1
			local w = Instance.new("Weld"); w.Part0 = handle; w.Part1 = dot; w.C0 = CFrame.new(G.Dot)
			w.Parent = dot; dot.Parent = model
			self.vm.dot = dot
		end
	end

	-- ═══ chaque image (après le contrôleur) ═══
	function self.step(dt)
		local hrp = self.char and self.char:FindFirstChild("HumanoidRootPart")
		local v = hrp and hrp.AssemblyLinearVelocity or Vector3.zero
		local speed = Vector3.new(v.X, 0, v.Z).Magnitude
		local aimingFP = ctx.aiming()
		local aimingAny = aimingFP or (ctx.lockAim and ctx.lockAim()) or false
		local busy = self.action ~= nil
		-- fin d'action (la piste s'arrête seule) / action annulée par le contrôleur
		local a = self.action
		if a then
			local tr = self.tp[a.name] or self.fp[a.name]
			local len = (tr and tr.Length > 0 and tr.Length) or (Config.Durations[set] and Config.Durations[set][a.name]) or 1
			local done = (os.clock() - a.t0) * a.speed >= len + 0.05
			if a.name == "Inspect" and not ctx.inspecting() and os.clock() - a.t0 > 0.2 then
				stopAction(0.15); done = false
			elseif (a.name == "ReloadTac" or a.name == "ReloadEmpty") and not ctx.reloading() and os.clock() - a.t0 > 0.3 then
				if (os.clock() - a.t0) * a.speed < len - 0.4 then
					stopAction(0.15)   -- rechargement interrompu (tir après refill, mort…)
					local m = realMag(); if m then setHidden(m, false) end
					if self.vm and self.vm.mag then setHidden(self.vm.mag, false) end
				end
			end
			if done then self.action = nil end
		end
		-- 🎯 visée
		if aimingAny ~= self.aim then
			self.aim = aimingAny
			for _, st in ipairs({ self.fp, self.tp }) do
				if st.ADSIn and st.ADSOut then
					if aimingAny then st.ADSOut:Stop(0.05); st.ADSIn:Play(0.06, 1, 1)
					else st.ADSIn:Stop(0.08); st.ADSOut:Play(0.06, 1, 1) end
				end
			end
			if self.tp.AimIdle then
				if aimingAny then self.tp.AimIdle:Play(0.2) else self.tp.AimIdle:Stop(0.2) end
			end
		end
		-- ADSIn tenu à sa dernière image tant qu'on vise
		for _, st in ipairs({ self.fp, self.tp }) do
			local tr = st.ADSIn
			if tr and self.aim and tr.Length > 0 then
				if not tr.IsPlaying then   -- image trop lente : la piste a fini avant d'être figée
					tr:Play(0.05, 1, 0); tr.TimePosition = math.max(0, tr.Length - 0.01)
				elseif tr.Speed > 0 and tr.TimePosition >= tr.Length * 0.9 then
					tr:AdjustSpeed(0); tr.TimePosition = math.max(0, tr.Length - 0.01)
				end
			end
		end
		-- 🚶 marche / sprint
		local sprint = speed > (Config.SprintSpeed or 19) and not aimingAny and not busy
		local walkW = math.clamp(speed / 16, 0, 1) * (aimingAny and 0.25 or 1) * (sprint and 0 or 1)
		for _, st in ipairs({ self.fp, self.tp }) do
			if st.Walk then st.Walk:AdjustWeight(math.max(0.01, walkW), 0.15); st.Walk:AdjustSpeed(math.clamp(speed / 14, 0.6, 1.4)) end
			if st.Sprint then
				if sprint and not st.Sprint.IsPlaying then st.Sprint:Play(0.2)
				elseif not sprint and st.Sprint.IsPlaying then st.Sprint:Stop(0.2) end
			end
		end
		-- 💥 secousse caméra (Barrett) : oscillation qui retombe vite (moyenne nulle → ne décale pas la visée)
		local cam = workspace.CurrentCamera
		if self.shake > 0.001 and cam and ctx.fp() then
			self.shakeT = (self.shakeT or 0) + dt
			local s = self.shake * (G.Shake or 0)
			local t = self.shakeT * 38
			cam.CFrame = cam.CFrame * CFrame.Angles(math.rad(s * 0.5 * math.sin(t)), math.rad(s * 0.25 * math.sin(t * 1.7)),
				math.rad(s * 0.6 * math.sin(t * 1.3)))
			self.shake = self.shake * math.exp(-dt * (G.ShakeDecay or 12))
		else
			self.shake, self.shakeT = 0, 0
		end
		-- 1re personne : racine du viewmodel = caméra × décalage (l'animation fait le reste)
		self.aimAlpha = self.aimAlpha + ((aimingFP and 1 or 0) - self.aimAlpha) * math.clamp(dt * 14, 0, 1)
		local vm = self.vm
		if vm and vm.root and vm.root.Parent and cam and vm.model.Parent == cam then
			local off = vm.hipOff
			if vm.sight and self.aimAlpha > 0.001 and vm.handle.Parent then
				-- 🎯 visée : le repère d'œil de l'arme vient se poser devant la caméra, orientation
				-- comprise. On suit la pose animée LISSÉE : les petits coups (tir, respiration)
				-- restent visibles, mais l'arme reste centrée.
				local rel = vm.root.CFrame:ToObjectSpace(vm.handle.CFrame) * vm.sight
				vm.sightRef = vm.sightRef and vm.sightRef:Lerp(rel, math.clamp(dt * 6, 0, 1)) or rel
				local ads = CFrame.new(0, 0, -vm.back) * vm.sightRef:Inverse()
				local k = self.aimAlpha * self.aimAlpha * (3 - 2 * self.aimAlpha)
				off = vm.hipOff:Lerp(ads, k)
			else
				vm.sightRef = nil
			end
			vm.root.CFrame = cam.CFrame * off
			if vm.dot then vm.dot.Transparency = 1 - math.clamp((self.aimAlpha - 0.55) / 0.4, 0, 1) end
		end
	end
	return self
end

return GA
