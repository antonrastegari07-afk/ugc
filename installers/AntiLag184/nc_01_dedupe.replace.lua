-- [AntiLag184] 🧯 filet : la même notif (même joueur, même sens) n'est pas reconstruite plus d'une fois
--   toutes les 2 s, même si elle arrive en rafale.
local alLastNotif = {}
zoneNotifEvent.OnClientEvent:Connect(function(player, isJoined)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return end
	local alKey = tostring(player.UserId) .. (isJoined and "j" or "l")
	local alNow = os.clock()
	if alLastNotif[alKey] and alNow - alLastNotif[alKey] < 2 then return end
	alLastNotif[alKey] = alNow
