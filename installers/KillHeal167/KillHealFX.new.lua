--[[
	KillHealFX  (LocalScript)  — [KillHeal167]
	Emplacement : StarterPlayer > StarterPlayerScripts > KillHealFX

	Quand le SERVEUR te soigne après un kill (+75 PV), il envoie « KillHeal » sur CombatEvent.
	Ici : un contour vert discret autour de l'écran (≈0,7 s) + le son SoundService > KillHeal
	s'il existe (sinon rien, aucune erreur). Aucune boucle : tout part de l'événement.
	[KillHeal167] téléphone : l'effet couvre TOUT l'écran (encoche, coins arrondis, barre du bas) et
	chaque bord commence HORS de l'écran → on ne voit jamais une ligne coupée.
	Le client ne décide RIEN : il affiche seulement ce que le serveur a déjà fait.
]]
local Players          = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService     = game:GetService("SoundService")
local TweenService     = game:GetService("TweenService")

local player = Players.LocalPlayer
local FX = { gui = nil, edges = {}, tweens = {} }
local GREEN = Color3.fromRGB(70, 255, 120)
local PEAK = 0.55      -- transparence au plus fort (1 = invisible) → reste discret
local THICK = 0.11     -- épaisseur du contour (part de l'écran)
local OVER = 0.05      -- [KillHeal167] chaque bord dépasse de 5 % hors de l'écran (rien de coupé)

local function build()
	if FX.gui and FX.gui.Parent then return FX.gui end
	local pg = player:FindFirstChildOfClass("PlayerGui")
	if not pg then return nil end
	local gui = Instance.new("ScreenGui")
	gui.Name = "KillHealFX"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true
	gui.DisplayOrder = 8; gui.Enabled = false
	-- [KillHeal167] plein écran VRAI : sans ça, Roblox garde l'interface dans la « zone sûre » du téléphone
	--   (bande vide côté encoche / barre) → le contour s'arrêtait avant le bord, on voyait la coupure.
	pcall(function() gui.ScreenInsets = Enum.ScreenInsets.None end)
	pcall(function() gui.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None end)
	pcall(function() gui.ClipToDeviceSafeArea = false end)
	-- 4 bords : dégradé vert → transparent vers le centre. Chaque bord est plus long que l'écran et
	-- commence OVER hors de l'écran (partie cachée = pleine couleur) → aucun bord net visible.
	local T, TS = THICK + OVER, THICK * 0.6 + OVER
	local specs = {
		{ UDim2.fromScale(1 + 2 * OVER, T), UDim2.fromScale(-OVER, -OVER), 90, OVER / T },              -- haut
		{ UDim2.fromScale(1 + 2 * OVER, T), UDim2.fromScale(-OVER, 1 - THICK), -90, OVER / T },         -- bas
		{ UDim2.fromScale(TS, 1 + 2 * OVER), UDim2.fromScale(-OVER, -OVER), 0, OVER / TS },             -- gauche
		{ UDim2.fromScale(TS, 1 + 2 * OVER), UDim2.fromScale(1 - THICK * 0.6, -OVER), 180, OVER / TS }, -- droite
	}
	FX.edges = {}
	for _, s in ipairs(specs) do
		local f = Instance.new("Frame")
		f.Size = s[1]; f.Position = s[2]; f.BorderSizePixel = 0
		f.BackgroundColor3 = GREEN; f.BackgroundTransparency = 1; f.Active = false
		local g = Instance.new("UIGradient")
		g.Rotation = s[3]
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(s[4], 0), NumberSequenceKeypoint.new(1, 1) })
		g.Parent = f
		f.Parent = gui
		table.insert(FX.edges, f)
	end
	gui.Parent = pg
	FX.gui = gui
	return gui
end

local function show()
	local gui = build()
	if not gui then return end
	for _, t in ipairs(FX.tweens) do t:Cancel() end
	FX.tweens = {}
	gui.Enabled = true
	FX.token = (FX.token or 0) + 1
	local my = FX.token
	for _, f in ipairs(FX.edges) do
		f.BackgroundTransparency = 1
		local tIn = TweenService:Create(f, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = PEAK })
		local tOut = TweenService:Create(f, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
		tIn.Completed:Connect(function(st) if st == Enum.PlaybackState.Completed and FX.token == my then tOut:Play() end end)
		table.insert(FX.tweens, tIn); table.insert(FX.tweens, tOut)
		tIn:Play()
	end
	task.delay(0.8, function() if FX.token == my and FX.gui then FX.gui.Enabled = false end end)
	-- son choisi par toi : SoundService > KillHeal (Sound). Absent → silence.
	local snd = SoundService:FindFirstChild("KillHeal")
	if snd and snd:IsA("Sound") then pcall(function() SoundService:PlayLocalSound(snd) end) end
end

local remotes = ReplicatedStorage:WaitForChild("CombatRemotes", 30)
local ev = remotes and remotes:WaitForChild("CombatEvent", 30)
if ev then
	ev.OnClientEvent:Connect(function(kind)
		if kind == "KillHeal" then show() end
	end)
end
