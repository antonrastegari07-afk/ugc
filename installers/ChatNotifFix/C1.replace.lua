-- 🩹 [ChatNotif v4] anti-doublon : une annonce (même identifiant) n'est affichée qu'une fois.
--    Sans identifiant (ancien serveur) : le même texte reçu 2 fois en moins de 1,5 s = doublon.
local seenNotif, lastNotifText, notifCount = {}, {}, 0
chatNotifEvent.OnClientEvent:Connect(function(message, id)
	if type(message) ~= "string" then return end
	local now = os.clock()
	if type(id) == "string" then
		if seenNotif[id] then return end
		seenNotif[id] = now
	else
		local t = lastNotifText[message]
		if t and now - t < 1.5 then return end
		lastNotifText[message] = now
	end
	notifCount += 1
	if notifCount % 50 == 0 then   -- ménage
		for k, t in pairs(seenNotif) do if now - t > 600 then seenNotif[k] = nil end end
		for k, t in pairs(lastNotifText) do if now - t > 10 then lastNotifText[k] = nil end end
	end
	task.spawn(displayChatMessage, message) -- chaque annonce indépendante (une attente ne bloque pas les autres)
end)
