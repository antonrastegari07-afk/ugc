--  🎬 [BanReplay v1] Envoi de la caméra pour le replay anti-triche.
--  📍 LocalScript dans StarterPlayer ▸ StarterPlayerScripts (créé par l'installeur)
--  N'envoie RIEN tant que le serveur n'enregistre pas CE joueur (attribut ReplayRec),
--  c'est-à-dire seulement pour un joueur proche d'une sanction. 10 envois / s, ~40 octets.
local Players    = game:GetService("Players")
local RS         = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local ev = RS:WaitForChild("ReplayCamStream", 60)
if not ev then return end

local running = false
local function loop()
	if running then return end
	running = true
	while player:GetAttribute("ReplayRec") == true do
		local cam = workspace.CurrentCamera
		if cam then pcall(function() ev:FireServer(cam.CFrame, cam.FieldOfView) end) end
		task.wait(0.1)
	end
	running = false
end
player:GetAttributeChangedSignal("ReplayRec"):Connect(function()
	if player:GetAttribute("ReplayRec") == true then task.spawn(loop) end
end)
if player:GetAttribute("ReplayRec") == true then task.spawn(loop) end
