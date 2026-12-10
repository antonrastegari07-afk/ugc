-- [PlayerCount152] 💤 « AFK » pour le compteur de joueurs de l'admin panel.
--   Le client dit seulement au serveur quand il DEVIENT AFK (2 min sans rien toucher) et quand il
--   REVIENT (premier toucher / touche / mouvement de souris). Aucun autre envoi, aucune boucle par frame :
--   un seul minuteur, reprogrammé à l'heure exacte où le joueur deviendrait AFK.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local IDLE_AFTER = 120
local event = ReplicatedStorage:WaitForChild("PresenceIdle", 30)
if not event then return end

local lastInput = os.clock()
local idle = false
local armed = false

local check
check = function()
	armed = false
	local left = IDLE_AFTER - (os.clock() - lastInput)
	if left > 0.5 then
		armed = true
		task.delay(left, check)
		return
	end
	if not idle then
		idle = true
		event:FireServer(true)
	end
end

local function onInput()
	lastInput = os.clock()
	if idle then
		idle = false
		event:FireServer(false)
	end
	if not armed then
		armed = true
		task.delay(IDLE_AFTER, check)
	end
end

UserInputService.InputBegan:Connect(onInput)
UserInputService.InputChanged:Connect(function(input)
	-- mouvement de souris / stick / molette = le joueur est là (pas les petits capteurs du téléphone)
	local t = input.UserInputType
	if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.MouseWheel
		or t == Enum.UserInputType.Gamepad1 or t == Enum.UserInputType.Touch then
		lastInput = os.clock()
		if idle then onInput() end
	end
end)
armed = true
task.delay(IDLE_AFTER, check)
