player.CharacterAdded:Connect(onCharacter)
if player.Character then task.spawn(onCharacter, player.Character) end

-- [Fixes141] 🚪 ARRIVÉE EN PvP (TP) : ta DERNIÈRE arme en main ; si tu ne l'as pas, la 1re arme de ton
--   inventaire. Le serveur donne les armes AVANT de te marquer « InArena » : elles sont déjà là.
--   Ne fait rien si tu as déjà une arme en main. Un seul événement (InArena), aucune boucle.
do
	local wasIn = player:GetAttribute("InArena") == true
	local function onArena()
		local now = player:GetAttribute("InArena") == true
		if now == wasIn then return end
		wasIn = now
		if not (now and AUTO_EQUIP and ENTRY_EQUIP) then return end
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 or char:FindFirstChildOfClass("Tool") then return end
		autoEquip(char, hum, lastWeapon)
	end
	player:GetAttributeChangedSignal("InArena"):Connect(onArena)
end