--[[
	🪂 JETPACK SAFETY  [JetSafe v1]   (LocalScript, StarterPlayerScripts)

	Le bug : quand le jetpack est retiré d'un coup (bouton TP PvP, mise de côté
	des outils, prêt expiré…), le script du jetpack est coupé AVANT d'avoir pu
	faire son « déséquiper ». Les forces de vol (LinearVelocity / AlignOrientation)
	restent alors sur le joueur → il continue de voler SANS jetpack, et
	l'anticheat le signale.

	Ce script, lui, n'est jamais retiré. Il regarde (4 fois par seconde, plus
	juste après qu'un outil quitte le perso) s'il reste des forces de vol du
	jetpack alors qu'AUCUN jetpack n'est en main. Si oui, il fait le ménage que
	le jetpack aurait dû faire : forces retirées, rotation normale, FOV, UI du
	jetpack, bouton saut mobile, son de boucle coupé pour les autres.

	Il ne fait RIEN tant que le jetpack est en main : le vol normal n'est pas touché.
	Retirable : supprime ce script (ou désinstalle JetpackSafety).
]]

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local JET_SCRIPT = "jetpack gestion"
local UI_NAMES = { JetpackUI = true, JetpackBoostGui = true, WindLinesGui = true }

local function jetpackInHand(char)
	for _, c in ipairs(char:GetChildren()) do
		if c:IsA("Tool") and c:FindFirstChild(JET_SCRIPT) then return true end
	end
	return false
end

local function check()
	local char = player.Character
	if not char or jetpackInHand(char) then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	local cleaned = false

	-- 1) forces de vol orphelines
	local att = root and root:FindFirstChild("JetpackAttachment")
	if att then
		for _, c in ipairs(root:GetChildren()) do
			if (c:IsA("LinearVelocity") or c:IsA("AlignOrientation")) and c.Attachment0 == att then
				c:Destroy()
			end
		end
		att:Destroy()
		if hum then hum.AutoRotate = true end
		local ev1 = ReplicatedStorage:FindFirstChild("BoostSoundEvent")
		if ev1 then ev1:FireServer("BoostLoopStop") end
		local ev2 = ReplicatedStorage:FindFirstChild("JetpackFlameEvent")
		if ev2 then ev2:FireServer(false) end
		cleaned = true
	end

	-- 2) FOV bloqué par le jetpack
	if char:GetAttribute("JetpackFOV") then
		char:SetAttribute("JetpackFOV", nil)
		local cam = workspace.CurrentCamera
		if cam then cam.FieldOfView = cam:GetAttribute("UIFocusNormalFOV") or 70 end
		cleaned = true
	end

	-- 3) UI du jetpack restée à l'écran (+ bouton saut mobile caché par elle)
	local pg = player:FindFirstChildOfClass("PlayerGui")
	if pg then
		local hadUi = false
		for _, g in ipairs(pg:GetChildren()) do
			if UI_NAMES[g.Name] then g:Destroy(); hadUi = true end
		end
		if hadUi then
			local tg = pg:FindFirstChild("TouchGui")
			local f = tg and tg:FindFirstChild("TouchControlFrame")
			local jb = f and f:FindFirstChild("JumpButton")
			if jb then jb.Visible = true end
			cleaned = true
		end
	end

	if cleaned then
		warn("[JetpackSafety] jetpack retiré sans nettoyage → vol coupé proprement")
	end
end

-- juste après qu'un outil quitte le perso (on laisse au jetpack le temps de
-- faire son propre nettoyage d'abord : il passe toujours en premier)
local function watchChar(char)
	char.ChildRemoved:Connect(function(c)
		if c:IsA("Tool") then task.delay(0.2, check) end
	end)
end
if player.Character then watchChar(player.Character) end
player.CharacterAdded:Connect(watchChar)

-- filet de sécurité : 4 fois par seconde (très léger : 2-3 FindFirstChild)
local acc = 0
RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < 0.25 then return end
	acc = 0
	check()
end)
