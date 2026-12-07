-- 🖱️ CursorFreeUI — fenêtre ouverte en mode LOCK → curseur libre ; fermée → lock comme avant   [Fixes121]
-- LocalScript (StarterPlayer ▸ StarterPlayerScripts). 100 % LOCAL.
--
-- Quand tu es en mode lock (arène / arme en main, PC) et qu'une FENÊTRE s'ouvre (Settings, shop,
-- streak, « How to unlock », quêtes…), le curseur réapparaît et n'est plus bloqué au centre. Pendant ce
-- temps la souris ne tourne plus la caméra et un clic ne tire pas. Fenêtre fermée → tout reprend.
--
-- « Fenêtre » = un cadre qui DEVIENT visible (jamais ceux déjà affichés au départ, donc jamais le HUD),
-- assez grand (MIN_W × MIN_H de l'écran), avec un fond visible et au moins un bouton / champ texte.
-- 👉 Forcer : attribut  CursorFree = true  sur un cadre (toujours une fenêtre)
--    Exclure : attribut CursorFree = false sur un cadre ou sa ScreenGui, ou son nom dans IGNORE_GUIS.
-- ⚡ Optimisé : 0 boucle quand rien n'est ouvert (que des événements « Visible » sur 3 niveaux max) ;
--    la petite boucle qui garde le curseur libre n'existe QUE pendant qu'une fenêtre est ouverte.

local ENABLED     = true
local MIN_W, MIN_H = 0.22, 0.22     -- taille mini d'une fenêtre (fraction de l'écran)
local DEPTH       = 3               -- niveaux surveillés sous chaque ScreenGui
local IGNORE_GUIS = { TouchGui = true, Chat = true, BubbleChat = true, Freecam = true }
if not ENABLED then return end

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local Shared
task.spawn(function()
	local ok, r = pcall(function()
		return require(ReplicatedStorage:WaitForChild("WeaponSystem"):WaitForChild("WeaponSharedState"))
	end)
	if ok then Shared = r end
end)

local function pcMouse()
	return UserInputService.MouseEnabled and not (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled)
end
local function lockActive()
	if not (Shared and pcMouse()) then return false end
	if not Shared.IsThirdPersonLock() then return false end
	return LP:GetAttribute("InArena") == true or Shared.AnyEquipped()
end

local open = {}        -- [cadre] = true (fenêtres ouvertes)
local watched = setmetatable({}, { __mode = "k" })
local freeOn = false

local function screenOf(g)
	local x = g
	while x and not x:IsA("LayerCollector") do x = x.Parent end
	return x
end
local function effVisible(g)
	local x = g
	while x and not x:IsA("LayerCollector") do
		if x:IsA("GuiObject") and not x.Visible then return false end
		x = x.Parent
	end
	return x ~= nil and x:IsA("ScreenGui") and x.Enabled and x.Parent == PG
end
local function hasBg(g)
	if g:IsA("GuiObject") and g.BackgroundTransparency < 0.95 then return true end
	if (g:IsA("ImageLabel") or g:IsA("ImageButton")) and g.Image ~= "" and g.ImageTransparency < 0.95 then return true end
	return g:IsA("CanvasGroup") and g.GroupTransparency < 0.95
end
local function isWindow(g)
	if not (g.Parent and effVisible(g)) then return false end
	local force = g:GetAttribute("CursorFree")
	if force == false then return false end
	local sg = screenOf(g)
	if sg and (sg:GetAttribute("CursorFree") == false or sg:GetAttribute("WeaponHud")) then return false end
	if force == true then return true end
	local vs = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
	local s = g.AbsoluteSize
	if s.X < vs.X * MIN_W or s.Y < vs.Y * MIN_H then return false end
	if not hasBg(g) then return false end
	return g:FindFirstChildWhichIsA("GuiButton", true) ~= nil or g:FindFirstChildWhichIsA("TextBox", true) ~= nil
end

