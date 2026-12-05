if checkpointEvent then
	checkpointEvent.OnClientEvent:Connect(updateStage)
else
	warn("CheckpointUpdated event not found")
end

-- 🩹 [StageLabel v1] Au chargement (ou après une réapparition), le serveur envoie le
--    checkpoint AVANT que ce script soit prêt : le texte restait « Stage » jusqu'au
--    prochain checkpoint touché. On lit donc aussi l'attribut StageNow du joueur
--    (posé par le serveur au chargement, à chaque checkpoint et avec +1 / -1 level).
local Players = game:GetService("Players")
local me = Players.LocalPlayer
local function fromAttribute()
	local n = me:GetAttribute("StageNow")
	if type(n) == "number" and n >= 1 and textStage.Text ~= tostring(math.floor(n)) then
		updateStage("Checkpoint" .. math.floor(n))
	end
end
me:GetAttributeChangedSignal("StageNow"):Connect(fromAttribute)
fromAttribute()
-- secours : leaderstats ▸ Stage si l'attribut n'est pas encore là
task.delay(3, function()
	if textStage.Parent and not tonumber(textStage.Text) then
		local ls = me:FindFirstChild("leaderstats")
		local st = ls and ls:FindFirstChild("Stage")
		if st and tonumber(st.Value) and tonumber(st.Value) >= 1 then
			updateStage("Checkpoint" .. math.floor(tonumber(st.Value)))
		end
		fromAttribute()
	end
end)
