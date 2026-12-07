-- 🔁 PvPRespawnHelper   [Fixes136]
-- LocalScript (StarterPlayer ▸ StarterPlayerScripts). 100 % LOCAL, 0 boucle (que des événements).
--
--  • ÉCRAN DE MORT : pose l'attribut « DeathScreen » sur TON joueur, de la mort jusqu'à la réapparition.
--    → l'inventaire (CustomBackpack) et les boutons PvP du mobile (MobilePvPButtons) se cachent
--      pendant ce temps, puis reviennent exactement comme avant.
--  • RÉAPPARITION EN PvP : tu réapparais avec EN MAIN l'arme que tu tenais en mourant.
--    Si tu ne l'as plus : la 1re arme de ton inventaire (ordre de la hotbar).
--    Ne fait rien si tu as déjà pris une arme toi-même, ni hors de l'arène.
--    (La bulle anti spawn-kill ne casse plus en équipant : elle casse quand tu TIRES ou 1 s après
--     avoir commencé à bouger — voir ServerScriptService ▸ « sheild respawn ».)
-- Aucun point, aucun achat, aucun envoi au serveur : on équipe juste une arme que tu possèdes déjà.

local ENABLED = true
if not ENABLED then return end

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local AUTO_EQUIP    = true   -- false = garde seulement l'écran de mort (pas d'arme en main au respawn)
local EQUIP_TIMEOUT = 5      -- s : attente max des armes après la réapparition
local SETTLE        = 0.3    -- s : laisse arriver toutes les armes avant de choisir

local held = nil             -- nom de l'arme en main
local deathTool = nil        -- nom de l'arme tenue au moment de la mort
local diedInArena = false    -- la prochaine apparition suit une mort en arène

-- une arme = un Tool du système d'armes (il a un « Receiver »)
local function isWeapon(t)
	return t ~= nil and t:IsA("Tool") and t:FindFirstChild("Receiver") ~= nil
end

local function setDeath(on)
	if (player:GetAttribute("DeathScreen") == true) ~= on then
		player:SetAttribute("DeathScreen", on or nil)
	end
end

local function pickTool(bp)
	if deathTool then
		local t = bp:FindFirstChild(deathTool)
		if t and t:IsA("Tool") then return t end
	end
	-- 1re arme dans l'ordre de la hotbar (case 1, 2, 3…)
	local cb = rawget(_G, "CustomBackpack")
	if type(cb) == "table" and type(cb.SlotTool) == "function" then
		for i = 1, 10 do
			local ok, t = pcall(cb.SlotTool, i)
			if ok and typeof(t) == "Instance" and isWeapon(t) and t.Parent == bp then return t end
		end
	end
	for _, t in ipairs(bp:GetChildren()) do
		if isWeapon(t) then return t end
	end
	return nil
end

local function autoEquip(char, hum)
	local bp = player:FindFirstChildOfClass("Backpack") or player:WaitForChild("Backpack", 5)
	if not bp then return end
	local done, queued = false, false
	local conn
	local function finish()
		done = true
		if conn then conn:Disconnect(); conn = nil end
	end
	local function try()
		if done then return end
		if player.Character ~= char or not char.Parent or hum.Health <= 0
			or player:GetAttribute("InArena") ~= true then finish() return end
		if char:FindFirstChildOfClass("Tool") then finish() return end   -- tu as déjà choisi une arme
		local t = pickTool(bp)
		if not t then return end                                        -- les armes ne sont pas encore là
		finish()
		pcall(function() hum:EquipTool(t) end)
	end
	local function soon()
		if queued or done then return end
		queued = true
		task.delay(SETTLE, function() queued = false; try() end)
	end
	conn = bp.ChildAdded:Connect(soon)
	soon()
	task.delay(EQUIP_TIMEOUT, finish)
end

local function onCharacter(char)
	setDeath(false)
	held = nil
	local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 10)
	if not hum or player.Character ~= char then return end
	local t0 = char:FindFirstChildOfClass("Tool")
	if t0 then held = t0.Name end
	char.ChildAdded:Connect(function(c)
		if c:IsA("Tool") then held = c.Name end
	end)
	char.ChildRemoved:Connect(function(c)
		-- rangée de son vivant → plus rien en main (à la mort, on garde le nom)
		if c:IsA("Tool") and c.Name == held and hum.Health > 0 and char.Parent then held = nil end
	end)
	hum.Died:Connect(function()
		deathTool = held
		diedInArena = player:GetAttribute("InArena") == true
		setDeath(true)
	end)
	if AUTO_EQUIP and diedInArena and player:GetAttribute("InArena") == true then
		autoEquip(char, hum)
	end
	diedInArena = false
end

player.CharacterAdded:Connect(onCharacter)
if player.Character then task.spawn(onCharacter, player.Character) end