-- boucle SEULEMENT pendant qu'une fenêtre est ouverte (un autre script pourrait re-locker la souris)
local BIND = "CursorFreeUI"
local function keepFree()
	if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
	if not UserInputService.MouseIconEnabled then UserInputService.MouseIconEnabled = true end
end
local function apply()
	for g in pairs(open) do
		if not (g.Parent and effVisible(g)) then open[g] = nil end
	end
	local want = next(open) ~= nil and lockActive()
	if want == freeOn then return end
	freeOn = want
	LP:SetAttribute("UICursorFree", want or nil)
	if want then
		keepFree()
		RunService:BindToRenderStep(BIND, Enum.RenderPriority.Last.Value, keepFree)
	else
		RunService:UnbindFromRenderStep(BIND)
		-- les caméras (arme / arène) re-lockent la souris et recachent le curseur d'elles-mêmes
	end
end

local function check(g)
	if isWindow(g) then open[g] = true else open[g] = nil end
	apply()
end
local function onShown(g)
	check(g)
	-- fenêtre qui s'ouvre avec une animation de taille : on revérifie une fois
	if not open[g] then task.delay(0.25, function() if g.Parent then check(g) end end) end
end

local function watch(g, depth)
	if watched[g] or depth > DEPTH then return end
	if g:IsA("GuiObject") then
		watched[g] = true
		g:GetPropertyChangedSignal("Visible"):Connect(function()
			if g.Visible then onShown(g) elseif open[g] then open[g] = nil; apply() end
		end)
	end
	for _, c in ipairs(g:GetChildren()) do
		if c:IsA("GuiObject") then watch(c, depth + 1) end
	end
	g.ChildAdded:Connect(function(c)
		if c:IsA("GuiObject") then
			watch(c, depth + 1)
			if c.Visible and c:GetAttribute("CursorFree") == true then onShown(c) end
		end
	end)
end

local function watchScreen(sg)
	if not sg:IsA("ScreenGui") or IGNORE_GUIS[sg.Name] or watched[sg] then return end
	watched[sg] = true
	for _, c in ipairs(sg:GetChildren()) do
		if c:IsA("GuiObject") then watch(c, 1) end
	end
	sg.ChildAdded:Connect(function(c) if c:IsA("GuiObject") then watch(c, 1) end end)
	sg:GetPropertyChangedSignal("Enabled"):Connect(function()
		if sg.Enabled then
			for _, c in ipairs(sg:GetChildren()) do
				if c:IsA("GuiObject") and c.Visible then onShown(c) end
			end
		else
			apply()
		end
	end)
end
local spawnAt = os.clock()
for _, sg in ipairs(PG:GetChildren()) do watchScreen(sg) end
PG.ChildAdded:Connect(function(sg)
	watchScreen(sg)
	-- fenêtre créée à la demande (ScreenGui ajoutée déjà active) — pas celles du respawn (HUD)
	if sg:IsA("ScreenGui") and not IGNORE_GUIS[sg.Name] and os.clock() - spawnAt > 2 then
		task.defer(function()
			if sg.Parent and sg.Enabled then
				for _, c in ipairs(sg:GetChildren()) do
					if c:IsA("GuiObject") and c.Visible then onShown(c) end
				end
			end
		end)
	end
end)
PG.ChildRemoved:Connect(function() if next(open) then apply() end end)

-- le mode change pendant qu'une fenêtre est ouverte (B, entrée / sortie d'arène, arme rangée…)
LP:GetAttributeChangedSignal("InArena"):Connect(apply)
task.spawn(function()
	while not Shared do task.wait(0.5) end
	LP.AttributeChanged:Connect(function(a)
		if next(open) and a ~= "UICursorFree" then apply() end
	end)
	local function hookChar(char)
		char.ChildAdded:Connect(function(c) if next(open) and c:IsA("Tool") then apply() end end)
		char.ChildRemoved:Connect(function(c) if next(open) and c:IsA("Tool") then apply() end end)
	end
	if LP.Character then hookChar(LP.Character) end
	LP.CharacterAdded:Connect(function(char)
		spawnAt = os.clock()
		table.clear(open); apply()
		hookChar(char)
	end)
end)
