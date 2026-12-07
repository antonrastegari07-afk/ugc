-- 🖱️ CursorFreeUI — fenêtre ouverte en mode LOCK → curseur libre ; fermée → lock comme avant   [Fixes122]
-- LocalScript (StarterPlayer ▸ StarterPlayerScripts). 100 % LOCAL.
--
-- [Fixes122] v2 FIABLE : plus aucune détection « automatique » (la v121 prenait parfois un élément du HUD
--   pour une fenêtre → la souris ne se lockait plus). Seules les fenêtres de la liste WINDOWS comptent.
--
-- Quand tu es en mode lock (PC, en arène ou arme en main) et qu'une de ces fenêtres est ouverte :
-- le curseur réapparaît et se débloque, la souris ne tourne plus la caméra, un clic ne tire pas.
-- Fenêtre fermée → le lock reprend tout seul, sans saut de caméra.
-- 👉 Ajouter une fenêtre : { gui = "NomDeLaScreenGui" }  (+ frame = "NomDuCadre" si la ScreenGui
--    reste active et que c'est un cadre dedans qui s'affiche / se cache).
-- ⚡ 0 boucle quand rien n'est ouvert (uniquement des événements sur ces 4 interfaces).

local ENABLED = true
local WINDOWS = {
	{ gui = "MapVoteGui" },                     -- 🗳️ vote de la map PvP
	{ gui = "Servers", frame = "ShopFrame" },   -- 🌐 server hop (liste des serveurs)
	{ gui = "KillTopShowcaseUI" },              -- 🏆 Mk47 « How to unlock » (top 100 kills)
	{ gui = "EmptyArenaPrompt" },               -- 👥 proposition de rejoindre un serveur (le tien est vide)
}
if not ENABLED then return end

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local Shared
do
	local ok, r = pcall(function()
		return require(ReplicatedStorage:WaitForChild("WeaponSystem"):WaitForChild("WeaponSharedState"))
	end)
	if ok then Shared = r end
end
if not Shared then warn("[CursorFreeUI] WeaponSharedState introuvable") return end

local byName = {}
for _, w in ipairs(WINDOWS) do byName[w.gui] = w end

local function pcMouse()
	return UserInputService.MouseEnabled and not (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled)
end
local function lockActive()
	if not pcMouse() or not Shared.IsThirdPersonLock() then return false end
	return LP:GetAttribute("InArena") == true or Shared.AnyEquipped()
end
local function isOpen(w)
	local g = PG:FindFirstChild(w.gui)
	if not (g and g:IsA("ScreenGui") and g.Enabled) then return false end
	if w.frame then
		local f = g:FindFirstChild(w.frame, true)
		return f ~= nil and f:IsA("GuiObject") and f.Visible
	end
	return true
end
local function anyOpen()
	for _, w in ipairs(WINDOWS) do if isOpen(w) then return true end end
	return false
end

-- boucle SEULEMENT pendant qu'une fenêtre est ouverte (garde le curseur libre)
local BIND = "CursorFreeUI"
local freeOn = false
local function keepFree()
	if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
	if not UserInputService.MouseIconEnabled then UserInputService.MouseIconEnabled = true end
end
local function apply()
	local want = lockActive() and anyOpen()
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
local function soon() task.defer(apply) end

-- 👀 événements sur les 4 interfaces seulement
local hooked = setmetatable({}, { __mode = "k" })
local function hookGui(g)
	local w = byName[g.Name]
	if not w or not g:IsA("ScreenGui") or hooked[g] then return end
	hooked[g] = true
	g:GetPropertyChangedSignal("Enabled"):Connect(soon)
	if w.frame then
		local function hookFrame(f)
			if f.Name == w.frame and f:IsA("GuiObject") and not hooked[f] then
				hooked[f] = true
				f:GetPropertyChangedSignal("Visible"):Connect(soon)
			end
		end
		for _, d in ipairs(g:GetDescendants()) do hookFrame(d) end
		g.DescendantAdded:Connect(function(d) hookFrame(d); if d.Name == w.frame then soon() end end)
	end
	soon()
end
for _, g in ipairs(PG:GetChildren()) do hookGui(g) end
PG.ChildAdded:Connect(hookGui)
PG.ChildRemoved:Connect(function(g) if byName[g.Name] then soon() end end)

-- le mode change pendant qu'une fenêtre est ouverte (B, arène, arme sortie / rangée, respawn)
LP.AttributeChanged:Connect(function(a) if a ~= "UICursorFree" then soon() end end)
local function hookChar(char)
	char.ChildAdded:Connect(function(c) if c:IsA("Tool") then soon() end end)
	char.ChildRemoved:Connect(function(c) if c:IsA("Tool") then soon() end end)
end
if LP.Character then hookChar(LP.Character) end
LP.CharacterAdded:Connect(function(char) hookChar(char); soon() end)
-- sécurité : au démarrage, jamais d'état « libre » resté collé
LP:SetAttribute("UICursorFree", nil)
apply()
