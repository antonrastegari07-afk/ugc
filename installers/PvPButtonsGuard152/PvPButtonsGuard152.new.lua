-- [PvPButtonsGuard152] 🧹 GARDE-FOU : plus jamais de boutons PvP / d'arme qui restent à l'écran
--   Cause : quand on sort du PvP, le serveur range puis détruit les armes. Selon l'ordre d'arrivée
--   (arme rangée pendant qu'une autre s'équipait, sortie pendant la mort, connexion lente…), le
--   nettoyage du script de l'arme pouvait ne pas passer → boutons de tir / visée / recharge restés.
--   Ici : quelques vérifications APRÈS chaque événement utile (sortie d'arène, arme rangée, nouvel
--   écran d'arme créé, respawn). Si AUCUNE arme n'est tenue en main, les écrans d'arme sont retirés.
--   Une arme tenue en main → on ne touche à rien. Aucune boucle permanente.
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local PG = player:WaitForChild("PlayerGui")

-- écrans qui n'existent QUE pendant qu'une arme est en main (créés par le script des armes)
local WEAPON_GUIS = {
	MobileFireGui = true, MobileReloadGui = true, MobileViewGui = true, MobileCursorGui = true,
	ChargeBarGui = true, MobileAimGui = true, MobileInspectGui = true,
}

local function holdingWeapon()
	local char = player.Character
	if not char then return false end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end
	for _, t in ipairs(char:GetChildren()) do
		if t:IsA("Tool") and t:FindFirstChild("Receiver") then return true end
	end
	return false
end

local function purge()
	if holdingWeapon() then return end
	for _, g in ipairs(PG:GetChildren()) do
		if WEAPON_GUIS[g.Name] or (g:IsA("ScreenGui") and g:GetAttribute("WeaponHud") == true) then
			g:Destroy()
		end
	end
end

-- plusieurs passages espacés : couvre les arrivées tardives (réseau lent)
local token = 0
local function schedule()
	token += 1
	local my = token
	for _, d in ipairs({ 0.4, 1.5, 4 }) do
		task.delay(d, function() if my == token or d == 4 then purge() end end)
	end
end

player:GetAttributeChangedSignal("InArena"):Connect(function()
	if player:GetAttribute("InArena") ~= true then schedule() end
end)

local function hookChar(char)
	char.ChildRemoved:Connect(function(ch)
		if ch:IsA("Tool") then schedule() end
	end)
	schedule()
end
if player.Character then hookChar(player.Character) end
player.CharacterAdded:Connect(hookChar)

-- un écran d'arme qui apparaît alors qu'aucune arme n'est en main (création en retard)
PG.ChildAdded:Connect(function(g)
	if WEAPON_GUIS[g.Name] then task.delay(0.6, purge) end
end)
