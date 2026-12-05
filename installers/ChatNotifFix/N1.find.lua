local function sendMessageToPlayers(message, isGlobal)
	local prefix = isGlobal and "[GLOBAL]" or "[SERVER]"
	local fullMessage = prefix .. " " .. message

	for _, plr in ipairs(Players:GetPlayers()) do
		pcall(function()
			chatNotifEvent:FireClient(plr, fullMessage)
		end)
	end
end

-- Donations : le message arrive DÉJÀ complet, aucun préfixe ajouté
local function sendDonationToPlayers(fullMessage)
	for _, plr in ipairs(Players:GetPlayers()) do
		pcall(function()
			chatNotifDonationEvent:FireClient(plr, fullMessage)
		end)
	end
end

-- Envoi brut sur le chat "purchase" (pour les UGC, préfixe déjà inclus)
local function sendRawToPlayers(fullMessage)
	for _, plr in ipairs(Players:GetPlayers()) do
		pcall(function()
			chatNotifEvent:FireClient(plr, fullMessage)
		end)
	end
end

-- ========================================
-- GLOBAL FIABLE : affichage local immédiat + publication avec réessais
-- ========================================
local sentHere = {} -- [topic .. "|" .. message] = os.clock() : annonces déjà affichées ICI

local function isOwnEcho(topic, message)
	local k = topic .. "|" .. message
	local t = sentHere[k]
	if t and os.clock() - t < 120 then
		sentHere[k] = nil
		return true
	end
	return false
end

-- deliverLocal = la fonction qui affiche sur CE serveur (même rendu que l'écho)
local function publishGlobal(topic, message, deliverLocal)
	sentHere[topic .. "|" .. message] = os.clock()
	deliverLocal(message)
	task.spawn(function()
		for attempt = 1, 3 do
			local ok, err = pcall(function()
				MessagingService:PublishAsync(topic, message)
			end)
			if ok then return end
			warn(string.format("[ChatNotif] PublishAsync %s échoué (%d/3) : %s", topic, attempt, tostring(err)))
			task.wait(2 * attempt)
		end
	end)
end

-- Ménage des échos jamais revenus
task.spawn(function()
	while true do
		task.wait(60)
		local now = os.clock()
		for k, t in pairs(sentHere) do
			if now - t > 120 then sentHere[k] = nil end
		end
	end
end)

-- ========================================
-- ABONNEMENTS CROSS-SERVER (réessaie jusqu'à réussir)
-- ========================================
local function subscribe(topic, handler)
	task.spawn(function()
		local attempt = 0
		while true do
			attempt += 1
			local ok, err = pcall(function()
				MessagingService:SubscribeAsync(topic, function(data)
					local msg = data and data.Data
					if type(msg) ~= "string" or isOwnEcho(topic, msg) then return end
					handler(msg)
				end)
			end)
			if ok then return end
			warn(string.format("[ChatNotif] SubscribeAsync %s échoué (essai %d) : %s", topic, attempt, tostring(err)))
			task.wait(math.min(60, 5 * attempt))
		end
	end)
end

local function sendGlobalToPlayers(message) sendMessageToPlayers(message, true) end
