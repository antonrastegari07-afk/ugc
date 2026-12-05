--════════════════════════════════════════════════════════════
-- 🩹 [ChatNotif v4] ANTI-DOUBLON PAR IDENTIFIANT
--   Chaque annonce reçoit un identifiant unique. Le client et les serveurs
--   n'affichent JAMAIS deux fois le même identifiant.
--   Cause des messages d'achat en double : SubscribeAsync peut répondre
--   « échec » alors que l'abonnement a quand même été pris ; le script
--   réessayait → 2 abonnements → chaque annonce globale arrivait 2 fois
--   (l'anti-écho n'en retirait qu'une). Avec l'identifiant, la 2e est ignorée,
--   même si Roblox la livre plusieurs fois.
--   Les annonces partent maintenant sous la forme { i = id, m = texte } ; le
--   texte seul (envoyé par un serveur pas encore mis à jour) reste accepté.
--════════════════════════════════════════════════════════════
local HttpService = game:GetService("HttpService")
local idCount = 0
local idBase = string.sub(string.gsub(HttpService:GenerateGUID(false), "-", ""), 1, 10)
local function newId()
	idCount += 1
	return idBase .. "_" .. idCount
end

local function sendMessageToPlayers(message, isGlobal, id)
	local prefix = isGlobal and "[GLOBAL]" or "[SERVER]"
	local fullMessage = prefix .. " " .. message
	id = id or newId()
	for _, plr in ipairs(Players:GetPlayers()) do
		pcall(function()
			chatNotifEvent:FireClient(plr, fullMessage, id)
		end)
	end
end

-- Donations : le message arrive DÉJÀ complet, aucun préfixe ajouté
local function sendDonationToPlayers(fullMessage, id)
	for _, plr in ipairs(Players:GetPlayers()) do
		pcall(function()
			chatNotifDonationEvent:FireClient(plr, fullMessage, id)
		end)
	end
end

-- Envoi brut sur le chat "purchase" (pour les UGC, préfixe déjà inclus)
local function sendRawToPlayers(fullMessage, id)
	id = id or newId()
	for _, plr in ipairs(Players:GetPlayers()) do
		pcall(function()
			chatNotifEvent:FireClient(plr, fullMessage, id)
		end)
	end
end

-- ========================================
-- GLOBAL FIABLE : affichage local immédiat + publication avec réessais
-- ========================================
local seenIds = {}     -- [id] = os.clock() : annonces déjà affichées ICI (10 min)
local recentText = {}  -- [topic|texte] = os.clock() : texte seul d'un ancien serveur (3 s)

-- deliverLocal = la fonction qui affiche sur CE serveur (même rendu que l'écho)
local function publishGlobal(topic, message, deliverLocal)
	local id = newId()
	seenIds[id] = os.clock()   -- notre propre écho sera ignoré
	deliverLocal(message, id)
	task.spawn(function()
		for attempt = 1, 3 do
			local ok, err = pcall(function()
				MessagingService:PublishAsync(topic, { i = id, m = message })
			end)
			if ok then return end
			warn(string.format("[ChatNotif] PublishAsync %s échoué (%d/3) : %s", topic, attempt, tostring(err)))
			task.wait(2 * attempt)
		end
	end)
end

-- Ménage
task.spawn(function()
	while true do
		task.wait(60)
		local now = os.clock()
		for k, t in pairs(seenIds) do
			if now - t > 600 then seenIds[k] = nil end
		end
		for k, t in pairs(recentText) do
			if now - t > 10 then recentText[k] = nil end
		end
	end
end)

-- ========================================
-- ABONNEMENTS CROSS-SERVER (réessaie jusqu'à réussir)
-- ========================================
local subscribed = {}
local function subscribe(topic, handler)
	task.spawn(function()
		local attempt = 0
		while not subscribed[topic] do
			attempt += 1
			local ok, err = pcall(function()
				MessagingService:SubscribeAsync(topic, function(data)
					local raw = data and data.Data
					local msg, id
					if type(raw) == "table" then
						msg, id = raw.m, raw.i
					else
						msg = raw
					end
					if type(msg) ~= "string" or #msg > 500 then return end
					local now = os.clock()
					if id ~= nil then
						if type(id) ~= "string" or #id > 40 or seenIds[id] then return end   -- déjà affichée
						seenIds[id] = now
					else
						local k = topic .. "|" .. msg
						if recentText[k] and now - recentText[k] < 3 then return end
						recentText[k] = now
						id = newId()
					end
					handler(msg, id)
				end)
			end)
			if ok then subscribed[topic] = true return end
			warn(string.format("[ChatNotif] SubscribeAsync %s échoué (essai %d) : %s", topic, attempt, tostring(err)))
			task.wait(math.min(60, 5 * attempt))
		end
	end)
end

local function sendGlobalToPlayers(message, id) sendMessageToPlayers(message, true, id) end
